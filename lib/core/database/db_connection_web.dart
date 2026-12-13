import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

WasmSqlite3? _sharedSqlite3;
IndexedDbFileSystem? _sharedIdbFs;

/// Loads `web/sqlite3.wasm` once and registers persistent IndexedDB storage.
Future<WasmSqlite3> loadWebSqlite3() async {
  if (_sharedSqlite3 != null) return _sharedSqlite3!;
  final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  final fs = await IndexedDbFileSystem.open(dbName: 'omseo_web_db');
  sqlite3.registerVirtualFileSystem(fs, makeDefault: true);
  _sharedSqlite3 = sqlite3;
  _sharedIdbFs = fs;
  return sqlite3;
}

QueryExecutor openDefaultDatabaseConnection() {
  return LazyDatabase(() async {
    final sqlite3 = await loadWebSqlite3();
    return WasmDatabase(
      sqlite3: sqlite3,
      path: '/omseo_data.sqlite',
      fileSystem: _sharedIdbFs,
    );
  });
}
