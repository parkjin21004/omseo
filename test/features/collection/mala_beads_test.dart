import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omseo/core/database/app_database.dart';
import 'package:omseo/core/database/seed_loader.dart';
import 'package:omseo/core/theme/omseo_theme.dart';
import 'package:omseo/features/ai_engine/providers/app_providers.dart';
import 'package:omseo/features/ai_engine/providers/app_settings_provider.dart';
import 'package:omseo/features/collection/collection_screen.dart';
import 'package:omseo/features/collection/mala_beads_widget.dart';
import 'package:omseo/features/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('MalaBeadProgress.fromCount handles 108-bead cycles accurately', () {
    expect(MalaBeadProgress.fromCount(0).filledBeads, 0);
    expect(MalaBeadProgress.fromCount(0).completedRounds, 0);

    expect(MalaBeadProgress.fromCount(1).filledBeads, 1);
    expect(MalaBeadProgress.fromCount(1).completedRounds, 0);

    expect(MalaBeadProgress.fromCount(107).filledBeads, 107);
    expect(MalaBeadProgress.fromCount(107).completedRounds, 0);

    expect(MalaBeadProgress.fromCount(108).filledBeads, 108);
    expect(MalaBeadProgress.fromCount(108).completedRounds, 1);

    expect(MalaBeadProgress.fromCount(109).filledBeads, 1);
    expect(MalaBeadProgress.fromCount(109).completedRounds, 1);

    expect(MalaBeadProgress.fromCount(216).filledBeads, 108);
    expect(MalaBeadProgress.fromCount(216).completedRounds, 2);
  });

  testWidgets(
      'CollectionScreen renders lantern grid tiles and unlocked-only list without locked card bloat',
      (tester) async {
    SharedPreferences.setMockInitialValues({'omseo_onboarding_done': true});
    final prefs = await SharedPreferences.getInstance();
    late AppDatabase db;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await SeedLoader.syncFromFile(db, File('assets/db/scriptures_seed.db'));
      await db.upsertDiaryAndCollectScripture(
        entryDate: '2026-12-13',
        content: '첫 번째 서고 해금 테스트',
        moodTags: const ['평온'],
        scriptureId: 'dhp_001',
        aiReflection: '오늘의 고요한 회답입니다.',
        isLlmGenerated: false,
      );
      await db.toggleBookmark('dhp_001');
    });

    addTearDown(() async {
      await tester.runAsync(() => db.close());
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: OmseoTheme.light,
          home: const CollectionScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mala_bead_count_label')), findsOneWidget);
    expect(find.text('1 / 108'), findsOneWidget);

    // All 60 lantern grass tiles fit compactly without full-card scroll bloat.
    expect(find.byKey(const Key('lantern_tile_dhp_001')), findsOneWidget);
    expect(find.byKey(const Key('lantern_tile_dhp_002')), findsOneWidget);
    expect(find.byKey(const Key('lantern_tile_snp_001')), findsOneWidget);
    expect(find.byKey(const Key('lantern_tile_zen_009')), findsOneWidget);

    // Unlocked verse appears directly in the list without massive scrolling.
    expect(find.text('1 / 60'), findsOneWidget);
    expect(find.textContaining('모든 일은 마음이 앞장서고'), findsOneWidget);

    // Tapping an unlit tile shows only a quiet 1-line citation hint.
    await tester.tap(find.byKey(const Key('lantern_tile_dhp_002')));
    await tester.pumpAndSettle();
    expect(find.textContaining('아직 만나지 않은 구절'), findsOneWidget);

    // Tapping a lit tile opens the scripture detail sheet.
    await tester.tap(find.byKey(const Key('lantern_tile_dhp_001')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Manopubbaṅgamā'), findsOneWidget);
    Navigator.of(tester.element(find.textContaining('Manopubbaṅgamā'))).pop();
    await tester.pumpAndSettle();

    // Bookmark filter keeps bookmarked dhp_001 visible.
    await tester.tap(find.text('간직함'));
    await tester.pumpAndSettle();
    expect(find.textContaining('모든 일은 마음이 앞장서고'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
  });

  testWidgets('SettingsScreen hides raw model choices and provides simple AI toggle',
      (tester) async {
    SharedPreferences.setMockInitialValues({'omseo_onboarding_done': true});
    final prefs = await SharedPreferences.getInstance();
    late AppDatabase db;
    final tempModelsDir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('omseo_settings_test_'),
    );

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await SeedLoader.syncFromFile(db, File('assets/db/scriptures_seed.db'));
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          modelsBaseDirProvider.overrideWithValue(tempModelsDir!.path),
        ],
        child: MaterialApp(
          theme: OmseoTheme.light,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // User does not have to choose between technical model names.
    expect(find.text('Qwen 3 0.6B'), findsNothing);
    expect(find.text('Gemma 4 E2B Instruct'), findsNothing);
    expect(find.byKey(const Key('ai_reflection_switch')), findsOneWidget);
    expect(find.text('한지'), findsOneWidget);
    expect(find.text('밤'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('export_json_tile')));
    expect(find.byKey(const Key('export_json_tile')), findsOneWidget);
    expect(find.byKey(const Key('version_footer_tap')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.runAsync(() async {
      await db.close();
      if (await tempModelsDir.exists()) {
        await tempModelsDir.delete(recursive: true);
      }
    });
  });
}
