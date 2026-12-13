import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';

/// Displays the matched scripture passage, citation, boatman reflection, and
/// bookmark toggle.
class ScriptureResponseCard extends StatefulWidget {
  const ScriptureResponseCard({
    super.key,
    required this.scripture,
    required this.reflection,
    required this.isLlmGenerated,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final Scripture scripture;
  final String reflection;
  final bool isLlmGenerated;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  State<ScriptureResponseCard> createState() => _ScriptureResponseCardState();
}

class _ScriptureResponseCardState extends State<ScriptureResponseCard> {
  bool _showOriginal = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final hasOriginal = widget.scripture.textOriginal != null &&
        widget.scripture.textOriginal!.trim().isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.scripture.formattedCitation,
                    style: OmseoTypography.scriptureSource(context),
                  ),
                ),
                IconButton(
                  tooltip: widget.isBookmarked ? '책갈피 해제' : '간직하기',
                  onPressed: widget.onToggleBookmark,
                  icon: Icon(
                    widget.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                    color: widget.isBookmarked
                        ? palette.accent
                        : palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              widget.scripture.textKo,
              style: OmseoTypography.scriptureVerse(context, fontSize: 18),
            ),
            if (hasOriginal) ...[
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _showOriginal = !_showOriginal),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _showOriginal ? '원문 접기' : '원문 함께 보기',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        _showOriginal
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: palette.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showOriginal) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.scripture.textOriginal!,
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
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.isLlmGenerated ? '온디바이스 뱃사공 회답' : '오늘의 경전 해설',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: palette.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.reflection,
              style: OmseoTypography.reflectionBody(context),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final theme in widget.scripture.themes)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.divider),
                    ),
                    child: Text(
                      '#$theme',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
