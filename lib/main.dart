import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/database/seed_loader.dart';
import 'core/utils/ko_hash_embedder.dart';
import 'features/ai_engine/providers/app_providers.dart';
import 'features/ai_engine/providers/app_settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase();
  await SeedLoader.syncFromAsset(db);
  final seedModelId =
      await db.getSeedEmbeddingModelId() ?? KoHashEmbedder.modelId;

  final supportDir = await getApplicationSupportDirectory();
  final modelsDir = Directory(p.join(supportDir.path, 'models'));
  if (!await modelsDir.exists()) {
    await modelsDir.create(recursive: true);
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        modelsBaseDirProvider.overrideWithValue(modelsDir.path),
        seedEmbeddingModelIdProvider.overrideWithValue(seedModelId),
      ],
      child: const OmseoApp(),
    ),
  );
}
