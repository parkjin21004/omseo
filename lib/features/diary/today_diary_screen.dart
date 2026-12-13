import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/providers/app_providers.dart';
import '../ai_engine/providers/app_settings_provider.dart';
import 'meditation_loading_view.dart';
import 'mood_tags.dart';
import 'scripture_response_card.dart';

/// Austere Hanji-page diary composer and reflection reader.
class TodayDiaryScreen extends ConsumerStatefulWidget {
  const TodayDiaryScreen({super.key});

  @override
  ConsumerState<TodayDiaryScreen> createState() => _TodayDiaryScreenState();
}

class _TodayDiaryScreenState extends ConsumerState<TodayDiaryScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _selectedMoods = [];
  Timer? _draftDebounce;

  bool _draftLoaded = false;
  bool _isEditingExisting = false;
  bool _isGenerating = false;
  ReflectionStage _stage = ReflectionStage.idle;
  Scripture? _streamingScripture;
  String _streamingReflection = '';

  @override
  void dispose() {
    _draftDebounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _ensureDraftHydrated(String todayKey) {
    if (_draftLoaded) return;
    _draftLoaded = true;
    final settings = ref.read(appSettingsProvider);
    if (settings.draftDate == todayKey) {
      _controller.text = settings.draftText;
      _selectedMoods
        ..clear()
        ..addAll(settings.draftMoods);
    }
  }

  void _scheduleDraftSave(String todayKey) {
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      unawaited(
        ref.read(appSettingsProvider.notifier).saveDraft(
              dateKey: todayKey,
              text: _controller.text,
              moods: List<String>.from(_selectedMoods),
            ),
      );
    });
  }

  void _toggleMood(String tag, String todayKey) {
    setState(() {
      if (_selectedMoods.contains(tag)) {
        _selectedMoods.remove(tag);
      } else {
        _selectedMoods.add(tag);
      }
    });
    _scheduleDraftSave(todayKey);
  }

  Future<void> _submitDiary(String todayKey) async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('오늘의 마음을 적어 주세요.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    _draftDebounce?.cancel();

    setState(() {
      _isGenerating = true;
      _stage = ReflectionStage.searchingScripture;
      _streamingScripture = null;
      _streamingReflection = '';
    });

    final settings = ref.read(appSettingsProvider);
    final orchestrator = ref.read(aiOrchestratorProvider);

    try {
      await for (final event in orchestrator.recommendAndReflect(
        entryDate: todayKey,
        diaryText: text,
        moodTags: List<String>.from(_selectedMoods),
        mode: settings.executionMode,
      )) {
        if (!mounted) return;
        setState(() {
          _stage = event.stage;
          if (event.selectedScripture != null) {
            _streamingScripture = event.selectedScripture;
          }
          if (event.partialReflection.isNotEmpty) {
            _streamingReflection = event.partialReflection;
          }
        });
      }

      await ref.read(appSettingsProvider.notifier).clearDraft();
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _isEditingExisting = false;
        _stage = ReflectionStage.idle;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _stage = ReflectionStage.idle;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('오류가 발생했습니다: $e')),
      );
    }
  }

  String _formatDateTitle(String dateKey) {
    final date = DateTime.tryParse(dateKey) ?? DateTime.now();
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 ${weekdays[date.weekday - 1]}요일';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final todayKey = ref.watch(todayDateKeyProvider);
    final todayDiaryAsync = ref.watch(todayDiaryProvider);
    final collectedAsync = ref.watch(collectedScripturesMapProvider);

    _ensureDraftHydrated(todayKey);

    final existingEntry = todayDiaryAsync.asData?.value;
    final showingCompleted =
        !_isGenerating && existingEntry != null && !_isEditingExisting;

    return Scaffold(
      appBar: AppBar(
        title: Text(_formatDateTitle(todayKey)),
        actions: [
          if (showingCompleted)
            TextButton(
              onPressed: () {
                setState(() {
                  _controller.text = existingEntry.entry.content;
                  _selectedMoods
                    ..clear()
                    ..addAll(existingEntry.entry.moodTags);
                  _isEditingExisting = true;
                });
              },
              child: Text(
                '수정',
                style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isGenerating
            ? MeditationLoadingView(
                stage: _stage,
                selectedScripture: _streamingScripture,
                streamingReflection: _streamingReflection,
              )
            : todayDiaryAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (e, _) => Center(child: Text('$e')),
                data: (todayEntry) {
                  if (todayEntry != null && !_isEditingExisting) {
                    final collected = collectedAsync.asData?.value ?? const {};
                    final isBookmarked =
                        collected[todayEntry.scripture.id]?.isBookmarked ??
                            false;
                    return _buildCompletedView(
                      context,
                      todayEntry: todayEntry,
                      isBookmarked: isBookmarked,
                    );
                  }
                  return _buildComposerView(context, todayKey: todayKey);
                },
              ),
      ),
    );
  }

  Widget _buildComposerView(BuildContext context, {required String todayKey}) {
    final palette = context.omseoColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in kOmseoMoodTags)
                _MinimalMoodPill(
                  label: tag,
                  selected: _selectedMoods.contains(tag),
                  onTap: () => _toggleMood(tag, todayKey),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            key: const Key('diary_content_field'),
            controller: _controller,
            maxLines: 13,
            minLines: 9,
            onChanged: (_) => _scheduleDraftSave(todayKey),
            style: OmseoTypography.diaryBody(context, fontSize: 16),
            decoration: InputDecoration(
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              hintText: '오늘을 적으세요',
              hintStyle: TextStyle(
                color: palette.textSecondary.withValues(alpha: 0.5),
                fontSize: 16,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (_isEditingExisting) ...[
                TextButton(
                  onPressed: () => setState(() => _isEditingExisting = false),
                  child: Text(
                    '취소',
                    style: TextStyle(color: palette.textSecondary),
                  ),
                ),
                const Spacer(),
              ] else
                const Spacer(),
              FilledButton(
                key: const Key('request_reflection_button'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  minimumSize: const Size(0, 44),
                ),
                onPressed: () => _submitDiary(todayKey),
                child: const Text('남기기'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedView(
    BuildContext context, {
    required DiaryEntryWithScripture todayEntry,
    required bool isBookmarked,
  }) {
    final palette = context.omseoColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScriptureResponseCard(
            scripture: todayEntry.scripture,
            reflection: todayEntry.entry.aiReflection,
            isLlmGenerated: todayEntry.entry.isLlmGenerated,
            isBookmarked: isBookmarked,
            onToggleBookmark: () {
              unawaited(
                ref
                    .read(appDatabaseProvider)
                    .toggleBookmark(todayEntry.scripture.id),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(),
          ),
          if (todayEntry.entry.moodTags.isNotEmpty) ...[
            Text(
              todayEntry.entry.moodTags.join('  ·  '),
              style: TextStyle(
                fontSize: 12.5,
                color: palette.textSecondary,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            todayEntry.entry.content,
            style: OmseoTypography.diaryBody(context, fontSize: 15)
                .copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MinimalMoodPill extends StatelessWidget {
  const _MinimalMoodPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.accent : palette.divider,
            width: 0.9,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? palette.accent : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
