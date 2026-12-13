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

/// Minimalist archive with compact month calendar and clean timeline list.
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
    final palette = context.omseoColors;
    final entriesAsync = ref.watch(allDiariesProvider);
    final collected =
        ref.watch(collectedScripturesMapProvider).asData?.value ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('보관함'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ViewTabButton(
                  label: '달력',
                  selected: _viewMode == _ArchiveViewMode.calendar,
                  onTap: () =>
                      setState(() => _viewMode = _ArchiveViewMode.calendar),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '·',
                    style: TextStyle(color: palette.divider),
                  ),
                ),
                _ViewTabButton(
                  label: '목록',
                  selected: _viewMode == _ArchiveViewMode.timeline,
                  onTap: () =>
                      setState(() => _viewMode = _ArchiveViewMode.timeline),
                ),
              ],
            ),
          ),
        ],
      ),
      body: entriesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(child: Text('$e')),
        data: (entries) {
          if (_viewMode == _ArchiveViewMode.timeline) {
            return _buildTimeline(context, entries);
          }
          return _buildCalendar(context, entries, collected);
        },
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
    final leadingBlanks = firstDay.weekday % 7;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_left_rounded, size: 20),
              ),
              Text(
                '${_focusedMonth.year}. ${_focusedMonth.month.toString().padLeft(2, '0')}',
                style: OmseoTypography.scriptureSource(context).copyWith(
                  fontSize: 15,
                  color: palette.textPrimary,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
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
                        fontSize: 11.5,
                        color: palette.textSecondary.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.2,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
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
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _selectedDateKey = dateKey),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: isSelected ? palette.accentSoft : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNum',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              hasEntry ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? palette.accent
                              : (hasEntry
                                  ? palette.textPrimary
                                  : palette.textSecondary),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasEntry ? palette.accent : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(),
          ),
          if (selectedItem == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                '남겨진 기록이 없습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
              ),
            )
          else ...[
            _buildEntryRow(context, selectedItem),
            const SizedBox(height: 16),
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
  ) {
    final palette = context.omseoColors;
    if (entries.isEmpty) {
      return Center(
        child: Text(
          '남겨진 기록이 없습니다.',
          style: TextStyle(fontSize: 14, color: palette.textSecondary),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 14),
        child: Divider(),
      ),
      itemBuilder: (context, index) => _buildEntryRow(context, entries[index]),
    );
  }

  Widget _buildEntryRow(
    BuildContext context,
    DiaryEntryWithScripture item,
  ) {
    final palette = context.omseoColors;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => _openEntrySheet(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  item.entry.entryDate,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: palette.accent,
                  ),
                ),
                if (item.entry.moodTags.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    item.entry.moodTags.join(' · '),
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  item.scripture.source,
                  style: OmseoTypography.scriptureSource(context)
                      .copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.entry.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OmseoTypography.diaryBody(context, fontSize: 14.5),
            ),
          ],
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
              initialChildSize: 0.78,
              maxChildSize: 0.94,
              minChildSize: 0.45,
              builder: (_, controller) {
                return ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.entry.entryDate,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: context.omseoColors.textSecondary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            unawaited(_openEditDialog(context, item));
                          },
                          child: const Text('수정'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            unawaited(_confirmDelete(context, item));
                          },
                          child: const Text('삭제'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(),
                    ),
                    Text(
                      item.entry.content,
                      style: OmseoTypography.diaryBody(context),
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
              title: Text(item.entry.entryDate),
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
                TextButton(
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
        title: const Text('기록 삭제'),
        content: Text('${item.entry.entryDate} 기록을 지울까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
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

class _ViewTabButton extends StatelessWidget {
  const _ViewTabButton({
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? palette.textPrimary : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
