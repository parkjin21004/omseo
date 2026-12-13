import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Joined view of a diary entry and its matched scripture verse.
class DiaryEntryWithScripture {
  const DiaryEntryWithScripture({
    required this.entry,
    required this.scripture,
  });

  final DiaryEntry entry;
  final Scripture scripture;
}

extension ScriptureJsonX on Scripture {
  List<String> get themes {
    final decoded = jsonDecode(themesJson);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList(growable: false);
    }
    return const [];
  }

  String get formattedCitation {
    final verseSuffix =
        (verseNumber != null && verseNumber!.trim().isNotEmpty)
            ? ' · 제$verseNumber구'
            : '';
    return '《$source》 $chapter$verseSuffix';
  }
}

extension DiaryEntryJsonX on DiaryEntry {
  List<String> get moodTags {
    final decoded = jsonDecode(moodTagsJson);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList(growable: false);
    }
    return const [];
  }
}

LazyDatabase _openDefaultConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dir.path, 'omseo_data.sqlite'));
    return NativeDatabase.createInBackground(dbFile);
  });
}

@DriftDatabase(
  tables: [Scriptures, DiaryEntries, CollectedScriptures, AppMetadata],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openDefaultConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Formats [date] as `'YYYY-MM-DD'`.
  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<List<Scripture>> getAllScriptures() =>
      (select(scriptures)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  Stream<List<Scripture>> watchAllScriptures() =>
      (select(scriptures)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<Scripture?> getScriptureById(String id) =>
      (select(scriptures)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<String?> getSeedMetadataValue(String key) async {
    final row = await (select(appMetadata)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<String?> getSeedEmbeddingModelId() =>
      getSeedMetadataValue('embedding_model_id');

  /// Returns scripture IDs recommended within the last [withinDays] days.
  ///
  /// When [excludeEntryDate] is supplied, that day's own existing record is
  /// excluded so re-editing today's diary does not self-penalize.
  Future<Set<String>> getRecentScriptureIds({
    required int withinDays,
    String? excludeEntryDate,
    DateTime? now,
  }) async {
    final anchor = now ?? DateTime.now();
    final cutoffDate = anchor.subtract(Duration(days: withinDays));
    final cutoffKey = formatDateKey(
      DateTime(cutoffDate.year, cutoffDate.month, cutoffDate.day),
    );

    final query = select(diaryEntries)
      ..where((t) => t.entryDate.isBiggerOrEqualValue(cutoffKey));
    final rows = await query.get();
    return rows
        .where((r) => excludeEntryDate == null || r.entryDate != excludeEntryDate)
        .map((r) => r.scriptureId)
        .toSet();
  }

  /// Inserts or updates a diary entry for [entryDate] and updates `서고`
  /// collection counts in a single transaction.
  Future<void> upsertDiaryAndCollectScripture({
    required String entryDate,
    required String content,
    required List<String> moodTags,
    required String scriptureId,
    required String aiReflection,
    required bool isLlmGenerated,
    DateTime? timestamp,
  }) async {
    final nowMs = (timestamp ?? DateTime.now()).millisecondsSinceEpoch;
    final tagsJson = jsonEncode(moodTags);

    await transaction(() async {
      final existingDiary = await (select(diaryEntries)
            ..where((t) => t.entryDate.equals(entryDate)))
          .getSingleOrNull();

      final shouldIncrementCollection =
          existingDiary == null || existingDiary.scriptureId != scriptureId;

      if (existingDiary == null) {
        await into(diaryEntries).insert(
          DiaryEntriesCompanion.insert(
            entryDate: entryDate,
            content: content,
            moodTagsJson: tagsJson,
            scriptureId: scriptureId,
            aiReflection: aiReflection,
            isLlmGenerated: Value(isLlmGenerated),
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
        );
      } else {
        await (update(diaryEntries)
              ..where((t) => t.id.equals(existingDiary.id)))
            .write(
          DiaryEntriesCompanion(
            content: Value(content),
            moodTagsJson: Value(tagsJson),
            scriptureId: Value(scriptureId),
            aiReflection: Value(aiReflection),
            isLlmGenerated: Value(isLlmGenerated),
            updatedAt: Value(nowMs),
          ),
        );
      }

      final existingCollected = await (select(collectedScriptures)
            ..where((t) => t.scriptureId.equals(scriptureId)))
          .getSingleOrNull();

      if (existingCollected == null) {
        await into(collectedScriptures).insert(
          CollectedScripturesCompanion.insert(
            scriptureId: scriptureId,
            firstMetAt: nowMs,
            metCount: const Value(1),
            isBookmarked: const Value(false),
          ),
        );
      } else if (shouldIncrementCollection) {
        await (update(collectedScriptures)
              ..where((t) => t.scriptureId.equals(scriptureId)))
            .write(
          CollectedScripturesCompanion(
            metCount: Value(existingCollected.metCount + 1),
          ),
        );
      }
    });
  }

  /// Updates only diary content and mood tags for an existing entry.
  Future<void> updateDiaryContentOnly({
    required int id,
    required String content,
    required List<String> moodTags,
    DateTime? timestamp,
  }) async {
    final nowMs = (timestamp ?? DateTime.now()).millisecondsSinceEpoch;
    await (update(diaryEntries)..where((t) => t.id.equals(id))).write(
      DiaryEntriesCompanion(
        content: Value(content),
        moodTagsJson: Value(jsonEncode(moodTags)),
        updatedAt: Value(nowMs),
      ),
    );
  }

  Future<int> deleteDiaryEntry(int id) =>
      (delete(diaryEntries)..where((t) => t.id.equals(id))).go();

  Future<DiaryEntryWithScripture?> getDiaryForDate(String entryDate) async {
    final query = select(diaryEntries).join([
      innerJoin(scriptures, scriptures.id.equalsExp(diaryEntries.scriptureId)),
    ])
      ..where(diaryEntries.entryDate.equals(entryDate));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return DiaryEntryWithScripture(
      entry: row.readTable(diaryEntries),
      scripture: row.readTable(scriptures),
    );
  }

  Stream<DiaryEntryWithScripture?> watchDiaryForDate(String entryDate) {
    final query = select(diaryEntries).join([
      innerJoin(scriptures, scriptures.id.equalsExp(diaryEntries.scriptureId)),
    ])
      ..where(diaryEntries.entryDate.equals(entryDate));
    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      return DiaryEntryWithScripture(
        entry: row.readTable(diaryEntries),
        scripture: row.readTable(scriptures),
      );
    });
  }

  Stream<List<DiaryEntryWithScripture>> watchAllDiaryEntriesWithScripture() {
    final query = select(diaryEntries).join([
      innerJoin(scriptures, scriptures.id.equalsExp(diaryEntries.scriptureId)),
    ])
      ..orderBy([OrderingTerm.desc(diaryEntries.entryDate)]);
    return query.watch().map((rows) {
      return rows
          .map(
            (r) => DiaryEntryWithScripture(
              entry: r.readTable(diaryEntries),
              scripture: r.readTable(scriptures),
            ),
          )
          .toList(growable: false);
    });
  }

  Stream<Map<String, CollectedScripture>> watchCollectedScripturesMap() {
    return select(collectedScriptures).watch().map((rows) {
      return {for (final row in rows) row.scriptureId: row};
    });
  }

  Future<void> toggleBookmark(String scriptureId) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      final existing = await (select(collectedScriptures)
            ..where((t) => t.scriptureId.equals(scriptureId)))
          .getSingleOrNull();
      if (existing == null) {
        await into(collectedScriptures).insert(
          CollectedScripturesCompanion.insert(
            scriptureId: scriptureId,
            firstMetAt: nowMs,
            metCount: const Value(1),
            isBookmarked: const Value(true),
          ),
        );
      } else {
        await (update(collectedScriptures)
              ..where((t) => t.scriptureId.equals(scriptureId)))
            .write(
          CollectedScripturesCompanion(
            isBookmarked: Value(!existing.isBookmarked),
          ),
        );
      }
    });
  }

  /// Watches total recorded diary entries driving the 108 Mala beads counter.
  Stream<int> watchTotalReflectionCount() =>
      select(diaryEntries).watch().map((rows) => rows.length);

  /// Exports user diaries and collection state as formatted JSON (no embeddings).
  Future<String> exportAllDataToJson({DateTime? exportedAt}) async {
    final diaries = await (select(diaryEntries)
          ..orderBy([(t) => OrderingTerm.desc(t.entryDate)]))
        .get();
    final collected = await (select(collectedScriptures)
          ..orderBy([(t) => OrderingTerm.asc(t.scriptureId)]))
        .get();
    final scriptureMap = {
      for (final s in await getAllScriptures()) s.id: s,
    };
    final metaRows = await select(appMetadata).get();

    final payload = {
      'app': 'OMSEO (옴서 · ॐ書)',
      'schema_version': schemaVersion,
      'exported_at': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'metadata': {for (final m in metaRows) m.key: m.value},
      'diary_entries': diaries.map((d) {
        final sc = scriptureMap[d.scriptureId];
        return {
          'id': d.id,
          'entry_date': d.entryDate,
          'mood_tags': d.moodTags,
          'content': d.content,
          'scripture_id': d.scriptureId,
          'scripture_citation': sc?.formattedCitation,
          'scripture_text_ko': sc?.textKo,
          'ai_reflection': d.aiReflection,
          'is_llm_generated': d.isLlmGenerated,
          'created_at': d.createdAt,
          'updated_at': d.updatedAt,
        };
      }).toList(growable: false),
      'collected_scriptures': collected.map((c) {
        return {
          'scripture_id': c.scriptureId,
          'first_met_at': c.firstMetAt,
          'met_count': c.metCount,
          'is_bookmarked': c.isBookmarked,
        };
      }).toList(growable: false),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
