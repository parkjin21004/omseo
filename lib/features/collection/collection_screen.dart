import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/providers/app_providers.dart';
import 'mala_beads_widget.dart';

/// Minimalist Scripture Compendium (`서고`):
/// - Compact 108 Mala ring
/// - Contribution-graph-style lantern grid grouped by scripture tradition
/// - Clean hairline list containing ONLY unlocked (or bookmarked) verses
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  bool _onlyBookmarked = false;
  String? _peekedLockedCitation;

  List<(String, List<Scripture>)> _groupByTradition(List<Scripture> all) {
    final dhp = <Scripture>[];
    final snp = <Scripture>[];
    final zen = <Scripture>[];
    for (final s in all) {
      if (s.source == '법구경') {
        dhp.add(s);
      } else if (s.source == '숫타니파타') {
        snp.add(s);
      } else {
        zen.add(s);
      }
    }
    return [
      if (dhp.isNotEmpty) ('법구경', dhp),
      if (snp.isNotEmpty) ('숫타니파타', snp),
      if (zen.isNotEmpty) ('금강경 · 선어록', zen),
    ];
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
        title: const Text('서고'),
        actions: [
          IconButton(
            key: const Key('collection_settings_button'),
            tooltip: '설정',
            icon: const Icon(Icons.tune_rounded, size: 20),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: scripturesAsync.when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Center(child: Text('$e')),
        data: (scriptures) {
          final collectedMap = collectedAsync.asData?.value ?? const {};
          final groups = _groupByTradition(scriptures);

          final unlockedList = scriptures
              .where((s) {
                final c = collectedMap[s.id];
                if (c == null) return false;
                if (_onlyBookmarked && !c.isBookmarked) return false;
                return true;
              })
              .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 36),
            children: [
              MalaBeadsWidget(totalEntries: totalCount),
              const SizedBox(height: 24),
              for (final (groupTitle, items) in groups) ...[
                _LanternTraditionSection(
                  title: groupTitle,
                  scriptures: items,
                  collectedMap: collectedMap,
                  onTapTile: (s, col) {
                    if (col != null) {
                      setState(() => _peekedLockedCitation = null);
                      unawaited(_showDetailSheet(context, s, col));
                    } else {
                      setState(
                        () => _peekedLockedCitation = s.formattedCitation,
                      );
                    }
                  },
                ),
                const SizedBox(height: 18),
              ],
              if (_peekedLockedCitation != null) ...[
                Text(
                  '$_peekedLockedCitation · 아직 만나지 않은 구절',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(),
              ),
              Row(
                children: [
                  Text(
                    '만난 구절',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${collectedMap.length} / ${scriptures.length}',
                    key: const Key('compendium_progress_label'),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _FilterTextToggle(
                    label: '전체',
                    selected: !_onlyBookmarked,
                    onTap: () => setState(() => _onlyBookmarked = false),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text('·', style: TextStyle(color: palette.divider)),
                  ),
                  _FilterTextToggle(
                    label: '간직함',
                    selected: _onlyBookmarked,
                    onTap: () => setState(() => _onlyBookmarked = true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (unlockedList.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    _onlyBookmarked
                        ? '간직한 구절이 없습니다.'
                        : '만난 구절이 이곳에 모입니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: palette.textSecondary,
                    ),
                  ),
                )
              else
                for (var i = 0; i < unlockedList.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                  _UnlockedScriptureRow(
                    scripture: unlockedList[i],
                    collected: collectedMap[unlockedList[i].id]!,
                    onToggleBookmark: () => unawaited(
                      ref
                          .read(appDatabaseProvider)
                          .toggleBookmark(unlockedList[i].id),
                    ),
                    onTap: () => _showDetailSheet(
                      context,
                      unlockedList[i],
                      collectedMap[unlockedList[i].id],
                    ),
                  ),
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
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 36),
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
                          visualDensity: VisualDensity.compact,
                          tooltip: isBookmarked ? '책갈피 해제' : '간직하기',
                          onPressed: () => unawaited(
                            ref
                                .read(appDatabaseProvider)
                                .toggleBookmark(scripture.id),
                          ),
                          icon: Icon(
                            isBookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 20,
                            color: isBookmarked
                                ? palette.accent
                                : palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      scripture.textKo,
                      style:
                          OmseoTypography.scriptureVerse(context, fontSize: 18.5),
                    ),
                    if (scripture.textOriginal != null &&
                        scripture.textOriginal!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        scripture.textOriginal!,
                        style: TextStyle(
                          fontFamily: OmseoTypography.serifFamily,
                          fontFamilyFallback: OmseoTypography.serifFallback,
                          fontSize: 12.5,
                          height: 1.6,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Container(width: 28, height: 1, color: palette.divider),
                    const SizedBox(height: 16),
                    Text(
                      scripture.staticCommentary,
                      style: OmseoTypography.reflectionBody(context),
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

class _LanternTraditionSection extends StatelessWidget {
  const _LanternTraditionSection({
    required this.title,
    required this.scriptures,
    required this.collectedMap,
    required this.onTapTile,
  });

  final String title;
  final List<Scripture> scriptures;
  final Map<String, CollectedScripture> collectedMap;
  final void Function(Scripture scripture, CollectedScripture? collected)
      onTapTile;

  Color _tileColor(OmseoPalette palette, CollectedScripture? collected) {
    if (collected == null) {
      return palette.beadEmpty.withValues(alpha: 0.36);
    }
    if (collected.isBookmarked || collected.metCount >= 3) {
      return palette.accent;
    }
    if (collected.metCount == 2) {
      return palette.accent.withValues(alpha: 0.74);
    }
    return palette.accent.withValues(alpha: 0.48);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final unlockedInGroup =
        scriptures.where((s) => collectedMap.containsKey(s.id)).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$unlockedInGroup/${scriptures.length}',
              style: TextStyle(
                fontSize: 12,
                color: unlockedInGroup > 0
                    ? palette.accent
                    : palette.textSecondary.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            for (final s in scriptures)
              GestureDetector(
                key: Key('lantern_tile_${s.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onTapTile(s, collectedMap[s.id]),
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: _tileColor(palette, collectedMap[s.id]),
                    borderRadius: BorderRadius.circular(4),
                    border: (collectedMap[s.id]?.isBookmarked ?? false)
                        ? Border.all(color: palette.textPrimary, width: 0.9)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _UnlockedScriptureRow extends StatelessWidget {
  const _UnlockedScriptureRow({
    required this.scripture,
    required this.collected,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final Scripture scripture;
  final CollectedScripture collected;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    scripture.formattedCitation,
                    style: OmseoTypography.scriptureSource(context)
                        .copyWith(fontSize: 12.5),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 28, minHeight: 28),
                  onPressed: onToggleBookmark,
                  icon: Icon(
                    collected.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                    color: collected.isBookmarked
                        ? palette.accent
                        : palette.textSecondary.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              scripture.textKo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OmseoTypography.scriptureVerse(context, fontSize: 15.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterTextToggle extends StatelessWidget {
  const _FilterTextToggle({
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
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? palette.textPrimary : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}
