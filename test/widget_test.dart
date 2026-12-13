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
      'full MVP flow: onboarding -> diary reflection -> archive persistence',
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

    // 1. Onboarding screen is shown initially
    expect(find.text('옴서 (ॐ書)'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_lightweight_card')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('onboarding_start_button')));
    await tester.tap(find.byKey(const Key('onboarding_start_button')));
    await tester.pumpAndSettle();

    // 2. Navigated to Today's Diary screen
    expect(find.text('오늘의 기록'), findsOneWidget);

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

    // Wait for Isolate.run + Drift stream emission
    await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final saved = await db.getDiaryForDate('2026-12-13');
        if (saved != null) break;
      }
    });
    await tester.pumpAndSettle();

    // 3. Scripture Response Card is displayed
    expect(find.byType(ScriptureResponseCard), findsOneWidget);
    expect(find.text('오늘의 경전 해설'), findsOneWidget);

    // 4. Switch to Archive tab and verify entry is saved in both Calendar and Timeline
    await tester.tap(find.text('보관함'));
    await tester.pumpAndSettle();

    expect(find.text('기록 보관함'), findsOneWidget);
    final savedTextFinder = find.textContaining('야근이 이어져 몸도 마음도 방전되었지만');
    await tester.ensureVisible(savedTextFinder);
    expect(savedTextFinder, findsOneWidget);

    await tester.tap(find.text('흐름'));
    await tester.pumpAndSettle();
    expect(find.textContaining('야근이 이어져 몸도 마음도 방전되었지만'), findsOneWidget);

    // Unmount widget tree and flush Drift's StreamQueryStore zero-duration cleanup timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(() => db.close());
  });
}
