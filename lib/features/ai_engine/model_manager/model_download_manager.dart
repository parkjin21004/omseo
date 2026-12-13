import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/utils/checksum_utils.dart';
import 'model_catalog.dart';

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

typedef ModelsDirectoryResolver = Future<Directory> Function();
typedef FreeDiskBytesProvider = Future<int?> Function(Directory directory);

/// Resumable post-install model downloader implementing OMSEO_GUIDE §6.4:
/// - Pre-download 1.5x free disk space verification
/// - HTTP Range resume (`206 Partial Content` / `.part` staging)
/// - Streaming SHA-256 checksum verification
/// - Automatic cleanup of corrupted partial files
class ModelDownloadManager {
  ModelDownloadManager({
    http.Client? httpClient,
    ModelsDirectoryResolver? modelsDirectoryResolver,
    FreeDiskBytesProvider? freeDiskBytesProvider,
  })  : _client = httpClient ?? http.Client(),
        _ownsClient = httpClient == null,
        _modelsDirResolver =
            modelsDirectoryResolver ?? _defaultModelsDirectoryResolver,
        _freeDiskBytesProvider =
            freeDiskBytesProvider ?? _defaultFreeDiskBytes;

  final http.Client _client;
  final bool _ownsClient;
  final ModelsDirectoryResolver _modelsDirResolver;
  final FreeDiskBytesProvider _freeDiskBytesProvider;

  final Map<String, bool> _cancelRequested = {};

  static Future<Directory> _defaultModelsDirectoryResolver() async {
    final supportDir = await getApplicationSupportDirectory();
    final modelsDir = Directory(p.join(supportDir.path, 'models'));
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    return modelsDir;
  }

  static Future<int?> _defaultFreeDiskBytes(Directory dir) async {
    try {
      final result = await Process.run('df', ['-k', dir.path]);
      if (result.exitCode != 0) return null;
      final lines = result.stdout
          .toString()
          .trim()
          .split(RegExp(r'\r?\n'))
          .where((l) => l.trim().isNotEmpty)
          .toList(growable: false);
      if (lines.length < 2) return null;
      final columns = lines.last.trim().split(RegExp(r'\s+'));
      if (columns.length < 4) return null;
      final availKb = int.tryParse(columns[3]);
      if (availKb == null) return null;
      return availKb * 1024;
    } catch (_) {
      return null;
    }
  }

  Future<File> getModelFile(ModelArtifactSpec spec) async {
    final dir = await _modelsDirResolver();
    return File(p.join(dir.path, spec.filename));
  }

  Future<File?> getCompanionFile(ModelArtifactSpec spec) async {
    if (spec.companionFilename == null) return null;
    final dir = await _modelsDirResolver();
    return File(p.join(dir.path, spec.companionFilename!));
  }

  Future<File> getPartFile(ModelArtifactSpec spec) async {
    final dir = await _modelsDirResolver();
    return File(p.join(dir.path, '${spec.filename}.part'));
  }

  Future<bool> isModelInstalled(ModelArtifactSpec spec) async {
    final mainFile = await getModelFile(spec);
    if (!await mainFile.exists()) return false;
    final companion = await getCompanionFile(spec);
    if (companion != null && !await companion.exists()) return false;
    return true;
  }

  Future<int> getPartialBytes(ModelArtifactSpec spec) async {
    final partFile = await getPartFile(spec);
    if (!await partFile.exists()) return 0;
    return partFile.length();
  }

  void cancelDownload(String modelId) {
    _cancelRequested[modelId] = true;
  }

