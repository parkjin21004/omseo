import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';

/// Progress metrics along a 108-bead Buddhist mala loop.
@immutable
class MalaBeadProgress {
  const MalaBeadProgress({
    required this.totalEntries,
    required this.filledBeads,
    required this.completedRounds,
  });

  static const int beadsPerMala = 108;

  final int totalEntries;
  final int filledBeads;
  final int completedRounds;

  factory MalaBeadProgress.fromCount(int totalEntries) {
    if (totalEntries <= 0) {
      return const MalaBeadProgress(
        totalEntries: 0,
        filledBeads: 0,
        completedRounds: 0,
      );
    }
    final completedRounds = totalEntries ~/ beadsPerMala;
    final rem = totalEntries % beadsPerMala;
    final filledBeads = rem == 0 ? beadsPerMala : rem;
    return MalaBeadProgress(
      totalEntries: totalEntries,
      filledBeads: filledBeads,
      completedRounds: completedRounds,
    );
  }
}

/// Compact borderless 108 Mala beads ring without decorative prose.
class MalaBeadsWidget extends StatelessWidget {
  const MalaBeadsWidget({
    super.key,
    required this.totalEntries,
  });

  final int totalEntries;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final progress = MalaBeadProgress.fromCount(totalEntries);

    return Center(
      child: SizedBox(
        width: 156,
        height: 156,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(156, 156),
              painter: _MalaBeadsPainter(
                filledCount: progress.filledBeads,
                totalBeads: MalaBeadProgress.beadsPerMala,
                filledColor: palette.accent,
                emptyColor: palette.beadEmpty.withValues(alpha: 0.65),
                threadColor: palette.divider.withValues(alpha: 0.7),
                backgroundColor: palette.background,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${progress.filledBeads} / 108',
                  key: const Key('mala_bead_count_label'),
                  style: OmseoTypography.scriptureVerse(
                    context,
                    fontSize: 17,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
                if (progress.completedRounds > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${progress.completedRounds}바퀴',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: palette.accent,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MalaBeadsPainter extends CustomPainter {
  const _MalaBeadsPainter({
    required this.filledCount,
    required this.totalBeads,
    required this.filledColor,
    required this.emptyColor,
    required this.threadColor,
    required this.backgroundColor,
  });

  final int filledCount;
  final int totalBeads;
  final Color filledColor;
  final Color emptyColor;
  final Color threadColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;

    final threadPaint = Paint()
      ..color = threadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawCircle(center, radius, threadPaint);

    final step = (2 * pi) / (totalBeads + 2);
    final startAngle = -pi / 2 + step * 1.5;

    final filledPaint = Paint()..color = filledColor;
    final emptyPaint = Paint()..color = emptyColor;
    final ringPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    for (var i = 0; i < totalBeads; i++) {
      final angle = startAngle + i * step;
      final bx = center.dx + radius * cos(angle);
      final by = center.dy + radius * sin(angle);
      final beadCenter = Offset(bx, by);
      final isQuarterMarker = (i + 1) % 27 == 0;
      final beadRadius = isQuarterMarker ? 2.4 : 1.75;

      canvas.drawCircle(
        beadCenter,
        beadRadius,
        i < filledCount ? filledPaint : emptyPaint,
      );
      if (isQuarterMarker) {
        canvas.drawCircle(beadCenter, beadRadius, ringPaint);
      }
    }

    // Top Guru Bead (모주)
    final guruCenter = Offset(center.dx, center.dy - radius);
    canvas.drawCircle(
      guruCenter,
      3.8,
      filledCount > 0 ? filledPaint : emptyPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MalaBeadsPainter oldDelegate) {
    return oldDelegate.filledCount != filledCount ||
        oldDelegate.filledColor != filledColor ||
        oldDelegate.emptyColor != emptyColor;
  }
}
