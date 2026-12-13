String get platformOperatingSystem => 'web';

bool get isIosPlatform => false;

bool get isWebPlatform => true;

int get currentRssBytes => 0;

int get maxRssBytes => 0;

bool fileExistsSync(String path) => false;

Future<T> runCompute<T>(T Function() computation) => Future.sync(computation);

Future<String?> initDefaultModelsDir() async => null;

Future<String?> saveJsonBackupFile(String filename, String jsonContent) async =>
    null;
