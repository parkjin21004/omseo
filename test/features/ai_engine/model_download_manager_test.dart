import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/features/ai_engine/model_manager/model_catalog.dart';
import 'package:omseo/features/ai_engine/model_manager/model_download_manager.dart';

void main() {
  late Directory tempDir;
  late HttpServer server;
  late Uint8List payloadBytes;
  late String payloadSha256;
  late String? capturedRangeHeader;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('omseo_dl_test_');
    payloadBytes = Uint8List.fromList(
      List<int>.generate(4096, (i) => (i * 31 + 7) & 0xFF),
    );
    payloadSha256 = sha256.convert(payloadBytes).toString();
    capturedRangeHeader = null;

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((HttpRequest req) async {
      capturedRangeHeader = req.headers.value(HttpHeaders.rangeHeader);
      if (capturedRangeHeader != null &&
          capturedRangeHeader!.startsWith('bytes=')) {
        final start = int.parse(
          capturedRangeHeader!.substring('bytes='.length).split('-').first,
        );
        final slice = payloadBytes.sublist(start);
        req.response.statusCode = HttpStatus.partialContent;
        req.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-${payloadBytes.length - 1}/${payloadBytes.length}',
        );
        req.response.contentLength = slice.length;
        req.response.add(slice);
      } else {
        req.response.statusCode = HttpStatus.ok;
        req.response.contentLength = payloadBytes.length;
        req.response.add(payloadBytes);
      }
      await req.response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  ModelArtifactSpec buildSpec({required String sha}) => ModelArtifactSpec(
        id: 'test-model',
        name: 'Test Model',
        kind: ModelArtifactKind.llm,
        description: 'Test',
        filename: 'test_model.litertlm',
        downloadUrl: 'http://${server.address.host}:${server.port}/model.litertlm',
        sizeBytes: payloadBytes.length,
        license: 'Apache-2.0',
        expectedSha256: sha,
      );

  test('resumes partial .part download via HTTP Range and verifies SHA-256',
      () async {
    final spec = buildSpec(sha: payloadSha256);
    final manager = ModelDownloadManager(
      modelsDirectoryResolver: () async => tempDir,
      freeDiskBytesProvider: (_) async => 10 * 1024 * 1024,
    );

    // Pre-seed the first 1024 bytes as an interrupted .part file.
    final partFile = await manager.getPartFile(spec);
    await partFile.writeAsBytes(payloadBytes.sublist(0, 1024), flush: true);

    final events = await manager.downloadModel(spec).toList();
    expect(capturedRangeHeader, 'bytes=1024-');
    expect(events.last.status, ModelDownloadStatus.completed);
    expect(await manager.isModelInstalled(spec), isTrue);
    expect(await partFile.exists(), isFalse);

    final installedBytes = await (await manager.getModelFile(spec)).readAsBytes();
    expect(installedBytes, payloadBytes);
    manager.dispose();
  });

  test('deletes corrupted .part file automatically when SHA-256 fails',
      () async {
    final spec = buildSpec(sha: '0' * 64);
    final manager = ModelDownloadManager(
      modelsDirectoryResolver: () async => tempDir,
      freeDiskBytesProvider: (_) async => 10 * 1024 * 1024,
    );

    final events = await manager.downloadModel(spec).toList();
    expect(events.last.status, ModelDownloadStatus.error);
    expect(events.last.errorMessage, contains('SHA-256'));
    expect(await (await manager.getPartFile(spec)).exists(), isFalse);
    expect(await manager.isModelInstalled(spec), isFalse);
    manager.dispose();
  });

  test('rejects download before network call when free space is under 1.5x',
      () async {
    final spec = buildSpec(sha: payloadSha256);
    final manager = ModelDownloadManager(
      modelsDirectoryResolver: () async => tempDir,
      freeDiskBytesProvider: (_) async => payloadBytes.length, // < 1.5x
    );

    final events = await manager.downloadModel(spec).toList();
    expect(events.single.status, ModelDownloadStatus.error);
    expect(events.single.errorMessage, contains('저장 공간이 부족합니다'));
    expect(capturedRangeHeader, isNull);
    manager.dispose();
  });
}
