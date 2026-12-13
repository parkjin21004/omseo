import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/core/database/app_database.dart';
import 'package:omseo/core/database/seed_loader.dart';
import 'package:omseo/core/utils/ko_hash_embedder.dart';
import 'package:omseo/features/ai_engine/domain/ai_mode.dart';
import 'package:omseo/features/ai_engine/domain/embedding_service.dart';
import 'package:omseo/features/ai_engine/domain/llm_service.dart';
import 'package:omseo/features/ai_engine/orchestrator/ai_orchestrator.dart';

class _SpyEmbeddingService implements EmbeddingService {
  _SpyEmbeddingService(this.log);

  final List<String> log;
  bool _loaded = false;

  @override
  String get modelId => KoHashEmbedder.modelId;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load() async {
    log.add('emb:load');
    _loaded = true;
  }

  @override
  Future<Float32List> embed(String text) async {
    log.add('emb:embed');
    return KoHashEmbedder.embed(text);
  }

  @override
  Future<void> dispose() async {
    if (_loaded) {
      log.add('emb:dispose');
      _loaded = false;
    }
  }
}

class _SpyLlmService implements LlmService {
  _SpyLlmService(
    this.log, {
    this.chunks = const ['오늘의 ', '고요한 ', '숨결이 ', '마음을 감쌉니다.'],
    this.throwOnLoad = false,
    this.throwDuringStream = false,
  });

  final List<String> log;
  final List<String> chunks;
  final bool throwOnLoad;
  final bool throwDuringStream;
  bool _loaded = false;

  @override
  String get modelId => 'spy-llm-1b';

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load() async {
    log.add('llm:load');
    if (throwOnLoad) {
      throw const AiEngineUnavailableException('simulated load failure');
    }
    _loaded = true;
  }

  @override
  Stream<String> generateReflectionStream({
    required String systemPrompt,
    required String userPrompt,
    int maxOutputChars = 280,
  }) async* {
    log.add('llm:stream');
    for (final chunk in chunks) {
      if (throwDuringStream) {
        throw StateError('simulated stream interruption');
      }
      yield chunk;
    }
  }

