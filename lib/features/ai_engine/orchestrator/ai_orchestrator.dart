import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/database/app_database.dart';
import '../../../core/utils/cosine_similarity.dart';
import '../domain/ai_mode.dart';
import '../domain/embedding_service.dart';
import '../domain/llm_service.dart';
import '../domain/prompt_builder.dart';

/// Orchestrates the sequential on-device RAG + LLM pipeline (OMSEO_GUIDE §6.3):
/// 1. Ensure any previously loaded LLM is disposed before loading embeddings.
/// 2. Load EmbeddingService -> embed diary query -> IMMEDIATELY dispose it.
/// 3. Rank scriptures in a background Isolate with 14-day duplicate penalty.
/// 4. In Full mode, load LlmService -> stream reflection -> start idle timer.
///    On any LLM error or Lightweight mode, fall back to static commentary.
class AiOrchestrator {
  AiOrchestrator({
    required AppDatabase database,
    required EmbeddingService Function() embeddingServiceBuilder,
    required LlmService? Function() llmServiceBuilder,
    Duration idleUnloadDelay = const Duration(seconds: 60),
    Random? random,
  })  : _db = database,
        _embeddingServiceBuilder = embeddingServiceBuilder,
        _llmServiceBuilder = llmServiceBuilder,
        _idleUnloadDelay = idleUnloadDelay,
        _random = random;

  final AppDatabase _db;
  final EmbeddingService Function() _embeddingServiceBuilder;
  final LlmService? Function() _llmServiceBuilder;
  final Duration _idleUnloadDelay;
  final Random? _random;

  EmbeddingService? _activeEmbedding;
  LlmService? _activeLlm;
  Timer? _idleUnloadTimer;

  bool get isLlmLoaded => _activeLlm?.isLoaded ?? false;
  bool get isEmbeddingLoaded => _activeEmbedding?.isLoaded ?? false;

  /// Runs embedding retrieval only (used by Milestone 1 PoC Benchmark Lab).
  Future<({List<(Scripture, double)> topK, int loadMs, int inferMs, int searchMs, String modelId})>
      retrieveTopKOnly(
    String queryText, {
    int topK = 3,
    Set<String> recentScriptureIds = const {},
  }) async {
    await unloadAllModels();

    final emb = _embeddingServiceBuilder();
    _activeEmbedding = emb;

    final loadWatch = Stopwatch()..start();
    final inferWatch = Stopwatch();
    late final Float32List queryVec;
    try {
      await emb.load();
      loadWatch.stop();

      inferWatch.start();
      queryVec = await emb.embed(queryText);
      inferWatch.stop();
    } finally {
      await emb.dispose();
      _activeEmbedding = null;
    }

    final searchWatch = Stopwatch()..start();
    final allScriptures = await _db.getAllScriptures();
    final scriptureById = {for (final s in allScriptures) s.id: s};

    final ranked = await rankScripturesInIsolate(
      queryVector: queryVec,
      ids: allScriptures.map((s) => s.id).toList(growable: false),
      embeddingBlobs:
          allScriptures.map((s) => s.embedding).toList(growable: false),
      recentScriptureIds: recentScriptureIds,
      recentPenalty: 0.15,
      topK: topK,
    );
    searchWatch.stop();

    final results = [
      for (final c in ranked)
        if (scriptureById[c.id] != null) (scriptureById[c.id]!, c.adjustedScore),
    ];

    return (
      topK: results,
      loadMs: loadWatch.elapsedMilliseconds,
      inferMs: inferWatch.elapsedMilliseconds,
      searchMs: searchWatch.elapsedMilliseconds,
      modelId: emb.modelId,
    );
  }

