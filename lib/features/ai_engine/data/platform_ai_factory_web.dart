import '../domain/embedding_service.dart';
import '../domain/llm_service.dart';
import 'fallback_embedding_service.dart';

EmbeddingService createLiteRtEmbeddingService({
  required String modelPath,
  required String tokenizerPath,
  required String modelId,
}) {
  return KoHashEmbeddingService();
}

LlmService? createLiteRtLlmService({
  required String modelPath,
  required String modelId,
  required String preferredBackendName,
  String? cacheDir,
}) {
  return null;
}
