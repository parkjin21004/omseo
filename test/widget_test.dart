import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/app.dart';
import 'package:omseo/core/database/app_database.dart';
import 'package:omseo/core/database/seed_loader.dart';
import 'package:omseo/features/ai_engine/providers/app_providers.dart';
import 'package:omseo/features/ai_engine/providers/app_settings_provider.dart';
import 'package:omseo/features/diary/scripture_response_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'full MVP flow: minimalist onboarding -> diary reflection -> archive',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    late AppDatabase db;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await SeedLoader.syncFromFile(db, File('assets/db/scriptures_seed.db'));
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          todayDateKeyProvider.overrideWithValue('2026-12-13'),
        ],
        child: const OmseoApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Minimalist onboarding screen
    expect(find.text('옴서'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_start_button')));
    await tester.pumpAndSettle();

    // 2. Minimalist Today's Diary screen (date header, no noisy mode chip)
    expect(find.text('12월 13일 일요일'), findsOneWidget);

    await tester.tap(find.text('피로'));
    await tester.tap(find.text('번뇌'));
    await tester.enterText(
      find.byKey(const Key('diary_content_field')),
      '야근이 이어져 몸도 마음도 방전되었지만 잠시 숨을 고른다.',
    );
    await tester.pump();

    await tester.ensureVisible(find.byKey(const Key('request_reflection_button')));
    await tester.tap(find.byKey(const Key('request_reflection_button')));
    await tester.pump();

    await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final saved = await db.getDiaryForDate('2026-12-13');
        if (saved != null) break;
      }
    });
    await tester.pumpAndSettle();

    // 3. Pure ScriptureResponseCard is displayed without badge clutter
    expect(find.byType(ScriptureResponseCard), findsOneWidget);
    expect(find.text('오늘의 경전 해설'), findsNothing);

    // 4. Switch to Archive tab and verify both Calendar and List views
    await tester.tap(find.text('보관함'));
    await tester.pumpAndSettle();

    final savedTextFinder = find.textContaining('야근이 이어져 몸도 마음도 방전되었지만');
    await tester.ensureVisible(savedTextFinder);
    expect(savedTextFinder, findsOneWidget);

    await tester.tap(find.text('목록'));
    await tester.pumpAndSettle();
    expect(find.textContaining('야근이 이어져 몸도 마음도 방전되었지만'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(() => db.close());
  });
}