  Future<void> deleteModel(ModelArtifactSpec spec) async {
    cancelDownload(spec.id);
    for (final file in [
      await getModelFile(spec),
      await getPartFile(spec),
      if (await getCompanionFile(spec) case final comp?) comp,
      if (spec.companionFilename != null)
        File('${(await getCompanionFile(spec))!.path}.part'),
    ]) {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  /// Downloads [spec] (and companion tokenizer if configured) while emitting
  /// progress updates. Supports resuming existing `.part` files via HTTP Range.
  Stream<ModelDownloadProgress> downloadModel(
    ModelArtifactSpec spec, {
    String? bearerToken,
  }) async* {
    _cancelRequested[spec.id] = false;
    final dir = await _modelsDirResolver();
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final mainFile = await getModelFile(spec);
    if (await isModelInstalled(spec)) {
      final size = await mainFile.length();
      yield ModelDownloadProgress(
        modelId: spec.id,
        status: ModelDownloadStatus.completed,
        downloadedBytes: size,
        totalBytes: size,
      );
      return;
    }

    // Check at least 1.5x free storage capacity before starting download.
    final requiredFreeBytes = (spec.totalDownloadBytes * 1.5).ceil();
    final freeBytes = await _freeDiskBytesProvider(dir);
    if (freeBytes != null && freeBytes < requiredFreeBytes) {
      final neededMb = (requiredFreeBytes / (1024 * 1024)).ceil();
      final freeMb = (freeBytes / (1024 * 1024)).floor();
      yield ModelDownloadProgress(
        modelId: spec.id,
        status: ModelDownloadStatus.error,
        errorMessage:
            '저장 공간이 부족합니다. 최소 ${neededMb}MB 여유 공간이 필요하지만 현재 ${freeMb}MB만 남아 있습니다.',
      );
      return;
    }

    try {
      // Download companion artifact first if specified (e.g., sentencepiece.model).
      if (spec.companionFilename != null && spec.companionUrl != null) {
        final compFile = File(p.join(dir.path, spec.companionFilename!));
        if (!await compFile.exists()) {
          await for (final progress in _downloadSingleFile(
            modelId: spec.id,
            url: spec.companionUrl!,
            targetFile: compFile,
            expectedSizeBytes: spec.companionSizeBytes ?? 0,
            expectedSha256: null,
            bearerToken: bearerToken,
            baseOffset: 0,
            overallTotalBytes: spec.totalDownloadBytes,
          )) {
            yield progress;
            if (progress.status == ModelDownloadStatus.paused ||
                progress.status == ModelDownloadStatus.error) {
              return;
            }
          }
        }
      }

      final companionDoneBytes = spec.companionFilename != null
          ? (await File(p.join(dir.path, spec.companionFilename!)).length())
          : 0;

      await for (final progress in _downloadSingleFile(
        modelId: spec.id,
        url: spec.downloadUrl,
        targetFile: mainFile,
        expectedSizeBytes: spec.sizeBytes,
        expectedSha256: spec.expectedSha256,
        bearerToken: bearerToken,
        baseOffset: companionDoneBytes,
        overallTotalBytes: spec.totalDownloadBytes > 0
            ? spec.totalDownloadBytes
            : spec.sizeBytes,
      )) {
        yield progress;
      }
    } catch (e) {
      yield ModelDownloadProgress(
        modelId: spec.id,
        status: ModelDownloadStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Stream<ModelDownloadProgress> _downloadSingleFile({
    required String modelId,
    required String url,
    required File targetFile,
    required int expectedSizeBytes,
    required String? expectedSha256,
    required String? bearerToken,
    required int baseOffset,
    required int overallTotalBytes,
  }) async* {
    final partFile = File('${targetFile.path}.part');
    var existingBytes = await partFile.exists() ? await partFile.length() : 0;

    final request = http.Request('GET', Uri.parse(url));
    if (existingBytes > 0) {
      request.headers[HttpHeaders.rangeHeader] = 'bytes=$existingBytes-';
    }
    if (bearerToken != null && bearerToken.trim().isNotEmpty) {
      request.headers[HttpHeaders.authorizationHeader] =
          'Bearer ${bearerToken.trim()}';
    }

    final response = await _client.send(request);

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const ModelDownloadException(
        '접근 권한이 필요한 모델입니다. HuggingFace 약관 동의 및 토큰을 확인해 주세요.',
      );
    }

    var appendMode = false;
    var expectedFileTotal = expectedSizeBytes;

    if (response.statusCode == HttpStatus.partialContent) {
      appendMode = true;
      final parsedTotal = _parseContentRangeTotal(
        response.headers[HttpHeaders.contentRangeHeader],
      );
      if (parsedTotal != null) {
        expectedFileTotal = parsedTotal;
      } else if (response.contentLength != null) {
        expectedFileTotal = existingBytes + response.contentLength!;
      }
    } else if (response.statusCode == HttpStatus.ok) {
      appendMode = false;
      existingBytes = 0;
      if (response.contentLength != null) {
        expectedFileTotal = response.contentLength!;
      }
    } else if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
        expectedSizeBytes > 0 &&
        existingBytes == expectedSizeBytes) {
      // Already fully downloaded into .part; proceed directly to verification.
      expectedFileTotal = existingBytes;
      yield* _verifyAndPromote(
        modelId: modelId,
        partFile: partFile,
        targetFile: targetFile,
        expectedFileTotal: expectedFileTotal,
        expectedSha256: expectedSha256,
        baseOffset: baseOffset,
        overallTotalBytes: overallTotalBytes,
      );
      return;
    } else {
      throw ModelDownloadException(
        '모델 다운로드 실패 (HTTP ${response.statusCode})',
      );
    }

    final sink = partFile.openWrite(
      mode: appendMode ? FileMode.append : FileMode.write,
    );
    var downloadedInFile = existingBytes;
    var wasCancelled = false;

    try {
      await for (final chunk in response.stream) {
        if (_cancelRequested[modelId] == true) {
          wasCancelled = true;
          break;
        }
        sink.add(chunk);
        downloadedInFile += chunk.length;
        final reportedTotal = overallTotalBytes > 0
            ? overallTotalBytes
            : (baseOffset + expectedFileTotal);
        yield ModelDownloadProgress(
          modelId: modelId,
          status: ModelDownloadStatus.downloading,
          downloadedBytes: baseOffset + downloadedInFile,
          totalBytes: reportedTotal,
        );
      }
      await sink.flush();
    } finally {
      await sink.close();
    }

    if (wasCancelled) {
      yield ModelDownloadProgress(
        modelId: modelId,
        status: ModelDownloadStatus.paused,
        downloadedBytes: baseOffset + downloadedInFile,
        totalBytes: overallTotalBytes > 0
            ? overallTotalBytes
            : (baseOffset + expectedFileTotal),
      );
      return;
    }

    yield* _verifyAndPromote(
      modelId: modelId,
      partFile: partFile,
      targetFile: targetFile,
      expectedFileTotal: expectedFileTotal,
      expectedSha256: expectedSha256,
      baseOffset: baseOffset,
      overallTotalBytes: overallTotalBytes,
    );
  }

  Stream<ModelDownloadProgress> _verifyAndPromote({
    required String modelId,
    required File partFile,
    required File targetFile,
    required int expectedFileTotal,
    required String? expectedSha256,
    required int baseOffset,
    required int overallTotalBytes,
  }) async* {
    final actualSize = await partFile.length();
    final reportedTotal =
        overallTotalBytes > 0 ? overallTotalBytes : (baseOffset + actualSize);

    yield ModelDownloadProgress(
      modelId: modelId,
      status: ModelDownloadStatus.verifying,
      downloadedBytes: baseOffset + actualSize,
      totalBytes: reportedTotal,
    );

    if (expectedFileTotal > 0 && actualSize != expectedFileTotal) {
      await _safeDelete(partFile);
      throw ModelDownloadException(
        '다운로드 파일 크기가 일치하지 않아 손상된 파일을 삭제했습니다 ($actualSize != $expectedFileTotal).',
      );
    }

    if (expectedSha256 != null && expectedSha256.trim().isNotEmpty) {
      final ok = await ChecksumUtils.verifyFileSha256(partFile, expectedSha256);
      if (!ok) {
        await _safeDelete(partFile);
        throw const ModelDownloadException(
          'SHA-256 무결성 검증에 실패하여 손상된 모델 파일을 삭제했습니다.',
        );
      }
    }

    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await partFile.rename(targetFile.path);

    yield ModelDownloadProgress(
      modelId: modelId,
      status: ModelDownloadStatus.completed,
      downloadedBytes: baseOffset + actualSize,
      totalBytes: reportedTotal,
    );
  }

  int? _parseContentRangeTotal(String? header) {
    if (header == null) return null;
    final slashIdx = header.lastIndexOf('/');
    if (slashIdx < 0 || slashIdx + 1 >= header.length) return null;
    final totalStr = header.substring(slashIdx + 1).trim();
    if (totalStr == '*') return null;
    return int.tryParse(totalStr);
  }

  Future<void> _safeDelete(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
