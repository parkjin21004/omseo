import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/providers/app_providers.dart';
import '../diary/mood_tags.dart';
import '../diary/scripture_response_card.dart';

enum _ArchiveViewMode { calendar, timeline }

/// Past diary archive supporting both Monthly Calendar and Timeline views with
/// edit and delete capabilities.
class ArchiveScreen extends ConsumerStatefulWidget {
  const ArchiveScreen({super.key});

  @override
  ConsumerState<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends ConsumerState<ArchiveScreen> {
  _ArchiveViewMode _viewMode = _ArchiveViewMode.calendar;
  late DateTime _focusedMonth;
  late String _selectedDateKey;

  @override
  void initState() {
    super.initState();
    final initialKey = ref.read(todayDateKeyProvider);
    final parsed = DateTime.tryParse(initialKey) ?? DateTime.now();
    _selectedDateKey = initialKey;
    _focusedMonth = DateTime(parsed.year, parsed.month);
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(allDiariesProvider);
    final collected =
        ref.watch(collectedScripturesMapProvider).asData?.value ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('기록 보관함'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_ArchiveViewMode>(
                segments: const [
                  ButtonSegment(
                    value: _ArchiveViewMode.calendar,
                    icon: Icon(Icons.calendar_month_outlined, size: 17),
                    label: Text('달력'),
                  ),
                  ButtonSegment(
                    value: _ArchiveViewMode.timeline,
                    icon: Icon(Icons.view_agenda_outlined, size: 17),
                    label: Text('흐름'),
                  ),
                ],
                selected: {_viewMode},
                onSelectionChanged: (selection) {
                  setState(() => _viewMode = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('보관함을 불러오지 못했습니다: $e')),
              data: (entries) {
                if (_viewMode == _ArchiveViewMode.timeline) {
                  return _buildTimeline(context, entries, collected);
                }
                return _buildCalendar(context, entries, collected);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(
    BuildContext context,
    List<DiaryEntryWithScripture> entries,
    Map<String, CollectedScripture> collected,
  ) {
    final palette = context.omseoColors;
    final byDate = {for (final item in entries) item.entry.entryDate: item};
    final selectedItem = byDate[_selectedDateKey];

    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    // Sunday-first offset (DateTime.sunday == 7 -> 0)
    final leadingBlanks = firstDay.weekday % 7;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _focusedMonth = DateTime(
                            _focusedMonth.year,
                            _focusedMonth.month - 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      '${_focusedMonth.year}년 ${_focusedMonth.month}월',
                      style: OmseoTypography.scriptureSource(context)
                          .copyWith(fontSize: 16, color: palette.textPrimary),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _focusedMonth = DateTime(
                            _focusedMonth.year,
                            _focusedMonth.month + 1,
                          );
                        });
                      },
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final day in ['일', '월', '화', '수', '목', '금', '토'])
                      Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 4,
                  ),
                  itemCount: leadingBlanks + daysInMonth,
                  itemBuilder: (context, index) {
                    if (index < leadingBlanks) {
                      return const SizedBox.shrink();
                    }
                    final dayNum = index - leadingBlanks + 1;
                    final dateKey = AppDatabase.formatDateKey(
                      DateTime(_focusedMonth.year, _focusedMonth.month, dayNum),
                    );
                    final hasEntry = byDate.containsKey(dateKey);
                    final isSelected = _selectedDateKey == dateKey;

                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _selectedDateKey = dateKey),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isSelected
                              ? palette.accentSoft
                              : Colors.transparent,
                          border: isSelected
                              ? Border.all(color: palette.accent, width: 1.2)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: hasEntry
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? palette.accent
                                    : palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: hasEntry
                                    ? palette.accent
                                    : Colors.transparent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (selectedItem == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Text(
                '$_selectedDateKey 에는 남겨진 기록이 없습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.textSecondary),
              ),
            ),
          )
        else ...[
          _buildEntryPreviewTile(context, selectedItem),
          const SizedBox(height: 12),
          ScriptureResponseCard(
            scripture: selectedItem.scripture,
            reflection: selectedItem.entry.aiReflection,
            isLlmGenerated: selectedItem.entry.isLlmGenerated,
            isBookmarked:
                collected[selectedItem.scripture.id]?.isBookmarked ?? false,
            onToggleBookmark: () => unawaited(
              ref
                  .read(appDatabaseProvider)
                  .toggleBookmark(selectedItem.scripture.id),
            ),
          ),
        ],
        ],
      ),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    List<DiaryEntryWithScripture> entries,
    Map<String, CollectedScripture> collected,
  ) {
    final palette = context.omseoColors;
    if (entries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            '아직 쌓인 기록이 없습니다.\n오늘의 첫 번째 마음을 적어 보세요.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.7,
              color: palette.textSecondary,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = entries[index];
        return _buildEntryPreviewTile(context, item);
      },
    );
  }

  Widget _buildEntryPreviewTile(
    BuildContext context,
    DiaryEntryWithScripture item,
  ) {
    final palette = context.omseoColors;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openEntrySheet(context, item),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.entry.entryDate,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.accent,
                    ),
                  ),
                  Text(
                    item.scripture.formattedCitation,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
              if (item.entry.moodTags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final tag in item.entry.moodTags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                item.entry.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: OmseoTypography.diaryBody(context, fontSize: 14.5),
              ),
              const SizedBox(height: 10),
              Text(
                '“${item.scripture.textKo}”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OmseoTypography.scriptureVerse(context, fontSize: 13.5)
                    .copyWith(color: palette.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openEntrySheet(
    BuildContext context,
    DiaryEntryWithScripture item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) {
        return Consumer(
          builder: (context, ref, _) {
            final collected =
                ref.watch(collectedScripturesMapProvider).asData?.value ??
                    const {};
            final isBookmarked =
                collected[item.scripture.id]?.isBookmarked ?? false;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.82,
              maxChildSize: 0.95,
              minChildSize: 0.5,
              builder: (_, controller) {
                return ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.entry.entryDate,
                            style: OmseoTypography.scriptureSource(context)
                                .copyWith(fontSize: 16),
                          ),
                        ),
                        IconButton(
                          tooltip: '일기 수정',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            unawaited(_openEditDialog(context, item));
                          },
                        ),
                        IconButton(
                          tooltip: '기록 삭제',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            unawaited(_confirmDelete(context, item));
                          },
                        ),
                      ],
                    ),
                    if (item.entry.moodTags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final tag in item.entry.moodTags)
                            Chip(label: Text(tag)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      item.entry.content,
                      style: OmseoTypography.diaryBody(context),
                    ),
                    const SizedBox(height: 18),
                    ScriptureResponseCard(
                      scripture: item.scripture,
                      reflection: item.entry.aiReflection,
                      isLlmGenerated: item.entry.isLlmGenerated,
                      isBookmarked: isBookmarked,
                      onToggleBookmark: () => unawaited(
                        ref
                            .read(appDatabaseProvider)
                            .toggleBookmark(item.scripture.id),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _openEditDialog(
    BuildContext context,
    DiaryEntryWithScripture item,
  ) async {
    final editController = TextEditingController(text: item.entry.content);
    final moods = List<String>.from(item.entry.moodTags);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('${item.entry.entryDate} 기록 수정'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in kOmseoMoodTags)
                          FilterChip(
                            label: Text(tag),
                            selected: moods.contains(tag),
                            showCheckmark: false,
                            onSelected: (_) {
                              setDialogState(() {
                                if (moods.contains(tag)) {
                                  moods.remove(tag);
                                } else {
                                  moods.add(tag);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: editController,
                      maxLines: 6,
                      minLines: 4,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(false),
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(true),
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && editController.text.trim().isNotEmpty) {
      await ref.read(appDatabaseProvider).updateDiaryContentOnly(
            id: item.entry.id,
            content: editController.text.trim(),
            moodTags: moods,
          );
    }
    editController.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DiaryEntryWithScripture item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('기록을 삭제할까요?'),
        content: Text('${item.entry.entryDate}의 일기 내용이 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appDatabaseProvider).deleteDiaryEntry(item.entry.id);
    }
  }
}
