import 'model_catalog.dart';
import 'model_download_types.dart';

export 'model_download_types.dart';

ModelDownloadManager createModelDownloadManager({String? modelsBaseDir}) =>
    ModelDownloadManager();

/// Web preview stub for [ModelDownloadManager] (native `.litertlm`/`.tflite`
/// downloads are only supported on mobile/desktop apps).
class ModelDownloadManager {
  ModelDownloadManager({
    Object? httpClient,
    Object? modelsDirectoryResolver,
    Object? freeDiskBytesProvider,
  });

  Future<bool> isModelInstalled(ModelArtifactSpec spec) async => false;

  Future<int> getPartialBytes(ModelArtifactSpec spec) async => 0;

  void cancelDownload(String modelId) {}

  Future<void> deleteModel(ModelArtifactSpec spec) async {}

  Stream<ModelDownloadProgress> downloadModel(
    ModelArtifactSpec spec, {
    String? bearerToken,
  }) async* {
    yield ModelDownloadProgress(
      modelId: spec.id,
      status: ModelDownloadStatus.error,
      errorMessage: '웹 프리뷰에서는 온디바이스 모델 다운로드가 지원되지 않습니다. 모바일 앱에서 이용해 주세요.',
    );
  }

  void dispose() {}
}