  /// Executes the full sequential RAG + streaming reflection pipeline.
  Stream<ReflectionProgressEvent> recommendAndReflect({
    required String entryDate,
    required String diaryText,
    required List<String> moodTags,
    required AiExecutionMode mode,
    bool persistToDb = true,
    double diversificationTemperature = 0.05,
  }) async* {
    _idleUnloadTimer?.cancel();
    _idleUnloadTimer = null;

    // Mutual exclusion: release any warm LLM before loading embedding model.
    if (_activeLlm != null) {
      await _activeLlm!.dispose();
      _activeLlm = null;
    }
    if (_activeEmbedding != null) {
      await _activeEmbedding!.dispose();
      _activeEmbedding = null;
    }

    yield const ReflectionProgressEvent(
      stage: ReflectionStage.searchingScripture,
    );

    final emb = _embeddingServiceBuilder();
    _activeEmbedding = emb;

    final embLoadWatch = Stopwatch()..start();
    final embInferWatch = Stopwatch();
    late final Float32List queryVec;
    try {
      await emb.load();
      embLoadWatch.stop();

      final query = [
        if (moodTags.isNotEmpty) moodTags.join(' '),
        diaryText.trim(),
      ].where((s) => s.isNotEmpty).join(' ');

      embInferWatch.start();
      queryVec = await emb.embed(query);
      embInferWatch.stop();
    } finally {
      // Immediately unload embedding model before ranking or loading LLM.
      await emb.dispose();
      _activeEmbedding = null;
    }

    final retrievalWatch = Stopwatch()..start();
    final allScriptures = await _db.getAllScriptures();
    if (allScriptures.isEmpty) {
      throw StateError('경전 데이터베이스가 비어 있습니다.');
    }
    final scriptureById = {for (final s in allScriptures) s.id: s};
    final recentIds = await _db.getRecentScriptureIds(
      withinDays: 14,
      excludeEntryDate: entryDate,
    );

    final ranked = await rankScripturesInIsolate(
      queryVector: queryVec,
      ids: allScriptures.map((s) => s.id).toList(growable: false),
      embeddingBlobs:
          allScriptures.map((s) => s.embedding).toList(growable: false),
      recentScriptureIds: recentIds,
      recentPenalty: 0.15,
      topK: 5,
    );
    final chosenCandidate = selectDiversifiedTopCandidate(
      ranked,
      temperature: diversificationTemperature,
      random: _random,
    );
    final selectedScripture = scriptureById[chosenCandidate.id]!;
    retrievalWatch.stop();

    yield ReflectionProgressEvent(
      stage: ReflectionStage.unfoldingReflection,
      selectedScripture: selectedScripture,
      similarityScore: chosenCandidate.adjustedScore,
    );

    var finalReflection = selectedScripture.staticCommentary;
    var isLlmGenerated = false;
    var usedStaticFallback = false;
    String? fallbackReason;
    var llmLoadMs = 0;
    var ttftMs = 0;
    var totalLlmMs = 0;
    var generatedChars = 0;

    if (mode == AiExecutionMode.full) {
      final llm = _llmServiceBuilder();
      if (llm == null) {
        usedStaticFallback = true;
        fallbackReason = '설치된 온디바이스 LLM 모델이 없어 정적 해설을 표시합니다.';
      } else {
        _activeLlm = llm;
        try {
          final llmLoadWatch = Stopwatch()..start();
          await llm.load();
          llmLoadWatch.stop();
          llmLoadMs = llmLoadWatch.elapsedMilliseconds;

          final userPrompt = PromptBuilder.buildUserPrompt(
            diaryText: diaryText,
            moodTags: moodTags,
            scripture: selectedScripture,
          );

          final llmGenWatch = Stopwatch()..start();
          final buffer = StringBuffer();
          var sawFirstToken = false;

          await for (final chunk in llm.generateReflectionStream(
            systemPrompt: PromptBuilder.systemPrompt,
            userPrompt: userPrompt,
          )) {
            if (!sawFirstToken && chunk.isNotEmpty) {
              sawFirstToken = true;
              ttftMs = llmGenWatch.elapsedMilliseconds;
            }
            buffer.write(chunk);
            final sanitizedSoFar =
                PromptBuilder.sanitizeReflectionOutput(buffer.toString());
            if (sanitizedSoFar.isNotEmpty) {
              yield ReflectionProgressEvent(
                stage: ReflectionStage.unfoldingReflection,
                selectedScripture: selectedScripture,
                similarityScore: chosenCandidate.adjustedScore,
                partialReflection: sanitizedSoFar,
                isLlmGenerated: true,
              );
            }
          }

          llmGenWatch.stop();
          totalLlmMs = llmGenWatch.elapsedMilliseconds;

          final cleaned =
              PromptBuilder.sanitizeReflectionOutput(buffer.toString());
          if (cleaned.isNotEmpty) {
            finalReflection = cleaned;
            generatedChars = cleaned.length;
            isLlmGenerated = true;
            _scheduleIdleUnload();
          } else {
            usedStaticFallback = true;
            fallbackReason = 'LLM 응답이 비어 있어 정적 해설로 대체했습니다.';
            await _disposeActiveLlm();
          }
        } catch (e) {
          usedStaticFallback = true;
          fallbackReason = e.toString();
          await _disposeActiveLlm();
        }
      }
    }

    if (persistToDb) {
      await _db.upsertDiaryAndCollectScripture(
        entryDate: entryDate,
        content: diaryText.trim(),
        moodTags: moodTags,
        scriptureId: selectedScripture.id,
        aiReflection: finalReflection,
        isLlmGenerated: isLlmGenerated,
      );
    }

    final estimatedTokens =
        generatedChars > 0 ? max(1, (generatedChars / 2.2).round()) : 0;
    final tokensPerSec = (totalLlmMs > 0 && estimatedTokens > 0)
        ? estimatedTokens / (totalLlmMs / 1000.0)
        : 0.0;

    final metrics = InferenceMetrics(
      embeddingModelId: emb.modelId,
      embeddingLoadMs: embLoadWatch.elapsedMilliseconds,
      embeddingInferMs: embInferWatch.elapsedMilliseconds,
      retrievalMs: retrievalWatch.elapsedMilliseconds,
      llmLoadMs: llmLoadMs,
      ttftMs: ttftMs,
      totalLlmMs: totalLlmMs,
      generatedChars: generatedChars,
      estimatedTokens: estimatedTokens,
      tokensPerSec: tokensPerSec,
      peakRssBytes: _safePeakRss(),
      usedStaticFallback: usedStaticFallback,
      fallbackReason: fallbackReason,
    );

    yield ReflectionProgressEvent(
      stage: ReflectionStage.completed,
      selectedScripture: selectedScripture,
      similarityScore: chosenCandidate.adjustedScore,
      partialReflection: finalReflection,
      isLlmGenerated: isLlmGenerated,
      metrics: metrics,
    );
  }

  void _scheduleIdleUnload() {
    _idleUnloadTimer?.cancel();
    _idleUnloadTimer = Timer(_idleUnloadDelay, () {
      unawaited(unloadAllModels());
    });
  }

  Future<void> _disposeActiveLlm() async {
    final llm = _activeLlm;
    _activeLlm = null;
    if (llm != null) {
      await llm.dispose();
    }
  }

  /// Releases all loaded models immediately (e.g., on app backgrounding).
  Future<void> unloadAllModels() async {
    _idleUnloadTimer?.cancel();
    _idleUnloadTimer = null;
    if (_activeEmbedding != null) {
      await _activeEmbedding!.dispose();
      _activeEmbedding = null;
    }
    await _disposeActiveLlm();
  }

  int _safePeakRss() {
    try {
      return ProcessInfo.maxRss;
    } catch (_) {
      return 0;
    }
  }
}
