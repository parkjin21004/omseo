// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ScripturesTable extends Scriptures
    with TableInfo<$ScripturesTable, Scripture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScripturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<String> chapter = GeneratedColumn<String>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verseNumberMeta = const VerificationMeta(
    'verseNumber',
  );
  @override
  late final GeneratedColumn<String> verseNumber = GeneratedColumn<String>(
    'verse_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textKoMeta = const VerificationMeta('textKo');
  @override
  late final GeneratedColumn<String> textKo = GeneratedColumn<String>(
    'text_ko',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textOriginalMeta = const VerificationMeta(
    'textOriginal',
  );
  @override
  late final GeneratedColumn<String> textOriginal = GeneratedColumn<String>(
    'text_original',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themesJsonMeta = const VerificationMeta(
    'themesJson',
  );
  @override
  late final GeneratedColumn<String> themesJson = GeneratedColumn<String>(
    'themes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reflectionHintMeta = const VerificationMeta(
    'reflectionHint',
  );
  @override
  late final GeneratedColumn<String> reflectionHint = GeneratedColumn<String>(
    'reflection_hint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staticCommentaryMeta = const VerificationMeta(
    'staticCommentary',
  );
  @override
  late final GeneratedColumn<String> staticCommentary = GeneratedColumn<String>(
    'static_commentary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _embeddingMeta = const VerificationMeta(
    'embedding',
  );
  @override
  late final GeneratedColumn<Uint8List> embedding = GeneratedColumn<Uint8List>(
    'embedding',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    chapter,
    verseNumber,
    textKo,
    textOriginal,
    themesJson,
    reflectionHint,
    staticCommentary,
    embedding,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scriptures';
  @override
  VerificationContext validateIntegrity(
    Insertable<Scripture> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('verse_number')) {
      context.handle(
        _verseNumberMeta,
        verseNumber.isAcceptableOrUnknown(
          data['verse_number']!,
          _verseNumberMeta,
        ),
      );
    }
    if (data.containsKey('text_ko')) {
      context.handle(
        _textKoMeta,
        textKo.isAcceptableOrUnknown(data['text_ko']!, _textKoMeta),
      );
    } else if (isInserting) {
      context.missing(_textKoMeta);
    }
    if (data.containsKey('text_original')) {
      context.handle(
        _textOriginalMeta,
        textOriginal.isAcceptableOrUnknown(
          data['text_original']!,
          _textOriginalMeta,
        ),
      );
    }
    if (data.containsKey('themes_json')) {
      context.handle(
        _themesJsonMeta,
        themesJson.isAcceptableOrUnknown(data['themes_json']!, _themesJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_themesJsonMeta);
    }
    if (data.containsKey('reflection_hint')) {
      context.handle(
        _reflectionHintMeta,
        reflectionHint.isAcceptableOrUnknown(
          data['reflection_hint']!,
          _reflectionHintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reflectionHintMeta);
    }
    if (data.containsKey('static_commentary')) {
      context.handle(
        _staticCommentaryMeta,
        staticCommentary.isAcceptableOrUnknown(
          data['static_commentary']!,
          _staticCommentaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_staticCommentaryMeta);
    }
    if (data.containsKey('embedding')) {
      context.handle(
        _embeddingMeta,
        embedding.isAcceptableOrUnknown(data['embedding']!, _embeddingMeta),
      );
    } else if (isInserting) {
      context.missing(_embeddingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Scripture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Scripture(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter'],
      )!,
      verseNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verse_number'],
      ),
      textKo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_ko'],
      )!,
      textOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_original'],
      ),
      themesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}themes_json'],
      )!,
      reflectionHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reflection_hint'],
      )!,
      staticCommentary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}static_commentary'],
      )!,
      embedding: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}embedding'],
      )!,
    );
  }

  @override
  $ScripturesTable createAlias(String alias) {
    return $ScripturesTable(attachedDatabase, alias);
  }
}

