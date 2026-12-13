import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/ai_mode.dart';
import '../model_manager/model_catalog.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

@immutable
class AppSettingsState {
  const AppSettingsState({
    this.hasCompletedOnboarding = false,
    this.executionMode = AiExecutionMode.lightweight,
    this.themeMode = ThemeMode.light,
    this.selectedLlmId = ModelCatalog.defaultLlmId,
    this.customLlmPath,
    this.customEmbeddingPath,
    this.customTokenizerPath,
    this.hfToken,
    this.preferredBackendName = 'gpu',
    this.draftDate,
    this.draftText = '',
    this.draftMoods = const [],
  });

  final bool hasCompletedOnboarding;
  final AiExecutionMode executionMode;
  final ThemeMode themeMode;
  final String selectedLlmId;
  final String? customLlmPath;
  final String? customEmbeddingPath;
  final String? customTokenizerPath;
  final String? hfToken;
  final String preferredBackendName;
  final String? draftDate;
  final String draftText;
  final List<String> draftMoods;

  AppSettingsState copyWith({
    bool? hasCompletedOnboarding,
    AiExecutionMode? executionMode,
    ThemeMode? themeMode,
    String? selectedLlmId,
    String? Function()? customLlmPath,
    String? Function()? customEmbeddingPath,
    String? Function()? customTokenizerPath,
    String? Function()? hfToken,
    String? preferredBackendName,
    String? Function()? draftDate,
    String? draftText,
    List<String>? draftMoods,
  }) {
    return AppSettingsState(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      executionMode: executionMode ?? this.executionMode,
      themeMode: themeMode ?? this.themeMode,
      selectedLlmId: selectedLlmId ?? this.selectedLlmId,
      customLlmPath:
          customLlmPath != null ? customLlmPath() : this.customLlmPath,
      customEmbeddingPath: customEmbeddingPath != null
          ? customEmbeddingPath()
          : this.customEmbeddingPath,
      customTokenizerPath: customTokenizerPath != null
          ? customTokenizerPath()
          : this.customTokenizerPath,
      hfToken: hfToken != null ? hfToken() : this.hfToken,
      preferredBackendName: preferredBackendName ?? this.preferredBackendName,
      draftDate: draftDate != null ? draftDate() : this.draftDate,
      draftText: draftText ?? this.draftText,
      draftMoods: draftMoods ?? this.draftMoods,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettingsState> {
  static const _kOnboardingDone = 'omseo_onboarding_done';
  static const _kExecutionMode = 'omseo_execution_mode';
  static const _kThemeMode = 'omseo_theme_mode';
  static const _kSelectedLlmId = 'omseo_selected_llm_id';
  static const _kCustomLlmPath = 'omseo_custom_llm_path';
  static const _kCustomEmbPath = 'omseo_custom_emb_path';
  static const _kCustomTokPath = 'omseo_custom_tok_path';
  static const _kHfToken = 'omseo_hf_token';
  static const _kPreferredBackend = 'omseo_preferred_backend';
  static const _kDraftDate = 'omseo_draft_date';
  static const _kDraftText = 'omseo_draft_text';
  static const _kDraftMoods = 'omseo_draft_moods';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final modeName = prefs.getString(_kExecutionMode);
    final mode = modeName == AiExecutionMode.full.name
        ? AiExecutionMode.full
        : AiExecutionMode.lightweight;

    final themeName = prefs.getString(_kThemeMode);
    final theme = switch (themeName) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };

    var moods = const <String>[];
    final rawMoods = prefs.getString(_kDraftMoods);
    if (rawMoods != null && rawMoods.isNotEmpty) {
      final decoded = jsonDecode(rawMoods);
      if (decoded is List) {
        moods = decoded.map((e) => e.toString()).toList(growable: false);
      }
    }

    return AppSettingsState(
      hasCompletedOnboarding: prefs.getBool(_kOnboardingDone) ?? false,
      executionMode: mode,
      themeMode: theme,
      selectedLlmId: prefs.getString(_kSelectedLlmId) ?? ModelCatalog.defaultLlmId,
      customLlmPath: _nonEmpty(prefs.getString(_kCustomLlmPath)),
      customEmbeddingPath: _nonEmpty(prefs.getString(_kCustomEmbPath)),
      customTokenizerPath: _nonEmpty(prefs.getString(_kCustomTokPath)),
      hfToken: _nonEmpty(prefs.getString(_kHfToken)),
      preferredBackendName: prefs.getString(_kPreferredBackend) ?? 'gpu',
      draftDate: _nonEmpty(prefs.getString(_kDraftDate)),
      draftText: prefs.getString(_kDraftText) ?? '',
      draftMoods: moods,
    );
  }

  String? _nonEmpty(String? v) =>
      (v == null || v.trim().isEmpty) ? null : v.trim();

  Future<void> completeOnboarding({required AiExecutionMode mode}) async {
    await _prefs.setBool(_kOnboardingDone, true);
    await _prefs.setString(_kExecutionMode, mode.name);
    state = state.copyWith(
      hasCompletedOnboarding: true,
      executionMode: mode,
    );
  }

  Future<void> setExecutionMode(AiExecutionMode mode) async {
    await _prefs.setString(_kExecutionMode, mode.name);
    state = state.copyWith(executionMode: mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_kThemeMode, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setSelectedLlmId(String modelId) async {
    await _prefs.setString(_kSelectedLlmId, modelId);
    state = state.copyWith(selectedLlmId: modelId);
  }

  Future<void> setCustomModelPaths({
    String? llmPath,
    String? embeddingPath,
    String? tokenizerPath,
  }) async {
    final cleanLlm = _nonEmpty(llmPath);
    final cleanEmb = _nonEmpty(embeddingPath);
    final cleanTok = _nonEmpty(tokenizerPath);

    await _setOrRemove(_kCustomLlmPath, cleanLlm);
    await _setOrRemove(_kCustomEmbPath, cleanEmb);
    await _setOrRemove(_kCustomTokPath, cleanTok);

    state = state.copyWith(
      customLlmPath: () => cleanLlm,
      customEmbeddingPath: () => cleanEmb,
      customTokenizerPath: () => cleanTok,
    );
  }

  Future<void> setHfToken(String? token) async {
    final clean = _nonEmpty(token);
    await _setOrRemove(_kHfToken, clean);
    state = state.copyWith(hfToken: () => clean);
  }

  Future<void> setPreferredBackend(String backendName) async {
    await _prefs.setString(_kPreferredBackend, backendName);
    state = state.copyWith(preferredBackendName: backendName);
  }

  Future<void> saveDraft({
    required String dateKey,
    required String text,
    required List<String> moods,
  }) async {
    await _prefs.setString(_kDraftDate, dateKey);
    await _prefs.setString(_kDraftText, text);
    await _prefs.setString(_kDraftMoods, jsonEncode(moods));
    state = state.copyWith(
      draftDate: () => dateKey,
      draftText: text,
      draftMoods: List<String>.unmodifiable(moods),
    );
  }

  Future<void> clearDraft() async {
    await _prefs.remove(_kDraftDate);
    await _prefs.remove(_kDraftText);
    await _prefs.remove(_kDraftMoods);
    state = state.copyWith(
      draftDate: () => null,
      draftText: '',
      draftMoods: const [],
    );
  }

  Future<void> _setOrRemove(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettingsState>(
  AppSettingsNotifier.new,
);
