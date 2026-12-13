import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/core/database/app_database.dart';
import 'package:omseo/core/database/seed_loader.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await SeedLoader.syncFromFile(db, File('assets/db/scriptures_seed.db'));
  });

  tearDown(() async {
    await db.close();
  });

  test('SeedLoader loads all 60 scriptures and metadata', () async {
    final scriptures = await db.getAllScriptures();
    expect(scriptures.length, 60);
    expect(await db.getSeedEmbeddingModelId(), 'ko-hash-768-v1');

    final first = await db.getScriptureById('dhp_001');
    expect(first, isNotNull);
    expect(first!.source, '법구경');
    expect(first.embedding.length, 768 * 4);
  });

  test('upsertDiaryAndCollectScripture tracks diary, metCount, and bookmarks',
      () async {
    final ts = DateTime(2026, 12, 13, 21, 30);
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-12-13',
      content: '오늘은 야근이 길었지만 숨을 고르며 하루를 마무리했다.',
      moodTags: ['피로', '평온'],
      scriptureId: 'dhp_012',
      aiReflection: '긴 하루를 건너오신 만큼 깊은 쉼이 필요해 보입니다.',
      isLlmGenerated: false,
      timestamp: ts,
    );

    final entry = await db.getDiaryForDate('2026-12-13');
    expect(entry, isNotNull);
    expect(entry!.entry.moodTags, ['피로', '평온']);
    expect(entry.scripture.id, 'dhp_012');

    var collected = await db.watchCollectedScripturesMap().first;
    expect(collected['dhp_012']?.metCount, 1);
    expect(collected['dhp_012']?.isBookmarked, isFalse);

    // Re-editing the same day with the same scripture should not inflate metCount.
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-12-13',
      content: '조금 더 차분하게 다듬어 쓴 오늘의 일기.',
      moodTags: ['평온'],
      scriptureId: 'dhp_012',
      aiReflection: '고요한 밤입니다.',
      isLlmGenerated: false,
      timestamp: ts.add(const Duration(minutes: 5)),
    );
    collected = await db.watchCollectedScripturesMap().first;
    expect(collected['dhp_012']?.metCount, 1);

    await db.toggleBookmark('dhp_012');
    collected = await db.watchCollectedScripturesMap().first;
    expect(collected['dhp_012']?.isBookmarked, isTrue);

    expect(await db.watchTotalReflectionCount().first, 1);
  });

  test('getRecentScriptureIds respects 14-day window and excludeEntryDate',
      () async {
    final now = DateTime(2026, 12, 13);
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-12-10',
      content: '최근 일기',
      moodTags: ['번뇌'],
      scriptureId: 'dhp_001',
      aiReflection: '회답',
      isLlmGenerated: false,
    );
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-11-20',
      content: '오래된 일기',
      moodTags: ['감사'],
      scriptureId: 'dhp_002',
      aiReflection: '회답',
      isLlmGenerated: false,
    );
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-12-13',
      content: '오늘 일기',
      moodTags: ['평온'],
      scriptureId: 'snp_008',
      aiReflection: '회답',
      isLlmGenerated: false,
    );

    final recent = await db.getRecentScriptureIds(
      withinDays: 14,
      excludeEntryDate: '2026-12-13',
      now: now,
    );
    expect(recent, {'dhp_001'});
  });

  test('exportAllDataToJson exports structured user records without blobs',
      () async {
    await db.upsertDiaryAndCollectScripture(
      entryDate: '2026-12-13',
      content: '백업 테스트 일기',
      moodTags: ['감사'],
      scriptureId: 'snp_008',
      aiReflection: '고마운 하루입니다.',
      isLlmGenerated: true,
    );

    final rawJson = await db.exportAllDataToJson(
      exportedAt: DateTime.utc(2026, 12, 13, 12, 0),
    );
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    expect(decoded['app'], contains('OMSEO'));
    final diaries = decoded['diary_entries'] as List<dynamic>;
    expect(diaries.length, 1);
    expect((decoded['collected_scriptures'] as List).length, 1);
    expect(decoded.containsKey('scriptures'), isFalse);
    expect((diaries.first as Map<String, dynamic>).containsKey('embedding'), isFalse);
  });
}
