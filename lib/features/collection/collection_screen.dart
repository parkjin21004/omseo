import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/providers/app_providers.dart';
import 'mala_beads_widget.dart';

enum _CollectionFilter {
  all('전체'),
  bookmarked('간직한 구절'),
  dhp('법구경'),
  snp('숫타니파타'),
  zen('금강경·반야·선어록');

  const _CollectionFilter(this.label);
  final String label;
}

/// Scripture Compendium (`경전 서고`) showing discovered vs veiled verses,
/// bookmarks, and the 108 Mala progress loop.
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  _CollectionFilter _filter = _CollectionFilter.all;

  bool _matchesFilter(
    Scripture s,
    CollectedScripture? collected,
  ) {
    switch (_filter) {
      case _CollectionFilter.all:
        return true;
      case _CollectionFilter.bookmarked:
        return collected?.isBookmarked ?? false;
      case _CollectionFilter.dhp:
        return s.source == '법구경';
      case _CollectionFilter.snp:
        return s.source == '숫타니파타';
      case _CollectionFilter.zen:
        return s.source != '법구경' && s.source != '숫타니파타';
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final scripturesAsync = ref.watch(allScripturesProvider);
    final collectedAsync = ref.watch(collectedScripturesMapProvider);
    final totalCount =
        ref.watch(totalReflectionsCountProvider).asData?.value ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('경전 서고'),
        actions: [
          IconButton(
            key: const Key('collection_settings_button'),
            tooltip: '설정',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: scripturesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('서고를 불러오지 못했습니다: $e')),
        data: (scriptures) {
          final collectedMap = collectedAsync.asData?.value ?? const {};
          final unlockedCount = collectedMap.length;
          final filtered = scriptures
              .where((s) => _matchesFilter(s, collectedMap[s.id]))
              .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              MalaBeadsWidget(totalEntries: totalCount),
              const SizedBox(height: 14),
              Card(
                color: palette.surface,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '만난 경전 도감',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        '$unlockedCount / ${scriptures.length} 구절',
                        key: const Key('compendium_progress_label'),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final f in _CollectionFilter.values) ...[
                      ChoiceChip(
                        label: Text(f.label),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Text(
                    _filter == _CollectionFilter.bookmarked
                        ? '아직 간직한 구절이 없습니다.\n마음에 남은 경전에 책갈피를 꽂아 보세요.'
                        : '해당 조건에 맞는 구절이 없습니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      height: 1.65,
                      color: palette.textSecondary,
                    ),
                  ),
                )
              else
                for (final scripture in filtered) ...[
                  _ScriptureCompendiumCard(
                    scripture: scripture,
                    collected: collectedMap[scripture.id],
                    onToggleBookmark: () => unawaited(
                      ref
                          .read(appDatabaseProvider)
                          .toggleBookmark(scripture.id),
                    ),
                    onTapUnlocked: () => _showDetailSheet(
                      context,
                      scripture,
                      collectedMap[scripture.id],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _showDetailSheet(
    BuildContext context,
    Scripture scripture,
    CollectedScripture? collected,
  ) async {
    final palette = context.omseoColors;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final map =
                ref.watch(collectedScripturesMapProvider).asData?.value ??
                    const {};
            final current = map[scripture.id] ?? collected;
            final isBookmarked = current?.isBookmarked ?? false;

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            scripture.formattedCitation,
                            style: OmseoTypography.scriptureSource(context),
                          ),
                        ),
                        IconButton(
                          tooltip: isBookmarked ? '책갈피 해제' : '간직하기',
                          onPressed: () => unawaited(
                            ref
                                .read(appDatabaseProvider)
                                .toggleBookmark(scripture.id),
                          ),
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: isBookmarked
                                ? palette.accent
                                : palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      scripture.textKo,
                      style: OmseoTypography.scriptureVerse(context, fontSize: 18),
                    ),
                    if (scripture.textOriginal != null &&
                        scripture.textOriginal!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          scripture.textOriginal!,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13,
                            height: 1.6,
                            fontStyle: FontStyle.italic,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    Text(
                      scripture.staticCommentary,
                      style: OmseoTypography.reflectionBody(context),
                    ),
                    const SizedBox(height: 12),
                    if (current != null)
                      Text(
                        '이 구절과 만난 인연 ${current.metCount}회',
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ScriptureCompendiumCard extends StatelessWidget {
  const _ScriptureCompendiumCard({
    required this.scripture,
    required this.collected,
    required this.onToggleBookmark,
    required this.onTapUnlocked,
  });

  final Scripture scripture;
  final CollectedScripture? collected;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTapUnlocked;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final unlocked = collected != null;

    if (!unlocked) {
      return Card(
        color: palette.surface.withValues(alpha: 0.72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: palette.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scripture.formattedCitation,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '아직 하루의 기록과 인연이 닿지 않은 구절입니다.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.textSecondary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTapUnlocked,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      scripture.formattedCitation,
                      style: OmseoTypography.scriptureSource(context),
                    ),
                  ),
                  Text(
                    '인연 ${collected!.metCount}회',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleBookmark,
                    icon: Icon(
                      collected!.isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      size: 20,
                      color: collected!.isBookmarked
                          ? palette.accent
                          : palette.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                scripture.textKo,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: OmseoTypography.scriptureVerse(context, fontSize: 15.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
