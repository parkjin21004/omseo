enum ModelDownloadStatus {
  idle,
  downloading,
  verifying,
  paused,
  completed,
  error,
}

class ModelDownloadProgress {
  const ModelDownloadProgress({
    required this.modelId,
    required this.status,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.errorMessage,
  });

  final String modelId;
  final ModelDownloadStatus status;
  final int downloadedBytes;
  final int totalBytes;
  final String? errorMessage;

  double? get fraction =>
      totalBytes > 0 ? (downloadedBytes / totalBytes).clamp(0.0, 1.0) : null;
}

class ModelDownloadException implements Exception {
  const ModelDownloadException(this.message);
  final String message;

  @override
  String toString() => message;
}
