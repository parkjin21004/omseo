/// Thrown when an on-device LLM runtime cannot initialize on the current host.
class AiEngineUnavailableException implements Exception {
  const AiEngineUnavailableException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() =>
      'AiEngineUnavailableException: $message${cause != null ? ' ($cause)' : ''}';
}

/// Interface for a streaming on-device small LLM used for diary reflections.
abstract interface class LlmService {
  String get modelId;

  bool get isLoaded;

  Future<void> load();

  Stream<String> generateReflectionStream({
    required String systemPrompt,
    required String userPrompt,
    int maxOutputChars = 280,
  });

  Future<void> dispose();
}
