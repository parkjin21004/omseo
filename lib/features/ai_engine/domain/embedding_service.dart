import 'dart:typed_data';

/// Interface for an on-device text embedding model.
///
/// Implementations must support explicit [load] and [dispose] calls so
/// [AiOrchestrator] can guarantee mutual exclusion in memory with the LLM.
abstract interface class EmbeddingService {
  String get modelId;

  bool get isLoaded;

  Future<void> load();

  Future<Float32List> embed(String text);

  Future<void> dispose();
}
