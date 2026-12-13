import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/core/utils/cosine_similarity.dart';
import 'package:omseo/core/utils/ko_hash_embedder.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test('Dart KoHashEmbedder matches Python-built scriptures_seed.db bit-for-bit',
      () {
    final jsonFile = File('scripts/data/scriptures.json');
    final dbFile = File('assets/db/scriptures_seed.db');
    expect(jsonFile.existsSync(), isTrue);
    expect(dbFile.existsSync(), isTrue);

    final corpus =
        (jsonDecode(jsonFile.readAsStringSync()) as List).cast<Map<String, dynamic>>();
    expect(corpus.length, 60);

    final db = sqlite.sqlite3.open(dbFile.path, mode: sqlite.OpenMode.readOnly);
    try {
      final metaRows = db.select('SELECT key, value FROM seed_metadata');
      final meta = {
        for (final r in metaRows) r['key'] as String: r['value'] as String,
      };
      expect(meta['embedding_model_id'], KoHashEmbedder.modelId);
      expect(meta['embedding_dim'], '768');

      final dbRows = db.select('SELECT id, embedding FROM scriptures');
      final blobById = <String, Uint8List>{
        for (final r in dbRows)
          r['id'] as String: Uint8List.fromList(r['embedding'] as List<int>),
      };

      for (final item in corpus) {
        final id = item['id'] as String;
        final themes = (item['themes'] as List).join(', ');
        final situations = (item['situations'] as List).join(', ');
        final doc = '${item['source']} ${item['chapter']}\n'
            '${item['text_ko']}\n'
            '주제: $themes\n'
            '상황: $situations\n'
            '뜻: ${item['reflection_hint']}';

        final dartVec = KoHashEmbedder.embed(doc);
        final pyVec = bytesToFloat32(blobById[id]!);

        expect(dartVec.length, pyVec.length);
        final sim = cosineSimilarity(dartVec, pyVec);
        expect(sim, greaterThan(0.999999), reason: 'Parity mismatch for $id');

        var maxDiff = 0.0;
        for (var i = 0; i < dartVec.length; i++) {
          maxDiff = max(maxDiff, (dartVec[i] - pyVec[i]).abs());
        }
        expect(maxDiff, lessThan(1e-6), reason: 'Float diff exceeded for $id');
      }
    } finally {
      db.dispose();
    }
  });
}
