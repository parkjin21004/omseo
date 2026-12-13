import 'package:flutter_litert_lm/flutter_litert_lm.dart';

import '../domain/embedding_service.dart';
import '../domain/llm_service.dart';
import 'litert_embedding_service.dart';
import 'litert_llm_service.dart';

EmbeddingService createLiteRtEmbeddingService({
  required String modelPath,
  required String tokenizerPath,
  required String modelId,
}) {
  return LiteRtEmbeddingService(
    modelPath: modelPath,
    tokenizerPath: tokenizerPath,
    modelId: modelId,
  );
}

LlmService? createLiteRtLlmService({
  required String modelPath,
  required String modelId,
  required String preferredBackendName,
  String? cacheDir,
}) {
  final backend = switch (preferredBackendName) {
    'cpu' => LiteLmBackend.cpu,
    'npu' => LiteLmBackend.npu,
    _ => LiteLmBackend.gpu,
  };
  return LiteRtLlmService(
    modelPath: modelPath,
    modelId: modelId,
    preferredBackend: backend,
    cacheDir: cacheDir,
  );
}
