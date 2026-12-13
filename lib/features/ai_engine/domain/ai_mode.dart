import '../../../core/database/app_database.dart';

/// Execution modes balancing device storage/RAM and AI generation depth.
enum AiExecutionMode {
  /// Embedding retrieval + on-device LiteRT-LM personalized reflection.
  full,

  /// Embedding retrieval + curated static scripture commentary (no LLM RAM).
  lightweight,
}

/// Lifecycle stages reported while recommending and reflecting on a diary.
enum ReflectionStage {
  idle,
  searchingScripture,
  unfoldingReflection,
  completed,
}

/// Telemetry collected for Milestone 1 PoC validation and diagnostics.
class InferenceMetrics {
  const InferenceMetrics({
    required this.embeddingModelId,
    this.embeddingLoadMs = 0,
    this.embeddingInferMs = 0,
    this.retrievalMs = 0,
    this.llmLoadMs = 0,
    this.ttftMs = 0,
    this.totalLlmMs = 0,
    this.generatedChars = 0,
    this.estimatedTokens = 0,
    this.tokensPerSec = 0.0,
    this.peakRssBytes = 0,
    this.usedStaticFallback = false,
    this.fallbackReason,
  });

  final String embeddingModelId;
  final int embeddingLoadMs;
  final int embeddingInferMs;
  final int retrievalMs;
  final int llmLoadMs;
  final int ttftMs;
  final int totalLlmMs;
  final int generatedChars;
  final int estimatedTokens;
  final double tokensPerSec;
  final int peakRssBytes;
  final bool usedStaticFallback;
  final String? fallbackReason;
}

/// Progressive event emitted by [AiOrchestrator.recommendAndReflect].
class ReflectionProgressEvent {
  const ReflectionProgressEvent({
    required this.stage,
    this.selectedScripture,
    this.similarityScore,
    this.partialReflection = '',
    this.isLlmGenerated = false,
    this.metrics,
  });

  final ReflectionStage stage;
  final Scripture? selectedScripture;
  final double? similarityScore;
  final String partialReflection;
  final bool isLlmGenerated;
  final InferenceMetrics? metrics;
}
