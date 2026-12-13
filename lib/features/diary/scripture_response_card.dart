import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';

/// Pure typographic scripture response block without decorative badges or tags.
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: widget.isBookmarked ? '책갈피 해제' : '간직하기',
                onPressed: widget.onToggleBookmark,
                icon: Icon(
                  widget.isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 20,
                  color: widget.isBookmarked
                      ? palette.accent
                      : palette.textSecondary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            widget.scripture.textKo,
            style: OmseoTypography.scriptureVerse(context, fontSize: 19),
          ),
          if (hasOriginal) ...[
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _showOriginal = !_showOriginal),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  _showOriginal ? '원문 닫기' : '원문',
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
            if (_showOriginal) ...[
              const SizedBox(height: 6),
              Text(
                widget.scripture.textOriginal!,
                style: TextStyle(
                  fontFamily: OmseoTypography.serifFamily,
                  fontFamilyFallback: OmseoTypography.serifFallback,
                  fontSize: 13,
                  height: 1.65,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ],
          const SizedBox(height: 22),
          Container(
            width: 28,
            height: 1,
            color: palette.divider,
          ),
          const SizedBox(height: 18),
          Text(
            widget.reflection,
            style: OmseoTypography.reflectionBody(context),
          ),
        ],
      ),
    );
  }
}
