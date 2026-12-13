import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/providers/app_providers.dart';
import '../ai_engine/providers/app_settings_provider.dart';
import 'meditation_loading_view.dart';
import 'mood_tags.dart';
import 'scripture_response_card.dart';

/// Home screen (`기록`) for writing today's diary or reading today's scripture
/// reflection card.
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
        const SnackBar(content: Text('오늘의 마음을 한 줄이라도 적어 주세요.')),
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
        SnackBar(content: Text('화답을 준비하는 중 문제가 발생했습니다: $e')),
      );
    }
  }

  String _formatKoreanHeaderDate(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    final weekday = weekdays[date.weekday - 1];
    return '${date.year}년 ${date.month}월 ${date.day}일 ($weekday)';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final todayKey = ref.watch(todayDateKeyProvider);
    final todayDiaryAsync = ref.watch(todayDiaryProvider);
    final collectedAsync = ref.watch(collectedScripturesMapProvider);
    final settings = ref.watch(appSettingsProvider);

    _ensureDraftHydrated(todayKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 기록'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: Icon(
                settings.executionMode == AiExecutionMode.full
                    ? Icons.auto_awesome_outlined
                    : Icons.spa_outlined,
                size: 16,
                color: palette.accent,
              ),
              label: Text(
                settings.executionMode == AiExecutionMode.full
                    ? '완전 모드'
                    : '경량 모드',
                style: TextStyle(fontSize: 12, color: palette.textPrimary),
              ),
              onPressed: () => context.push('/settings'),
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
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('기록을 불러오지 못했습니다: $e')),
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
    final parsedDate = DateTime.tryParse(todayKey) ?? DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Text(
          _formatKoreanHeaderDate(parsedDate),
          style: TextStyle(
            fontSize: 13.5,
            color: palette.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '오늘 마음의 물결은 어떠했나요?',
          style: OmseoTypography.scriptureVerse(context, fontSize: 20),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in kOmseoMoodTags)
              FilterChip(
                label: Text(tag),
                selected: _selectedMoods.contains(tag),
                showCheckmark: false,
                selectedColor: palette.accentSoft,
                side: BorderSide(
                  color: _selectedMoods.contains(tag)
                      ? palette.accent
                      : palette.divider,
                ),
                onSelected: (_) => _toggleMood(tag, todayKey),
              ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          key: const Key('diary_content_field'),
          controller: _controller,
          maxLines: 9,
          minLines: 7,
          onChanged: (_) => _scheduleDraftSave(todayKey),
          style: OmseoTypography.diaryBody(context),
          decoration: const InputDecoration(
            hintText:
                '오늘 하루 스쳐 간 생각과 감정, 혹은 조용히 내려놓고 싶은 이야기를 적어 보세요.\n작성한 기록은 기기 밖으로 전송되지 않습니다.',
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            if (_isEditingExisting) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() => _isEditingExisting = false);
                  },
                  child: const Text('돌아가기'),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                key: const Key('request_reflection_button'),
                onPressed: () => _submitDiary(todayKey),
                icon: const Icon(Icons.water_drop_outlined, size: 18),
                label: const Text('화답 청하기'),
              ),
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
    final parsedDate =
        DateTime.tryParse(todayEntry.entry.entryDate) ?? DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatKoreanHeaderDate(parsedDate),
              style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _controller.text = todayEntry.entry.content;
                  _selectedMoods
                    ..clear()
                    ..addAll(todayEntry.entry.moodTags);
                  _isEditingExisting = true;
                });
              },
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('다시 쓰기'),
            ),
          ],
        ),
        const SizedBox(height: 8),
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
        const SizedBox(height: 16),
        Card(
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            shape: const Border(),
            title: Text(
              '오늘 내가 남긴 기록',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
            subtitle: todayEntry.entry.moodTags.isEmpty
                ? null
                : Text(
                    todayEntry.entry.moodTags.join(' · '),
                    style: TextStyle(fontSize: 12.5, color: palette.accent),
                  ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  todayEntry.entry.content,
                  style: OmseoTypography.diaryBody(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
