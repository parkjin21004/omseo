import 'dart:async';
import 'dart:io';

import 'package:flutter_litert_lm/flutter_litert_lm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/utils/ko_hash_embedder.dart';
import '../data/fallback_embedding_service.dart';
import '../data/litert_embedding_service.dart';
import '../data/litert_llm_service.dart';
import '../domain/embedding_service.dart';
import '../domain/llm_service.dart';
import '../model_manager/model_catalog.dart';
import '../model_manager/model_download_manager.dart';
import '../orchestrator/ai_orchestrator.dart';
import 'app_settings_provider.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden');
});

/// Base directory where downloaded `.litertlm` and `.tflite` files reside.
final modelsBaseDirProvider = Provider<String?>((ref) => null);

/// `embedding_model_id` recorded inside `scriptures_seed.db` metadata.
final seedEmbeddingModelIdProvider =
    Provider<String>((ref) => KoHashEmbedder.modelId);

final modelDownloadManagerProvider = Provider<ModelDownloadManager>((ref) {
  final modelsDir = ref.watch(modelsBaseDirProvider);
  final manager = ModelDownloadManager(
    modelsDirectoryResolver: modelsDir != null
        ? () async {
            final dir = Directory(modelsDir);
            if (!await dir.exists()) {
              await dir.create(recursive: true);
            }
            return dir;
          }
        : null,
  );
  ref.onDispose(manager.dispose);
  return manager;
});

class ModelDownloadController
    extends Notifier<Map<String, ModelDownloadProgress>> {
  final Map<String, StreamSubscription<ModelDownloadProgress>> _subs = {};

  @override
  Map<String, ModelDownloadProgress> build() {
    ref.onDispose(() {
      for (final sub in _subs.values) {
        unawaited(sub.cancel());
      }
      _subs.clear();
    });
    return const {};
  }

  void startDownload(ModelArtifactSpec spec) {
    final existingSub = _subs.remove(spec.id);
    if (existingSub != null) {
      unawaited(existingSub.cancel());
    }

    final manager = ref.read(modelDownloadManagerProvider);
    final token = ref.read(appSettingsProvider).hfToken;

    state = {
      ...state,
      spec.id: ModelDownloadProgress(
        modelId: spec.id,
        status: ModelDownloadStatus.downloading,
        totalBytes: spec.totalDownloadBytes,
      ),
    };

    _subs[spec.id] = manager.downloadModel(spec, bearerToken: token).listen(
      (progress) {
        state = {...state, spec.id: progress};
        if (progress.status == ModelDownloadStatus.completed) {
          ref.invalidate(installedModelsProvider);
        }
      },
      onError: (Object error) {
        state = {
          ...state,
          spec.id: ModelDownloadProgress(
            modelId: spec.id,
            status: ModelDownloadStatus.error,
            errorMessage: error.toString(),
          ),
        };
      },
      onDone: () {
        _subs.remove(spec.id);
      },
    );
  }

  void pauseDownload(String modelId) {
    ref.read(modelDownloadManagerProvider).cancelDownload(modelId);
  }

  Future<void> deleteModel(ModelArtifactSpec spec) async {
    await ref.read(modelDownloadManagerProvider).deleteModel(spec);
    final next = Map<String, ModelDownloadProgress>.from(state);
    next.remove(spec.id);
    state = next;
    ref.invalidate(installedModelsProvider);
  }
}

final modelDownloadControllerProvider = NotifierProvider<
    ModelDownloadController, Map<String, ModelDownloadProgress>>(
  ModelDownloadController.new,
);

/// Map of `modelId -> isInstalled` for all cataloged artifacts.
final installedModelsProvider = FutureProvider<Map<String, bool>>((ref) async {
  final manager = ref.watch(modelDownloadManagerProvider);
  final result = <String, bool>{};
  for (final spec in ModelCatalog.allModels) {
    result[spec.id] = await manager.isModelInstalled(spec);
  }
  return result;
});

/// Resolves the active LLM `.litertlm` file path if one is installed or
/// configured via custom sideload path.
String? resolveActiveLlmPath(
  AppSettingsState settings,
  String? modelsBaseDir,
) {
  final custom = settings.customLlmPath;
  if (custom != null && File(custom).existsSync()) {
    return custom;
  }
  if (modelsBaseDir == null) return null;
  final spec = ModelCatalog.findById(settings.selectedLlmId);
  if (spec == null) return null;
  final file = File(p.join(modelsBaseDir, spec.filename));
  return file.existsSync() ? file.path : null;
}