  @override
  Future<void> dispose() async {
    if (_loaded) {
      log.add('llm:dispose');
      _loaded = false;
    }
  }
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await SeedLoader.syncFromFile(db, File('assets/db/scriptures_seed.db'));
  });

  tearDown(() async {
    await db.close();
  });

  test('enforces strict sequential Load -> Infer -> Dispose memory lifecycle',
      () async {
    final log = <String>[];
    final orchestrator = AiOrchestrator(
      database: db,
      embeddingServiceBuilder: () => _SpyEmbeddingService(log),
      llmServiceBuilder: () => _SpyLlmService(log),
      idleUnloadDelay: const Duration(minutes: 5),
    );

    final events = await orchestrator
        .recommendAndReflect(
          entryDate: '2026-12-13',
          diaryText: '야근이 이어져 몸도 마음도 너무 지쳤습니다.',
          moodTags: const ['피로', '번뇌'],
          mode: AiExecutionMode.full,
        )
        .toList();

    expect(events.first.stage, ReflectionStage.searchingScripture);
    final done = events.last;
    expect(done.stage, ReflectionStage.completed);
    expect(done.isLlmGenerated, isTrue);
    expect(done.partialReflection, '오늘의 고요한 숨결이 마음을 감쌉니다.');

    // Critical invariant: embedding must be disposed BEFORE llm.load runs.
    expect(log, ['emb:load', 'emb:embed', 'emb:dispose', 'llm:load', 'llm:stream']);
    expect(orchestrator.isEmbeddingLoaded, isFalse);
    expect(orchestrator.isLlmLoaded, isTrue);

    // Next run while LLM is still warm must dispose LLM BEFORE loading embedding.
    await orchestrator
        .recommendAndReflect(
          entryDate: '2026-12-14',
          diaryText: '차분히 산책하며 감사함을 느꼈다.',
          moodTags: const ['평온', '감사'],
          mode: AiExecutionMode.full,
        )
        .toList();

    expect(
      log,
      [
        'emb:load',
        'emb:embed',
        'emb:dispose',
        'llm:load',
        'llm:stream',
        'llm:dispose',
        'emb:load',
        'emb:embed',
        'emb:dispose',
        'llm:load',
        'llm:stream',
      ],
    );

    // Explicit background unload immediately disposes LLM.
    await orchestrator.unloadAllModels();
    expect(orchestrator.isLlmLoaded, isFalse);
    expect(log.last, 'llm:dispose');
  });

  test('falls back cleanly to staticCommentary when LLM throws and persists DB',
      () async {
    final log = <String>[];
    final orchestrator = AiOrchestrator(
      database: db,
      embeddingServiceBuilder: () => _SpyEmbeddingService(log),
      llmServiceBuilder: () => _SpyLlmService(log, throwOnLoad: true),
    );

    final events = await orchestrator
        .recommendAndReflect(
          entryDate: '2026-12-13',
          diaryText: '조용한 밤 혼자 있는 시간이 쓸쓸하다.',
          moodTags: const ['고독'],
          mode: AiExecutionMode.full,
        )
        .toList();

    final done = events.last;
    expect(done.stage, ReflectionStage.completed);
    expect(done.isLlmGenerated, isFalse);
    expect(done.metrics?.usedStaticFallback, isTrue);
    expect(done.partialReflection, done.selectedScripture!.staticCommentary);

    final saved = await db.getDiaryForDate('2026-12-13');
    expect(saved, isNotNull);
    expect(saved!.entry.aiReflection, done.selectedScripture!.staticCommentary);
    final collected = await db.watchCollectedScripturesMap().first;
    expect(collected[done.selectedScripture!.id]?.metCount, 1);
  });

  test('falls back to staticCommentary when LLM stream interrupts mid-way',
      () async {
    final log = <String>[];
    final orchestrator = AiOrchestrator(
      database: db,
      embeddingServiceBuilder: () => _SpyEmbeddingService(log),
      llmServiceBuilder: () => _SpyLlmService(
        log,
        chunks: const ['부분 출력', '중단됨'],
        throwDuringStream: true,
      ),
    );

    final events = await orchestrator
        .recommendAndReflect(
          entryDate: '2026-12-13',
          diaryText: '마음이 어지러운 날입니다.',
          moodTags: const ['번뇌'],
          mode: AiExecutionMode.full,
        )
        .toList();

    final done = events.last;
    expect(done.isLlmGenerated, isFalse);
    expect(done.metrics?.usedStaticFallback, isTrue);
    expect(done.partialReflection, done.selectedScripture!.staticCommentary);
    expect(orchestrator.isLlmLoaded, isFalse);
  });

  test('applies 14-day duplicate penalty on similar consecutive-day diaries',
      () async {
    final log = <String>[];
    final orchestrator = AiOrchestrator(
      database: db,
      embeddingServiceBuilder: () => _SpyEmbeddingService(log),
      llmServiceBuilder: () => null,
    );

    const text = '며칠째 야근이라 몸도 마음도 방전되고 피로가 쌓인다.';
    const moods = ['피로', '번뇌'];

    final day1 = (await orchestrator
            .recommendAndReflect(
              entryDate: '2026-12-12',
              diaryText: text,
              moodTags: moods,
              mode: AiExecutionMode.lightweight,
              diversificationTemperature: 0,
            )
            .toList())
        .last;

    final day2 = (await orchestrator
            .recommendAndReflect(
              entryDate: '2026-12-13',
              diaryText: text,
              moodTags: moods,
              mode: AiExecutionMode.lightweight,
              diversificationTemperature: 0,
            )
            .toList())
        .last;

    expect(
      day2.selectedScripture!.id,
      isNot(equals(day1.selectedScripture!.id)),
    );
  });
}
