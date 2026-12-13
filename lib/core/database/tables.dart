import 'package:drift/drift.dart';

/// Master Buddhist scripture table seeded from `assets/db/scriptures_seed.db`.
class Scriptures extends Table {
  TextColumn get id => text()();
  TextColumn get source => text()();
  TextColumn get chapter => text()();
  TextColumn get verseNumber => text().nullable()();
  TextColumn get textKo => text()();
  TextColumn get textOriginal => text().nullable()();
  TextColumn get themesJson => text()();
  TextColumn get reflectionHint => text()();
  TextColumn get staticCommentary => text()();
  BlobColumn get embedding => blob()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Daily user diary entries paired with the matched scripture and reflection.
class DiaryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entryDate => text().unique()();
  TextColumn get content => text()();
  TextColumn get moodTagsJson => text()();
  TextColumn get scriptureId => text().references(Scriptures, #id)();
  TextColumn get aiReflection => text()();
  BoolColumn get isLlmGenerated =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// Unlocked scripture collection progress and user bookmarks (`서고`).
class CollectedScriptures extends Table {
  TextColumn get scriptureId => text().references(Scriptures, #id)();
  IntColumn get firstMetAt => integer()();
  IntColumn get metCount => integer().withDefault(const Constant(1))();
  BoolColumn get isBookmarked =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {scriptureId};
}

/// Key-value metadata tracking seed DB embedding model ID and schema info.
class AppMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
