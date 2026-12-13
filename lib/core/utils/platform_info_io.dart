import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

String get platformOperatingSystem => Platform.operatingSystem;

bool get isIosPlatform => Platform.isIOS;

bool get isWebPlatform => false;

int get currentRssBytes {
  try {
    return ProcessInfo.currentRss;
  } catch (_) {
    return 0;
  }
}

int get maxRssBytes {
  try {
    return ProcessInfo.maxRss;
  } catch (_) {
    return 0;
  }
}

bool fileExistsSync(String path) => File(path).existsSync();

Future<T> runCompute<T>(T Function() computation) => Isolate.run(computation);

Future<String?> initDefaultModelsDir() async {
  final supportDir = await getApplicationSupportDirectory();
  final modelsDir = Directory(p.join(supportDir.path, 'models'));
  if (!await modelsDir.exists()) {
    await modelsDir.create(recursive: true);
  }
  return modelsDir.path;
}

Future<String?> saveJsonBackupFile(String filename, String jsonContent) async {
  final docDir = await getApplicationDocumentsDirectory();
  final outFile = File(p.join(docDir.path, filename));
  await outFile.writeAsString(jsonContent, flush: true);
  return outFile.path;
}
