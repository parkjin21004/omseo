import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_litert_lm/flutter_litert_lm.dart';

import '../domain/llm_service.dart';

/// On-device small LLM inference powered by `flutter_litert_lm` (LiteRT-LM).
class LiteRtLlmService implements LlmService {
  LiteRtLlmService({
    required this.modelPath,
    required this.modelId,
    this.preferredBackend = LiteLmBackend.gpu,
    this.cacheDir,
    this.samplerConfig = const LiteLmSamplerConfig(
      temperature: 0.55,
      topK: 40,
      topP: 0.9,
    ),
    this.streamTimeout = const Duration(seconds: 45),
  });

  final String modelPath;
  @override
  final String modelId;
  final LiteLmBackend preferredBackend;
  final String? cacheDir;
  final LiteLmSamplerConfig samplerConfig;
  final Duration streamTimeout;

  LiteLmEngine? _engine;
  LiteLmBackend? _activeBackend;

  LiteLmBackend? get activeBackend => _activeBackend;

  @override
  bool get isLoaded => _engine != null;

  @override
  Future<void> load() async {
    if (_engine != null) return;
    final modelFile = File(modelPath);
    if (!await modelFile.exists()) {
      throw AiEngineUnavailableException(
        'LiteRT-LM 모델 파일이 존재하지 않습니다: $modelPath',
      );
    }

    // flutter_litert_lm 0.3.0 supports Android (CPU/GPU/NPU) and iOS (CPU only).
    final candidates = _candidateBackends();
    Object? lastError;

    for (final backend in candidates) {
      try {
        _engine = await LiteLmEngine.create(
          LiteLmEngineConfig(
            modelPath: modelPath,
            backend: backend,
            cacheDir: cacheDir,
          ),
        );
        _activeBackend = backend;
        return;
      } on MissingPluginException catch (e) {
        throw AiEngineUnavailableException(
          '현재 플랫폼(${Platform.operatingSystem})에서는 LiteRT-LM 네이티브 런타임을 사용할 수 없습니다.',
          e,
        );
      } catch (e) {
        lastError = e;
      }
    }

    throw AiEngineUnavailableException(
      'LiteRT-LM 엔진 초기화에 실패했습니다.',
      lastError,
    );
  }

  List<LiteLmBackend> _candidateBackends() {
    if (Platform.isIOS) {
      // Upstream LiteRT-LM iOS runtime currently supports CPU (XNNPACK) only.
      return const [LiteLmBackend.cpu];
    }
    if (Platform.isAndroid) {
      if (preferredBackend == LiteLmBackend.cpu) {
        return const [LiteLmBackend.cpu];
      }
      return [preferredBackend, LiteLmBackend.cpu];
    }
    return const [LiteLmBackend.cpu];
  }

  @override
  Stream<String> generateReflectionStream({
    required String systemPrompt,
    required String userPrompt,
    int maxOutputChars = 280,
  }) async* {
    if (!isLoaded) {
      await load();
    }
    final engine = _engine!;
    final conversation = await engine.createConversation(
      LiteLmConversationConfig(
        systemInstruction: systemPrompt,
        samplerConfig: samplerConfig,
      ),
    );

    var emittedChars = 0;
    try {
      final stream = conversation.sendMessageStream(userPrompt).timeout(
            streamTimeout,
          );
      await for (final delta in stream) {
        final chunk = delta.text;
        if (chunk.isEmpty) continue;
        final remaining = maxOutputChars - emittedChars;
        if (remaining <= 0) break;

        if (chunk.length > remaining) {
          yield chunk.substring(0, remaining);
          break;
        }
        emittedChars += chunk.length;
        yield chunk;
      }
    } finally {
      await conversation.dispose();
    }
  }

  @override
  Future<void> dispose() async {
    final engine = _engine;
    _engine = null;
    _activeBackend = null;
    if (engine != null) {
      await engine.dispose();
    }
  }
}
