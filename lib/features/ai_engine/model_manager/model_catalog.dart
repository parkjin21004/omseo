/// Artifact category managed by [ModelDownloadManager].
enum ModelArtifactKind {
  embedding,
  llm,
}

/// Specification for a downloadable on-device LiteRT / LiteRT-LM artifact.
class ModelArtifactSpec {
  const ModelArtifactSpec({
    required this.id,
    required this.name,
    required this.kind,
    required this.description,
    required this.filename,
    required this.downloadUrl,
    required this.sizeBytes,
    required this.license,
    this.gated = false,
    this.expectedSha256,
    this.companionFilename,
    this.companionUrl,
    this.companionSizeBytes,
    this.recommendedNote,
  });

  final String id;
  final String name;
  final ModelArtifactKind kind;
  final String description;
  final String filename;
  final String downloadUrl;
  final int sizeBytes;
  final String license;
  final bool gated;
  final String? expectedSha256;
  final String? companionFilename;
  final String? companionUrl;
  final int? companionSizeBytes;
  final String? recommendedNote;

  int get totalDownloadBytes => sizeBytes + (companionSizeBytes ?? 0);

  String get sizeLabel {
    const kb = 1024;
    const mb = kb * 1024;
    const gb = mb * 1024;
    if (totalDownloadBytes >= gb) {
      return '${(totalDownloadBytes / gb).toStringAsFixed(2)} GB';
    }
    if (totalDownloadBytes >= mb) {
      return '${(totalDownloadBytes / mb).toStringAsFixed(0)} MB';
    }
    return '${(totalDownloadBytes / kb).toStringAsFixed(0)} KB';
  }
}

/// Curated LiteRT and LiteRT-LM model artifacts compatible with OMSEO.
abstract final class ModelCatalog {
  static const String defaultLlmId = 'qwen3-0.6b';
  static const String defaultEmbeddingId = 'embeddinggemma-300m-seq256';

  /// Single default on-device LLM automatically managed for end users.
  static ModelArtifactSpec get primaryLlm => llmModels.first;

  static const List<ModelArtifactSpec> llmModels = [
    ModelArtifactSpec(
      id: 'qwen3-0.6b',
      name: 'Qwen 3 0.6B',
      kind: ModelArtifactKind.llm,
      description: '가장 가벼운 온디바이스 회답 모델. 중저가 기기 및 빠른 응답 테스트에 적합합니다.',
      filename: 'Qwen3-0.6B.litertlm',
      downloadUrl:
          'https://huggingface.co/litert-community/Qwen3-0.6B/resolve/main/Qwen3-0.6B.litertlm',
      sizeBytes: 614235648,
      license: 'Apache-2.0',
      gated: false,
      recommendedNote: '입문/저사양 권장 · 토큰 불필요',
    ),
    ModelArtifactSpec(
      id: 'qwen2.5-1.5b-instruct',
      name: 'Qwen 2.5 1.5B Instruct',
      kind: ModelArtifactKind.llm,
      description: '한국어 문맥과 경어체 표현이 안정적인 INT8 균형형 모델입니다.',
      filename: 'Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.litertlm',
      downloadUrl:
          'https://huggingface.co/litert-community/Qwen2.5-1.5B-Instruct/resolve/main/Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.litertlm',
      sizeBytes: 1604270080,
      license: 'Apache-2.0',
      gated: false,
      recommendedNote: '품질/용량 균형 · 토큰 불필요',
    ),
    ModelArtifactSpec(
      id: 'gemma-4-e2b-it',
      name: 'Gemma 4 E2B Instruct',
      kind: ModelArtifactKind.llm,
      description: '깊이 있는 법담 문장을 생성하는 Google Gemma 4 경량 플래그십 모델입니다.',
      filename: 'gemma-4-E2B-it.litertlm',
      downloadUrl:
          'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm',
      sizeBytes: 2583085056,
      license: 'Apache-2.0',
      gated: false,
      recommendedNote: '고품질 생성 · 여유 RAM 4GB+ 권장',
    ),
  ];

  static const List<ModelArtifactSpec> embeddingModels = [
    ModelArtifactSpec(
      id: 'embeddinggemma-300m-seq256',
      name: 'EmbeddingGemma 300M (LiteRT)',
      kind: ModelArtifactKind.embedding,
      description:
          '다국어/한국어 768차원 문장 임베딩 TFLite 모델 (SentencePiece 토크나이저 포함).',
      filename: 'embeddinggemma-300M_seq256_mixed-precision.tflite',
      downloadUrl:
          'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/main/embeddinggemma-300M_seq256_mixed-precision.tflite',
      sizeBytes: 187700000,
      license: 'Gemma License',
      gated: true,
      companionFilename: 'sentencepiece.model',
      companionUrl:
          'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/main/sentencepiece.model',
      companionSizeBytes: 4700000,
      recommendedNote: 'HuggingFace 약관 동의 및 토큰 필요 (또는 로컬 파일 불러오기)',
    ),
  ];

  static List<ModelArtifactSpec> get allModels => [
        ...llmModels,
        ...embeddingModels,
      ];

  static ModelArtifactSpec? findById(String id) {
    for (final spec in allModels) {
      if (spec.id == id) return spec;
    }
    return null;
  }
}
