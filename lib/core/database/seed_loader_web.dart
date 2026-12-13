import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqlite3/wasm.dart' as sqlite;
import 'package:typed_data/typed_buffers.dart';

import 'app_database.dart';
import 'db_connection_web.dart';

/// Web implementation of [SeedLoader] reading `assets/db/scriptures_seed.db`
/// directly via `sqlite3.wasm` + [sqlite.InMemoryFileSystem].
abstract final class SeedLoader {
  static const String defaultAssetPath = 'assets/db/scriptures_seed.db';
  static const String _seedVfsName = 'omseo-seed-mem-vfs';
  static sqlite.InMemoryFileSystem? _seedVfs;

  static Future<int> syncFromAsset(
    AppDatabase db, {
    String assetPath = defaultAssetPath,
    bool forceResync = false,
  }) async {
    final existing = await db.getAllScriptures();
    final currentModelId = await db.getSeedEmbeddingModelId();
    if (!forceResync && existing.isNotEmpty && currentModelId != null) {
      return existing.length;
    }

    final byteData = await rootBundle.load(assetPath);
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );

    final wasmSqlite = await loadWebSqlite3();
    if (_seedVfs == null) {
      _seedVfs = sqlite.InMemoryFileSystem(name: _seedVfsName);
      wasmSqlite.registerVirtualFileSystem(_seedVfs!);
    }
    _seedVfs!.fileData['/seed.db'] = Uint8Buffer()..addAll(bytes);

    final seedDb = wasmSqlite.open(
      '/seed.db',
      vfs: _seedVfsName,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      final metaResult = seedDb.select('SELECT key, value FROM seed_metadata');
      final rows = seedDb.select('''
        SELECT id, source, chapter, verse_number, text_ko, text_original,
               themes_json, reflection_hint, static_commentary, embedding
        FROM scriptures
      ''');

      final scriptureCompanions = <ScripturesCompanion>[];
      for (final row in rows) {
        final rawBlob = row['embedding'];
        final Uint8List blobBytes = rawBlob is Uint8List
            ? Uint8List.fromList(rawBlob)
            : Uint8List.fromList((rawBlob as List<int>));

        scriptureCompanions.add(
          ScripturesCompanion.insert(
            id: row['id'] as String,
            source: row['source'] as String,
            chapter: row['chapter'] as String,
            verseNumber: Value(row['verse_number'] as String?),
            textKo: row['text_ko'] as String,
            textOriginal: Value(row['text_original'] as String?),
            themesJson: row['themes_json'] as String,
            reflectionHint: row['reflection_hint'] as String,
            staticCommentary: row['static_commentary'] as String,
            embedding: blobBytes,
          ),
        );
      }

      final metadataCompanions = <AppMetadataCompanion>[
        for (final row in metaResult)
          AppMetadataCompanion.insert(
            key: row['key'] as String,
            value: row['value'] as String,
          ),
      ];

      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(db.scriptures, scriptureCompanions);
        batch.insertAllOnConflictUpdate(db.appMetadata, metadataCompanions);
      });

      return scriptureCompanions.length;
    } finally {
      seedDb.dispose();
      _seedVfs?.fileData.remove('/seed.db');
    }
  }
}