class Scripture extends DataClass implements Insertable<Scripture> {
  final String id;
  final String source;
  final String chapter;
  final String? verseNumber;
  final String textKo;
  final String? textOriginal;
  final String themesJson;
  final String reflectionHint;
  final String staticCommentary;
  final Uint8List embedding;
  const Scripture({
    required this.id,
    required this.source,
    required this.chapter,
    this.verseNumber,
    required this.textKo,
    this.textOriginal,
    required this.themesJson,
    required this.reflectionHint,
    required this.staticCommentary,
    required this.embedding,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    map['chapter'] = Variable<String>(chapter);
    if (!nullToAbsent || verseNumber != null) {
      map['verse_number'] = Variable<String>(verseNumber);
    }
    map['text_ko'] = Variable<String>(textKo);
    if (!nullToAbsent || textOriginal != null) {
      map['text_original'] = Variable<String>(textOriginal);
    }
    map['themes_json'] = Variable<String>(themesJson);
    map['reflection_hint'] = Variable<String>(reflectionHint);
    map['static_commentary'] = Variable<String>(staticCommentary);
    map['embedding'] = Variable<Uint8List>(embedding);
    return map;
  }

  ScripturesCompanion toCompanion(bool nullToAbsent) {
    return ScripturesCompanion(
      id: Value(id),
      source: Value(source),
      chapter: Value(chapter),
      verseNumber: verseNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(verseNumber),
      textKo: Value(textKo),
      textOriginal: textOriginal == null && nullToAbsent
          ? const Value.absent()
          : Value(textOriginal),
      themesJson: Value(themesJson),
      reflectionHint: Value(reflectionHint),
      staticCommentary: Value(staticCommentary),
      embedding: Value(embedding),
    );
  }

  factory Scripture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Scripture(
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      chapter: serializer.fromJson<String>(json['chapter']),
      verseNumber: serializer.fromJson<String?>(json['verseNumber']),
      textKo: serializer.fromJson<String>(json['textKo']),
      textOriginal: serializer.fromJson<String?>(json['textOriginal']),
      themesJson: serializer.fromJson<String>(json['themesJson']),
      reflectionHint: serializer.fromJson<String>(json['reflectionHint']),
      staticCommentary: serializer.fromJson<String>(json['staticCommentary']),
      embedding: serializer.fromJson<Uint8List>(json['embedding']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'chapter': serializer.toJson<String>(chapter),
      'verseNumber': serializer.toJson<String?>(verseNumber),
      'textKo': serializer.toJson<String>(textKo),
      'textOriginal': serializer.toJson<String?>(textOriginal),
      'themesJson': serializer.toJson<String>(themesJson),
      'reflectionHint': serializer.toJson<String>(reflectionHint),
      'staticCommentary': serializer.toJson<String>(staticCommentary),
      'embedding': serializer.toJson<Uint8List>(embedding),
    };
  }

  Scripture copyWith({
    String? id,
    String? source,
    String? chapter,
    Value<String?> verseNumber = const Value.absent(),
    String? textKo,
    Value<String?> textOriginal = const Value.absent(),
    String? themesJson,
    String? reflectionHint,
    String? staticCommentary,
    Uint8List? embedding,
  }) => Scripture(
    id: id ?? this.id,
    source: source ?? this.source,
    chapter: chapter ?? this.chapter,
    verseNumber: verseNumber.present ? verseNumber.value : this.verseNumber,
    textKo: textKo ?? this.textKo,
    textOriginal: textOriginal.present ? textOriginal.value : this.textOriginal,
    themesJson: themesJson ?? this.themesJson,
    reflectionHint: reflectionHint ?? this.reflectionHint,
    staticCommentary: staticCommentary ?? this.staticCommentary,
    embedding: embedding ?? this.embedding,
  );
  Scripture copyWithCompanion(ScripturesCompanion data) {
    return Scripture(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      verseNumber: data.verseNumber.present
          ? data.verseNumber.value
          : this.verseNumber,
      textKo: data.textKo.present ? data.textKo.value : this.textKo,
      textOriginal: data.textOriginal.present
          ? data.textOriginal.value
          : this.textOriginal,
      themesJson: data.themesJson.present
          ? data.themesJson.value
          : this.themesJson,
      reflectionHint: data.reflectionHint.present
          ? data.reflectionHint.value
          : this.reflectionHint,
      staticCommentary: data.staticCommentary.present
          ? data.staticCommentary.value
          : this.staticCommentary,
      embedding: data.embedding.present ? data.embedding.value : this.embedding,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Scripture(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('chapter: $chapter, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('textKo: $textKo, ')
          ..write('textOriginal: $textOriginal, ')
          ..write('themesJson: $themesJson, ')
          ..write('reflectionHint: $reflectionHint, ')
          ..write('staticCommentary: $staticCommentary, ')
          ..write('embedding: $embedding')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    chapter,
    verseNumber,
    textKo,
    textOriginal,
    themesJson,
    reflectionHint,
    staticCommentary,
    $driftBlobEquality.hash(embedding),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Scripture &&
          other.id == this.id &&
          other.source == this.source &&
          other.chapter == this.chapter &&
          other.verseNumber == this.verseNumber &&
          other.textKo == this.textKo &&
          other.textOriginal == this.textOriginal &&
          other.themesJson == this.themesJson &&
          other.reflectionHint == this.reflectionHint &&
          other.staticCommentary == this.staticCommentary &&
          $driftBlobEquality.equals(other.embedding, this.embedding));
}

class ScripturesCompanion extends UpdateCompanion<Scripture> {
  final Value<String> id;
  final Value<String> source;
  final Value<String> chapter;
  final Value<String?> verseNumber;
  final Value<String> textKo;
  final Value<String?> textOriginal;
  final Value<String> themesJson;
  final Value<String> reflectionHint;
  final Value<String> staticCommentary;
  final Value<Uint8List> embedding;
  final Value<int> rowid;
  const ScripturesCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.chapter = const Value.absent(),
    this.verseNumber = const Value.absent(),
    this.textKo = const Value.absent(),
    this.textOriginal = const Value.absent(),
    this.themesJson = const Value.absent(),
    this.reflectionHint = const Value.absent(),
    this.staticCommentary = const Value.absent(),
    this.embedding = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScripturesCompanion.insert({
    required String id,
    required String source,
    required String chapter,
    this.verseNumber = const Value.absent(),
    required String textKo,
    this.textOriginal = const Value.absent(),
    required String themesJson,
    required String reflectionHint,
    required String staticCommentary,
    required Uint8List embedding,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       source = Value(source),
       chapter = Value(chapter),
       textKo = Value(textKo),
       themesJson = Value(themesJson),
       reflectionHint = Value(reflectionHint),
       staticCommentary = Value(staticCommentary),
       embedding = Value(embedding);
  static Insertable<Scripture> custom({
    Expression<String>? id,
    Expression<String>? source,
    Expression<String>? chapter,
    Expression<String>? verseNumber,
    Expression<String>? textKo,
    Expression<String>? textOriginal,
    Expression<String>? themesJson,
    Expression<String>? reflectionHint,
    Expression<String>? staticCommentary,
    Expression<Uint8List>? embedding,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (chapter != null) 'chapter': chapter,
      if (verseNumber != null) 'verse_number': verseNumber,
      if (textKo != null) 'text_ko': textKo,
      if (textOriginal != null) 'text_original': textOriginal,
      if (themesJson != null) 'themes_json': themesJson,
      if (reflectionHint != null) 'reflection_hint': reflectionHint,
      if (staticCommentary != null) 'static_commentary': staticCommentary,
      if (embedding != null) 'embedding': embedding,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScripturesCompanion copyWith({
    Value<String>? id,
    Value<String>? source,
    Value<String>? chapter,
    Value<String?>? verseNumber,
    Value<String>? textKo,
    Value<String?>? textOriginal,
    Value<String>? themesJson,
    Value<String>? reflectionHint,
    Value<String>? staticCommentary,
    Value<Uint8List>? embedding,
    Value<int>? rowid,
  }) {
    return ScripturesCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      chapter: chapter ?? this.chapter,
      verseNumber: verseNumber ?? this.verseNumber,
      textKo: textKo ?? this.textKo,
      textOriginal: textOriginal ?? this.textOriginal,
      themesJson: themesJson ?? this.themesJson,
      reflectionHint: reflectionHint ?? this.reflectionHint,
      staticCommentary: staticCommentary ?? this.staticCommentary,
      embedding: embedding ?? this.embedding,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<String>(chapter.value);
    }
    if (verseNumber.present) {
      map['verse_number'] = Variable<String>(verseNumber.value);
    }
    if (textKo.present) {
      map['text_ko'] = Variable<String>(textKo.value);
    }
    if (textOriginal.present) {
      map['text_original'] = Variable<String>(textOriginal.value);
    }
    if (themesJson.present) {
      map['themes_json'] = Variable<String>(themesJson.value);
    }
    if (reflectionHint.present) {
      map['reflection_hint'] = Variable<String>(reflectionHint.value);
    }
    if (staticCommentary.present) {
      map['static_commentary'] = Variable<String>(staticCommentary.value);
    }
    if (embedding.present) {
      map['embedding'] = Variable<Uint8List>(embedding.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScripturesCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('chapter: $chapter, ')
          ..write('verseNumber: $verseNumber, ')
          ..write('textKo: $textKo, ')
          ..write('textOriginal: $textOriginal, ')
          ..write('themesJson: $themesJson, ')
          ..write('reflectionHint: $reflectionHint, ')
          ..write('staticCommentary: $staticCommentary, ')
          ..write('embedding: $embedding, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DiaryEntriesTable extends DiaryEntries
    with TableInfo<$DiaryEntriesTable, DiaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entryDateMeta = const VerificationMeta(
    'entryDate',
  );
  @override
  late final GeneratedColumn<String> entryDate = GeneratedColumn<String>(
    'entry_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodTagsJsonMeta = const VerificationMeta(
    'moodTagsJson',
  );
  @override
  late final GeneratedColumn<String> moodTagsJson = GeneratedColumn<String>(
    'mood_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scriptureIdMeta = const VerificationMeta(
    'scriptureId',
  );
  @override
  late final GeneratedColumn<String> scriptureId = GeneratedColumn<String>(
    'scripture_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scriptures (id)',
    ),
  );
  static const VerificationMeta _aiReflectionMeta = const VerificationMeta(
    'aiReflection',
  );
  @override
  late final GeneratedColumn<String> aiReflection = GeneratedColumn<String>(
    'ai_reflection',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLlmGeneratedMeta = const VerificationMeta(
    'isLlmGenerated',
  );
  @override
  late final GeneratedColumn<bool> isLlmGenerated = GeneratedColumn<bool>(
    'is_llm_generated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_llm_generated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryDate,
    content,
    moodTagsJson,
    scriptureId,
    aiReflection,
    isLlmGenerated,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiaryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entry_date')) {
      context.handle(
        _entryDateMeta,
        entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('mood_tags_json')) {
      context.handle(
        _moodTagsJsonMeta,
        moodTagsJson.isAcceptableOrUnknown(
          data['mood_tags_json']!,
          _moodTagsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_moodTagsJsonMeta);
    }
    if (data.containsKey('scripture_id')) {
      context.handle(
        _scriptureIdMeta,
        scriptureId.isAcceptableOrUnknown(
          data['scripture_id']!,
          _scriptureIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scriptureIdMeta);
    }
    if (data.containsKey('ai_reflection')) {
      context.handle(
        _aiReflectionMeta,
        aiReflection.isAcceptableOrUnknown(
          data['ai_reflection']!,
          _aiReflectionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_aiReflectionMeta);
    }
    if (data.containsKey('is_llm_generated')) {
      context.handle(
        _isLlmGeneratedMeta,
        isLlmGenerated.isAcceptableOrUnknown(
          data['is_llm_generated']!,
          _isLlmGeneratedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiaryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      entryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_date'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      moodTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood_tags_json'],
      )!,
      scriptureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scripture_id'],
      )!,
      aiReflection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_reflection'],
      )!,
      isLlmGenerated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_llm_generated'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DiaryEntriesTable createAlias(String alias) {
    return $DiaryEntriesTable(attachedDatabase, alias);
  }
}

class DiaryEntry extends DataClass implements Insertable<DiaryEntry> {
  final int id;
  final String entryDate;
  final String content;
  final String moodTagsJson;
  final String scriptureId;
  final String aiReflection;
  final bool isLlmGenerated;
  final int createdAt;
  final int updatedAt;
  const DiaryEntry({
    required this.id,
    required this.entryDate,
    required this.content,
    required this.moodTagsJson,
    required this.scriptureId,
    required this.aiReflection,
    required this.isLlmGenerated,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entry_date'] = Variable<String>(entryDate);
    map['content'] = Variable<String>(content);
    map['mood_tags_json'] = Variable<String>(moodTagsJson);
    map['scripture_id'] = Variable<String>(scriptureId);
    map['ai_reflection'] = Variable<String>(aiReflection);
    map['is_llm_generated'] = Variable<bool>(isLlmGenerated);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DiaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DiaryEntriesCompanion(
      id: Value(id),
      entryDate: Value(entryDate),
      content: Value(content),
      moodTagsJson: Value(moodTagsJson),
      scriptureId: Value(scriptureId),
      aiReflection: Value(aiReflection),
      isLlmGenerated: Value(isLlmGenerated),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DiaryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiaryEntry(
      id: serializer.fromJson<int>(json['id']),
      entryDate: serializer.fromJson<String>(json['entryDate']),
      content: serializer.fromJson<String>(json['content']),
      moodTagsJson: serializer.fromJson<String>(json['moodTagsJson']),
      scriptureId: serializer.fromJson<String>(json['scriptureId']),
      aiReflection: serializer.fromJson<String>(json['aiReflection']),
      isLlmGenerated: serializer.fromJson<bool>(json['isLlmGenerated']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entryDate': serializer.toJson<String>(entryDate),
      'content': serializer.toJson<String>(content),
      'moodTagsJson': serializer.toJson<String>(moodTagsJson),
      'scriptureId': serializer.toJson<String>(scriptureId),
      'aiReflection': serializer.toJson<String>(aiReflection),
      'isLlmGenerated': serializer.toJson<bool>(isLlmGenerated),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DiaryEntry copyWith({
    int? id,
    String? entryDate,
    String? content,
    String? moodTagsJson,
    String? scriptureId,
    String? aiReflection,
    bool? isLlmGenerated,
    int? createdAt,
    int? updatedAt,
  }) => DiaryEntry(
    id: id ?? this.id,
    entryDate: entryDate ?? this.entryDate,
    content: content ?? this.content,
    moodTagsJson: moodTagsJson ?? this.moodTagsJson,
    scriptureId: scriptureId ?? this.scriptureId,
    aiReflection: aiReflection ?? this.aiReflection,
    isLlmGenerated: isLlmGenerated ?? this.isLlmGenerated,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DiaryEntry copyWithCompanion(DiaryEntriesCompanion data) {
    return DiaryEntry(
      id: data.id.present ? data.id.value : this.id,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      content: data.content.present ? data.content.value : this.content,
      moodTagsJson: data.moodTagsJson.present
          ? data.moodTagsJson.value
          : this.moodTagsJson,
      scriptureId: data.scriptureId.present
          ? data.scriptureId.value
          : this.scriptureId,
      aiReflection: data.aiReflection.present
          ? data.aiReflection.value
          : this.aiReflection,
      isLlmGenerated: data.isLlmGenerated.present
          ? data.isLlmGenerated.value
          : this.isLlmGenerated,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiaryEntry(')
          ..write('id: $id, ')
          ..write('entryDate: $entryDate, ')
          ..write('content: $content, ')
          ..write('moodTagsJson: $moodTagsJson, ')
          ..write('scriptureId: $scriptureId, ')
          ..write('aiReflection: $aiReflection, ')
          ..write('isLlmGenerated: $isLlmGenerated, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryDate,
    content,
    moodTagsJson,
    scriptureId,
    aiReflection,
    isLlmGenerated,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiaryEntry &&
          other.id == this.id &&
          other.entryDate == this.entryDate &&
          other.content == this.content &&
          other.moodTagsJson == this.moodTagsJson &&
          other.scriptureId == this.scriptureId &&
          other.aiReflection == this.aiReflection &&
          other.isLlmGenerated == this.isLlmGenerated &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DiaryEntriesCompanion extends UpdateCompanion<DiaryEntry> {
  final Value<int> id;
  final Value<String> entryDate;
  final Value<String> content;
  final Value<String> moodTagsJson;
  final Value<String> scriptureId;
  final Value<String> aiReflection;
  final Value<bool> isLlmGenerated;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const DiaryEntriesCompanion({
    this.id = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.content = const Value.absent(),
    this.moodTagsJson = const Value.absent(),
    this.scriptureId = const Value.absent(),
    this.aiReflection = const Value.absent(),
    this.isLlmGenerated = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DiaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String entryDate,
    required String content,
    required String moodTagsJson,
    required String scriptureId,
    required String aiReflection,
    this.isLlmGenerated = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : entryDate = Value(entryDate),
       content = Value(content),
       moodTagsJson = Value(moodTagsJson),
       scriptureId = Value(scriptureId),
       aiReflection = Value(aiReflection),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DiaryEntry> custom({
    Expression<int>? id,
    Expression<String>? entryDate,
    Expression<String>? content,
    Expression<String>? moodTagsJson,
    Expression<String>? scriptureId,
    Expression<String>? aiReflection,
    Expression<bool>? isLlmGenerated,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryDate != null) 'entry_date': entryDate,
      if (content != null) 'content': content,
      if (moodTagsJson != null) 'mood_tags_json': moodTagsJson,
      if (scriptureId != null) 'scripture_id': scriptureId,
      if (aiReflection != null) 'ai_reflection': aiReflection,
      if (isLlmGenerated != null) 'is_llm_generated': isLlmGenerated,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DiaryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? entryDate,
    Value<String>? content,
    Value<String>? moodTagsJson,
    Value<String>? scriptureId,
    Value<String>? aiReflection,
    Value<bool>? isLlmGenerated,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return DiaryEntriesCompanion(
      id: id ?? this.id,
      entryDate: entryDate ?? this.entryDate,
      content: content ?? this.content,
      moodTagsJson: moodTagsJson ?? this.moodTagsJson,
      scriptureId: scriptureId ?? this.scriptureId,
      aiReflection: aiReflection ?? this.aiReflection,
      isLlmGenerated: isLlmGenerated ?? this.isLlmGenerated,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<String>(entryDate.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (moodTagsJson.present) {
      map['mood_tags_json'] = Variable<String>(moodTagsJson.value);
    }
    if (scriptureId.present) {
      map['scripture_id'] = Variable<String>(scriptureId.value);
    }
    if (aiReflection.present) {
      map['ai_reflection'] = Variable<String>(aiReflection.value);
    }
    if (isLlmGenerated.present) {
      map['is_llm_generated'] = Variable<bool>(isLlmGenerated.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('entryDate: $entryDate, ')
          ..write('content: $content, ')
          ..write('moodTagsJson: $moodTagsJson, ')
          ..write('scriptureId: $scriptureId, ')
          ..write('aiReflection: $aiReflection, ')
          ..write('isLlmGenerated: $isLlmGenerated, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CollectedScripturesTable extends CollectedScriptures
    with TableInfo<$CollectedScripturesTable, CollectedScripture> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectedScripturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scriptureIdMeta = const VerificationMeta(
    'scriptureId',
  );
  @override
  late final GeneratedColumn<String> scriptureId = GeneratedColumn<String>(
    'scripture_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scriptures (id)',
    ),
  );
  static const VerificationMeta _firstMetAtMeta = const VerificationMeta(
    'firstMetAt',
  );
  @override
  late final GeneratedColumn<int> firstMetAt = GeneratedColumn<int>(
    'first_met_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metCountMeta = const VerificationMeta(
    'metCount',
  );
  @override
  late final GeneratedColumn<int> metCount = GeneratedColumn<int>(
    'met_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isBookmarkedMeta = const VerificationMeta(
    'isBookmarked',
  );
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
    'is_bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    scriptureId,
    firstMetAt,
    metCount,
    isBookmarked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collected_scriptures';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectedScripture> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('scripture_id')) {
      context.handle(
        _scriptureIdMeta,
        scriptureId.isAcceptableOrUnknown(
          data['scripture_id']!,
          _scriptureIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scriptureIdMeta);
    }
    if (data.containsKey('first_met_at')) {
      context.handle(
        _firstMetAtMeta,
        firstMetAt.isAcceptableOrUnknown(
          data['first_met_at']!,
          _firstMetAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstMetAtMeta);
    }
    if (data.containsKey('met_count')) {
      context.handle(
        _metCountMeta,
        metCount.isAcceptableOrUnknown(data['met_count']!, _metCountMeta),
      );
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
        _isBookmarkedMeta,
        isBookmarked.isAcceptableOrUnknown(
          data['is_bookmarked']!,
          _isBookmarkedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scriptureId};
  @override
  CollectedScripture map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectedScripture(
      scriptureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scripture_id'],
      )!,
      firstMetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_met_at'],
      )!,
      metCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}met_count'],
      )!,
      isBookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_bookmarked'],
      )!,
    );
  }

  @override
  $CollectedScripturesTable createAlias(String alias) {
    return $CollectedScripturesTable(attachedDatabase, alias);
  }
}

class CollectedScripture extends DataClass
    implements Insertable<CollectedScripture> {
  final String scriptureId;
  final int firstMetAt;
  final int metCount;
  final bool isBookmarked;
  const CollectedScripture({
    required this.scriptureId,
    required this.firstMetAt,
    required this.metCount,
    required this.isBookmarked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['scripture_id'] = Variable<String>(scriptureId);
    map['first_met_at'] = Variable<int>(firstMetAt);
    map['met_count'] = Variable<int>(metCount);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    return map;
  }

  CollectedScripturesCompanion toCompanion(bool nullToAbsent) {
    return CollectedScripturesCompanion(
      scriptureId: Value(scriptureId),
      firstMetAt: Value(firstMetAt),
      metCount: Value(metCount),
      isBookmarked: Value(isBookmarked),
    );
  }

  factory CollectedScripture.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectedScripture(
      scriptureId: serializer.fromJson<String>(json['scriptureId']),
      firstMetAt: serializer.fromJson<int>(json['firstMetAt']),
      metCount: serializer.fromJson<int>(json['metCount']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'scriptureId': serializer.toJson<String>(scriptureId),
      'firstMetAt': serializer.toJson<int>(firstMetAt),
      'metCount': serializer.toJson<int>(metCount),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
    };
  }

  CollectedScripture copyWith({
    String? scriptureId,
    int? firstMetAt,
    int? metCount,
    bool? isBookmarked,
  }) => CollectedScripture(
    scriptureId: scriptureId ?? this.scriptureId,
    firstMetAt: firstMetAt ?? this.firstMetAt,
    metCount: metCount ?? this.metCount,
    isBookmarked: isBookmarked ?? this.isBookmarked,
  );
  CollectedScripture copyWithCompanion(CollectedScripturesCompanion data) {
    return CollectedScripture(
      scriptureId: data.scriptureId.present
          ? data.scriptureId.value
          : this.scriptureId,
      firstMetAt: data.firstMetAt.present
          ? data.firstMetAt.value
          : this.firstMetAt,
      metCount: data.metCount.present ? data.metCount.value : this.metCount,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectedScripture(')
          ..write('scriptureId: $scriptureId, ')
          ..write('firstMetAt: $firstMetAt, ')
          ..write('metCount: $metCount, ')
          ..write('isBookmarked: $isBookmarked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(scriptureId, firstMetAt, metCount, isBookmarked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectedScripture &&
          other.scriptureId == this.scriptureId &&
          other.firstMetAt == this.firstMetAt &&
          other.metCount == this.metCount &&
          other.isBookmarked == this.isBookmarked);
}

class CollectedScripturesCompanion extends UpdateCompanion<CollectedScripture> {
  final Value<String> scriptureId;
  final Value<int> firstMetAt;
  final Value<int> metCount;
  final Value<bool> isBookmarked;
  final Value<int> rowid;
  const CollectedScripturesCompanion({
    this.scriptureId = const Value.absent(),
    this.firstMetAt = const Value.absent(),
    this.metCount = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CollectedScripturesCompanion.insert({
    required String scriptureId,
    required int firstMetAt,
    this.metCount = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : scriptureId = Value(scriptureId),
       firstMetAt = Value(firstMetAt);
  static Insertable<CollectedScripture> custom({
    Expression<String>? scriptureId,
    Expression<int>? firstMetAt,
    Expression<int>? metCount,
    Expression<bool>? isBookmarked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (scriptureId != null) 'scripture_id': scriptureId,
      if (firstMetAt != null) 'first_met_at': firstMetAt,
      if (metCount != null) 'met_count': metCount,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CollectedScripturesCompanion copyWith({
    Value<String>? scriptureId,
    Value<int>? firstMetAt,
    Value<int>? metCount,
    Value<bool>? isBookmarked,
    Value<int>? rowid,
  }) {
    return CollectedScripturesCompanion(
      scriptureId: scriptureId ?? this.scriptureId,
      firstMetAt: firstMetAt ?? this.firstMetAt,
      metCount: metCount ?? this.metCount,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scriptureId.present) {
      map['scripture_id'] = Variable<String>(scriptureId.value);
    }
    if (firstMetAt.present) {
      map['first_met_at'] = Variable<int>(firstMetAt.value);
    }
    if (metCount.present) {
      map['met_count'] = Variable<int>(metCount.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectedScripturesCompanion(')
          ..write('scriptureId: $scriptureId, ')
          ..write('firstMetAt: $firstMetAt, ')
          ..write('metCount: $metCount, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppMetadataTable extends AppMetadata
    with TableInfo<$AppMetadataTable, AppMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetadataData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetadataTable createAlias(String alias) {
    return $AppMetadataTable(attachedDatabase, alias);
  }
}

class AppMetadataData extends DataClass implements Insertable<AppMetadataData> {
  final String key;
  final String value;
  const AppMetadataData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetadataCompanion toCompanion(bool nullToAbsent) {
    return AppMetadataCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetadataData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetadataData copyWith({String? key, String? value}) =>
      AppMetadataData(key: key ?? this.key, value: value ?? this.value);
  AppMetadataData copyWithCompanion(AppMetadataCompanion data) {
    return AppMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetadataData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetadataCompanion extends UpdateCompanion<AppMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetadataCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetadataData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetadataCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetadataCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ScripturesTable scriptures = $ScripturesTable(this);
  late final $DiaryEntriesTable diaryEntries = $DiaryEntriesTable(this);
  late final $CollectedScripturesTable collectedScriptures =
      $CollectedScripturesTable(this);
  late final $AppMetadataTable appMetadata = $AppMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    scriptures,
    diaryEntries,
    collectedScriptures,
    appMetadata,
  ];
}

typedef $$ScripturesTableCreateCompanionBuilder =
    ScripturesCompanion Function({
      required String id,
      required String source,
      required String chapter,
      Value<String?> verseNumber,
      required String textKo,
      Value<String?> textOriginal,
      required String themesJson,
      required String reflectionHint,
      required String staticCommentary,
      required Uint8List embedding,
      Value<int> rowid,
    });
typedef $$ScripturesTableUpdateCompanionBuilder =
    ScripturesCompanion Function({
      Value<String> id,
      Value<String> source,
      Value<String> chapter,
      Value<String?> verseNumber,
      Value<String> textKo,
      Value<String?> textOriginal,
      Value<String> themesJson,
      Value<String> reflectionHint,
      Value<String> staticCommentary,
      Value<Uint8List> embedding,
      Value<int> rowid,
    });

final class $$ScripturesTableReferences
    extends BaseReferences<_$AppDatabase, $ScripturesTable, Scripture> {
  $$ScripturesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DiaryEntriesTable, List<DiaryEntry>>
  _diaryEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.diaryEntries,
    aliasName: $_aliasNameGenerator(
      db.scriptures.id,
      db.diaryEntries.scriptureId,
    ),
  );

  $$DiaryEntriesTableProcessedTableManager get diaryEntriesRefs {
    final manager = $$DiaryEntriesTableTableManager(
      $_db,
      $_db.diaryEntries,
    ).filter((f) => f.scriptureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_diaryEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CollectedScripturesTable,
    List<CollectedScripture>
  >
  _collectedScripturesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.collectedScriptures,
        aliasName: $_aliasNameGenerator(
          db.scriptures.id,
          db.collectedScriptures.scriptureId,
        ),
      );

  $$CollectedScripturesTableProcessedTableManager get collectedScripturesRefs {
    final manager = $$CollectedScripturesTableTableManager(
      $_db,
      $_db.collectedScriptures,
    ).filter((f) => f.scriptureId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _collectedScripturesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ScripturesTableFilterComposer
    extends Composer<_$AppDatabase, $ScripturesTable> {
  $$ScripturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textKo => $composableBuilder(
    column: $table.textKo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textOriginal => $composableBuilder(
    column: $table.textOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themesJson => $composableBuilder(
    column: $table.themesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reflectionHint => $composableBuilder(
    column: $table.reflectionHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get staticCommentary => $composableBuilder(
    column: $table.staticCommentary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> diaryEntriesRefs(
    Expression<bool> Function($$DiaryEntriesTableFilterComposer f) f,
  ) {
    final $$DiaryEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diaryEntries,
      getReferencedColumn: (t) => t.scriptureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiaryEntriesTableFilterComposer(
            $db: $db,
            $table: $db.diaryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> collectedScripturesRefs(
    Expression<bool> Function($$CollectedScripturesTableFilterComposer f) f,
  ) {
    final $$CollectedScripturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.collectedScriptures,
      getReferencedColumn: (t) => t.scriptureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectedScripturesTableFilterComposer(
            $db: $db,
            $table: $db.collectedScriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ScripturesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScripturesTable> {
  $$ScripturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textKo => $composableBuilder(
    column: $table.textKo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textOriginal => $composableBuilder(
    column: $table.textOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themesJson => $composableBuilder(
    column: $table.themesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reflectionHint => $composableBuilder(
    column: $table.reflectionHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get staticCommentary => $composableBuilder(
    column: $table.staticCommentary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get embedding => $composableBuilder(
    column: $table.embedding,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScripturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScripturesTable> {
  $$ScripturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get verseNumber => $composableBuilder(
    column: $table.verseNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textKo =>
      $composableBuilder(column: $table.textKo, builder: (column) => column);

  GeneratedColumn<String> get textOriginal => $composableBuilder(
    column: $table.textOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themesJson => $composableBuilder(
    column: $table.themesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reflectionHint => $composableBuilder(
    column: $table.reflectionHint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get staticCommentary => $composableBuilder(
    column: $table.staticCommentary,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get embedding =>
      $composableBuilder(column: $table.embedding, builder: (column) => column);

  Expression<T> diaryEntriesRefs<T extends Object>(
    Expression<T> Function($$DiaryEntriesTableAnnotationComposer a) f,
  ) {
    final $$DiaryEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.diaryEntries,
      getReferencedColumn: (t) => t.scriptureId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DiaryEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.diaryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> collectedScripturesRefs<T extends Object>(
    Expression<T> Function($$CollectedScripturesTableAnnotationComposer a) f,
  ) {
    final $$CollectedScripturesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.collectedScriptures,
          getReferencedColumn: (t) => t.scriptureId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CollectedScripturesTableAnnotationComposer(
                $db: $db,
                $table: $db.collectedScriptures,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ScripturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScripturesTable,
          Scripture,
          $$ScripturesTableFilterComposer,
          $$ScripturesTableOrderingComposer,
          $$ScripturesTableAnnotationComposer,
          $$ScripturesTableCreateCompanionBuilder,
          $$ScripturesTableUpdateCompanionBuilder,
          (Scripture, $$ScripturesTableReferences),
          Scripture,
          PrefetchHooks Function({
            bool diaryEntriesRefs,
            bool collectedScripturesRefs,
          })
        > {
  $$ScripturesTableTableManager(_$AppDatabase db, $ScripturesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScripturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScripturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScripturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> chapter = const Value.absent(),
                Value<String?> verseNumber = const Value.absent(),
                Value<String> textKo = const Value.absent(),
                Value<String?> textOriginal = const Value.absent(),
                Value<String> themesJson = const Value.absent(),
                Value<String> reflectionHint = const Value.absent(),
                Value<String> staticCommentary = const Value.absent(),
                Value<Uint8List> embedding = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScripturesCompanion(
                id: id,
                source: source,
                chapter: chapter,
                verseNumber: verseNumber,
                textKo: textKo,
                textOriginal: textOriginal,
                themesJson: themesJson,
                reflectionHint: reflectionHint,
                staticCommentary: staticCommentary,
                embedding: embedding,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String source,
                required String chapter,
                Value<String?> verseNumber = const Value.absent(),
                required String textKo,
                Value<String?> textOriginal = const Value.absent(),
                required String themesJson,
                required String reflectionHint,
                required String staticCommentary,
                required Uint8List embedding,
                Value<int> rowid = const Value.absent(),
              }) => ScripturesCompanion.insert(
                id: id,
                source: source,
                chapter: chapter,
                verseNumber: verseNumber,
                textKo: textKo,
                textOriginal: textOriginal,
                themesJson: themesJson,
                reflectionHint: reflectionHint,
                staticCommentary: staticCommentary,
                embedding: embedding,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ScripturesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({diaryEntriesRefs = false, collectedScripturesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (diaryEntriesRefs) db.diaryEntries,
                    if (collectedScripturesRefs) db.collectedScriptures,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (diaryEntriesRefs)
                        await $_getPrefetchedData<
                          Scripture,
                          $ScripturesTable,
                          DiaryEntry
                        >(
                          currentTable: table,
                          referencedTable: $$ScripturesTableReferences
                              ._diaryEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScripturesTableReferences(
                                db,
                                table,
                                p0,
                              ).diaryEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scriptureId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (collectedScripturesRefs)
                        await $_getPrefetchedData<
                          Scripture,
                          $ScripturesTable,
                          CollectedScripture
                        >(
                          currentTable: table,
                          referencedTable: $$ScripturesTableReferences
                              ._collectedScripturesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScripturesTableReferences(
                                db,
                                table,
                                p0,
                              ).collectedScripturesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scriptureId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ScripturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScripturesTable,
      Scripture,
      $$ScripturesTableFilterComposer,
      $$ScripturesTableOrderingComposer,
      $$ScripturesTableAnnotationComposer,
      $$ScripturesTableCreateCompanionBuilder,
      $$ScripturesTableUpdateCompanionBuilder,
      (Scripture, $$ScripturesTableReferences),
      Scripture,
      PrefetchHooks Function({
        bool diaryEntriesRefs,
        bool collectedScripturesRefs,
      })
    >;
typedef $$DiaryEntriesTableCreateCompanionBuilder =
    DiaryEntriesCompanion Function({
      Value<int> id,
      required String entryDate,
      required String content,
      required String moodTagsJson,
      required String scriptureId,
      required String aiReflection,
      Value<bool> isLlmGenerated,
      required int createdAt,
      required int updatedAt,
    });
typedef $$DiaryEntriesTableUpdateCompanionBuilder =
    DiaryEntriesCompanion Function({
      Value<int> id,
      Value<String> entryDate,
      Value<String> content,
      Value<String> moodTagsJson,
      Value<String> scriptureId,
      Value<String> aiReflection,
      Value<bool> isLlmGenerated,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$DiaryEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $DiaryEntriesTable, DiaryEntry> {
  $$DiaryEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ScripturesTable _scriptureIdTable(_$AppDatabase db) =>
      db.scriptures.createAlias(
        $_aliasNameGenerator(db.diaryEntries.scriptureId, db.scriptures.id),
      );

  $$ScripturesTableProcessedTableManager get scriptureId {
    final $_column = $_itemColumn<String>('scripture_id')!;

    final manager = $$ScripturesTableTableManager(
      $_db,
      $_db.scriptures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scriptureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DiaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moodTagsJson => $composableBuilder(
    column: $table.moodTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiReflection => $composableBuilder(
    column: $table.aiReflection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLlmGenerated => $composableBuilder(
    column: $table.isLlmGenerated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ScripturesTableFilterComposer get scriptureId {
    final $$ScripturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableFilterComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moodTagsJson => $composableBuilder(
    column: $table.moodTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiReflection => $composableBuilder(
    column: $table.aiReflection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLlmGenerated => $composableBuilder(
    column: $table.isLlmGenerated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScripturesTableOrderingComposer get scriptureId {
    final $$ScripturesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableOrderingComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiaryEntriesTable> {
  $$DiaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get moodTagsJson => $composableBuilder(
    column: $table.moodTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiReflection => $composableBuilder(
    column: $table.aiReflection,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLlmGenerated => $composableBuilder(
    column: $table.isLlmGenerated,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ScripturesTableAnnotationComposer get scriptureId {
    final $$ScripturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableAnnotationComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DiaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiaryEntriesTable,
          DiaryEntry,
          $$DiaryEntriesTableFilterComposer,
          $$DiaryEntriesTableOrderingComposer,
          $$DiaryEntriesTableAnnotationComposer,
          $$DiaryEntriesTableCreateCompanionBuilder,
          $$DiaryEntriesTableUpdateCompanionBuilder,
          (DiaryEntry, $$DiaryEntriesTableReferences),
          DiaryEntry,
          PrefetchHooks Function({bool scriptureId})
        > {
  $$DiaryEntriesTableTableManager(_$AppDatabase db, $DiaryEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiaryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> entryDate = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> moodTagsJson = const Value.absent(),
                Value<String> scriptureId = const Value.absent(),
                Value<String> aiReflection = const Value.absent(),
                Value<bool> isLlmGenerated = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DiaryEntriesCompanion(
                id: id,
                entryDate: entryDate,
                content: content,
                moodTagsJson: moodTagsJson,
                scriptureId: scriptureId,
                aiReflection: aiReflection,
                isLlmGenerated: isLlmGenerated,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String entryDate,
                required String content,
                required String moodTagsJson,
                required String scriptureId,
                required String aiReflection,
                Value<bool> isLlmGenerated = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => DiaryEntriesCompanion.insert(
                id: id,
                entryDate: entryDate,
                content: content,
                moodTagsJson: moodTagsJson,
                scriptureId: scriptureId,
                aiReflection: aiReflection,
                isLlmGenerated: isLlmGenerated,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DiaryEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scriptureId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (scriptureId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scriptureId,
                                referencedTable: $$DiaryEntriesTableReferences
                                    ._scriptureIdTable(db),
                                referencedColumn: $$DiaryEntriesTableReferences
                                    ._scriptureIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DiaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiaryEntriesTable,
      DiaryEntry,
      $$DiaryEntriesTableFilterComposer,
      $$DiaryEntriesTableOrderingComposer,
      $$DiaryEntriesTableAnnotationComposer,
      $$DiaryEntriesTableCreateCompanionBuilder,
      $$DiaryEntriesTableUpdateCompanionBuilder,
      (DiaryEntry, $$DiaryEntriesTableReferences),
      DiaryEntry,
      PrefetchHooks Function({bool scriptureId})
    >;
typedef $$CollectedScripturesTableCreateCompanionBuilder =
    CollectedScripturesCompanion Function({
      required String scriptureId,
      required int firstMetAt,
      Value<int> metCount,
      Value<bool> isBookmarked,
      Value<int> rowid,
    });
typedef $$CollectedScripturesTableUpdateCompanionBuilder =
    CollectedScripturesCompanion Function({
      Value<String> scriptureId,
      Value<int> firstMetAt,
      Value<int> metCount,
      Value<bool> isBookmarked,
      Value<int> rowid,
    });

final class $$CollectedScripturesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CollectedScripturesTable,
          CollectedScripture
        > {
  $$CollectedScripturesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScripturesTable _scriptureIdTable(_$AppDatabase db) =>
      db.scriptures.createAlias(
        $_aliasNameGenerator(
          db.collectedScriptures.scriptureId,
          db.scriptures.id,
        ),
      );

  $$ScripturesTableProcessedTableManager get scriptureId {
    final $_column = $_itemColumn<String>('scripture_id')!;

    final manager = $$ScripturesTableTableManager(
      $_db,
      $_db.scriptures,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scriptureIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CollectedScripturesTableFilterComposer
    extends Composer<_$AppDatabase, $CollectedScripturesTable> {
  $$CollectedScripturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get firstMetAt => $composableBuilder(
    column: $table.firstMetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metCount => $composableBuilder(
    column: $table.metCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnFilters(column),
  );

  $$ScripturesTableFilterComposer get scriptureId {
    final $$ScripturesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableFilterComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectedScripturesTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectedScripturesTable> {
  $$CollectedScripturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get firstMetAt => $composableBuilder(
    column: $table.firstMetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metCount => $composableBuilder(
    column: $table.metCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScripturesTableOrderingComposer get scriptureId {
    final $$ScripturesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableOrderingComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectedScripturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectedScripturesTable> {
  $$CollectedScripturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get firstMetAt => $composableBuilder(
    column: $table.firstMetAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metCount =>
      $composableBuilder(column: $table.metCount, builder: (column) => column);

  GeneratedColumn<bool> get isBookmarked => $composableBuilder(
    column: $table.isBookmarked,
    builder: (column) => column,
  );

  $$ScripturesTableAnnotationComposer get scriptureId {
    final $$ScripturesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scriptureId,
      referencedTable: $db.scriptures,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScripturesTableAnnotationComposer(
            $db: $db,
            $table: $db.scriptures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CollectedScripturesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectedScripturesTable,
          CollectedScripture,
          $$CollectedScripturesTableFilterComposer,
          $$CollectedScripturesTableOrderingComposer,
          $$CollectedScripturesTableAnnotationComposer,
          $$CollectedScripturesTableCreateCompanionBuilder,
          $$CollectedScripturesTableUpdateCompanionBuilder,
          (CollectedScripture, $$CollectedScripturesTableReferences),
          CollectedScripture,
          PrefetchHooks Function({bool scriptureId})
        > {
  $$CollectedScripturesTableTableManager(
    _$AppDatabase db,
    $CollectedScripturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectedScripturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectedScripturesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CollectedScripturesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> scriptureId = const Value.absent(),
                Value<int> firstMetAt = const Value.absent(),
                Value<int> metCount = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectedScripturesCompanion(
                scriptureId: scriptureId,
                firstMetAt: firstMetAt,
                metCount: metCount,
                isBookmarked: isBookmarked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String scriptureId,
                required int firstMetAt,
                Value<int> metCount = const Value.absent(),
                Value<bool> isBookmarked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CollectedScripturesCompanion.insert(
                scriptureId: scriptureId,
                firstMetAt: firstMetAt,
                metCount: metCount,
                isBookmarked: isBookmarked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CollectedScripturesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({scriptureId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (scriptureId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.scriptureId,
                                referencedTable:
                                    $$CollectedScripturesTableReferences
                                        ._scriptureIdTable(db),
                                referencedColumn:
                                    $$CollectedScripturesTableReferences
                                        ._scriptureIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CollectedScripturesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectedScripturesTable,
      CollectedScripture,
      $$CollectedScripturesTableFilterComposer,
      $$CollectedScripturesTableOrderingComposer,
      $$CollectedScripturesTableAnnotationComposer,
      $$CollectedScripturesTableCreateCompanionBuilder,
      $$CollectedScripturesTableUpdateCompanionBuilder,
      (CollectedScripture, $$CollectedScripturesTableReferences),
      CollectedScripture,
      PrefetchHooks Function({bool scriptureId})
    >;
typedef $$AppMetadataTableCreateCompanionBuilder =
    AppMetadataCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppMetadataTableUpdateCompanionBuilder =
    AppMetadataCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetadataTable> {
  $$AppMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetadataTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetadataTable,
          AppMetadataData,
          $$AppMetadataTableFilterComposer,
          $$AppMetadataTableOrderingComposer,
          $$AppMetadataTableAnnotationComposer,
          $$AppMetadataTableCreateCompanionBuilder,
          $$AppMetadataTableUpdateCompanionBuilder,
          (
            AppMetadataData,
            BaseReferences<_$AppDatabase, $AppMetadataTable, AppMetadataData>,
          ),
          AppMetadataData,
          PrefetchHooks Function()
        > {
  $$AppMetadataTableTableManager(_$AppDatabase db, $AppMetadataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetadataTable,
      AppMetadataData,
      $$AppMetadataTableFilterComposer,
      $$AppMetadataTableOrderingComposer,
      $$AppMetadataTableAnnotationComposer,
      $$AppMetadataTableCreateCompanionBuilder,
      $$AppMetadataTableUpdateCompanionBuilder,
      (
        AppMetadataData,
        BaseReferences<_$AppDatabase, $AppMetadataTable, AppMetadataData>,
      ),
      AppMetadataData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ScripturesTableTableManager get scriptures =>
      $$ScripturesTableTableManager(_db, _db.scriptures);
  $$DiaryEntriesTableTableManager get diaryEntries =>
      $$DiaryEntriesTableTableManager(_db, _db.diaryEntries);
  $$CollectedScripturesTableTableManager get collectedScriptures =>
      $$CollectedScripturesTableTableManager(_db, _db.collectedScriptures);
  $$AppMetadataTableTableManager get appMetadata =>
      $$AppMetadataTableTableManager(_db, _db.appMetadata);
}
