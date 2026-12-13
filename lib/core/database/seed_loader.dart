import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'app_database.dart';

/// Synchronizes the pre-embedded scripture seed database into [AppDatabase].
abstract final class SeedLoader {
  static const String defaultAssetPath = 'assets/db/scriptures_seed.db';

  /// Copies the bundled [assetPath] to a temporary file and upserts all seed
  /// scriptures and metadata into [db] if needed (or when [forceResync] is true).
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
    final tempDir = await getTemporaryDirectory();
    final tempSeedFile = File(p.join(tempDir.path, 'omseo_seed_copy.db'));
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
    await tempSeedFile.writeAsBytes(bytes, flush: true);
    try {
      return await syncFromFile(db, tempSeedFile);
    } finally {
      if (await tempSeedFile.exists()) {
        await tempSeedFile.delete();
      }
    }
  }

  /// Reads pre-embedded scriptures and `seed_metadata` directly from [seedFile]
  /// and upserts them into [db].
  static Future<int> syncFromFile(AppDatabase db, File seedFile) async {
    if (!await seedFile.exists()) {
      throw FileSystemException(
        'Seed scripture database not found',
        seedFile.path,
      );
    }

    final seedDb = sqlite.sqlite3.open(
      seedFile.path,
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
    }
  }
}