/// Resolves LiteRT embedding `.tflite` + tokenizer paths ONLY when the seed DB
/// was also built with a matching external embedding model (not `ko-hash`).
({String modelPath, String tokenizerPath, String modelId})?
    resolveActiveLiteRtEmbedding(
  AppSettingsState settings,
  String? modelsBaseDir,
  String seedModelId,
) {
  if (seedModelId == KoHashEmbedder.modelId) {
    return null;
  }
  final customEmb = settings.customEmbeddingPath;
  final customTok = settings.customTokenizerPath;
  if (customEmb != null &&
      customTok != null &&
      File(customEmb).existsSync() &&
      File(customTok).existsSync()) {
    return (
      modelPath: customEmb,
      tokenizerPath: customTok,
      modelId: p.basenameWithoutExtension(customEmb),
    );
  }
  if (modelsBaseDir == null) return null;
  final spec = ModelCatalog.findById(ModelCatalog.defaultEmbeddingId);
  if (spec == null || spec.companionFilename == null) return null;
  final embFile = File(p.join(modelsBaseDir, spec.filename));
  final tokFile = File(p.join(modelsBaseDir, spec.companionFilename!));
  if (embFile.existsSync() && tokFile.existsSync()) {
    return (
      modelPath: embFile.path,
      tokenizerPath: tokFile.path,
      modelId: spec.id,
    );
  }
  return null;
}

LiteLmBackend parseLiteLmBackend(String name) {
  return switch (name) {
    'cpu' => LiteLmBackend.cpu,
    'npu' => LiteLmBackend.npu,
    _ => LiteLmBackend.gpu,
  };
}

final aiOrchestratorProvider = Provider<AiOrchestrator>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final modelsBaseDir = ref.watch(modelsBaseDirProvider);
  final seedModelId = ref.watch(seedEmbeddingModelIdProvider);
  // Watch download status so resolved paths refresh after downloads complete.
  ref.watch(installedModelsProvider);
  final settings = ref.watch(appSettingsProvider);

  EmbeddingService buildEmbedding() {
    final litert = resolveActiveLiteRtEmbedding(
      settings,
      modelsBaseDir,
      seedModelId,
    );
    if (litert != null) {
      return LiteRtEmbeddingService(
        modelPath: litert.modelPath,
        tokenizerPath: litert.tokenizerPath,
        modelId: litert.modelId,
      );
    }
    return KoHashEmbeddingService();
  }

  LlmService? buildLlm() {
    final llmPath = resolveActiveLlmPath(settings, modelsBaseDir);
    if (llmPath == null) return null;
    return LiteRtLlmService(
      modelPath: llmPath,
      modelId: p.basenameWithoutExtension(llmPath),
      preferredBackend: parseLiteLmBackend(settings.preferredBackendName),
      cacheDir: modelsBaseDir,
    );
  }

  final orchestrator = AiOrchestrator(
    database: db,
    embeddingServiceBuilder: buildEmbedding,
    llmServiceBuilder: buildLlm,
  );
  ref.onDispose(() {
    unawaited(orchestrator.unloadAllModels());
  });
  return orchestrator;
});

final todayDateKeyProvider = Provider<String>(
  (ref) => AppDatabase.formatDateKey(DateTime.now()),
);

final todayDiaryProvider = StreamProvider<DiaryEntryWithScripture?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final dateKey = ref.watch(todayDateKeyProvider);
  return db.watchDiaryForDate(dateKey);
});

final allDiariesProvider =
    StreamProvider<List<DiaryEntryWithScripture>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllDiaryEntriesWithScripture();
});

final allScripturesProvider = StreamProvider<List<Scripture>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllScriptures();
});

final collectedScripturesMapProvider =
    StreamProvider<Map<String, CollectedScripture>>((ref) {
  return ref.watch(appDatabaseProvider).watchCollectedScripturesMap();
});

final totalReflectionsCountProvider = StreamProvider<int>((ref) {
  return ref.watch(appDatabaseProvider).watchTotalReflectionCount();
});
