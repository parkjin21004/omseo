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

/// Calm circular 108 Mala beads visualization with zero streak penalty.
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          children: [
            SizedBox(
              width: 224,
              height: 224,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(224, 224),
                    painter: _MalaBeadsPainter(
                      filledCount: progress.filledBeads,
                      totalBeads: MalaBeadProgress.beadsPerMala,
                      filledColor: palette.accent,
                      emptyColor: palette.beadEmpty,
                      threadColor: palette.divider,
                      backgroundColor: palette.surfaceElevated,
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
                          fontSize: 22,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progress.completedRounds > 0
                            ? '염주 ${progress.completedRounds}바퀴 원만'
                            : '백팔 염주',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.accent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '연속 기록의 부담 없이, 하루를 돌아본 마음만큼 조용히 염주 알이 채워집니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: palette.textSecondary,
              ),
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
    final radius = min(size.width, size.height) / 2 - 16;

    final threadPaint = Paint()
      ..color = threadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, threadPaint);

    // Draw 108 beads clockwise after the top guru bead.
    final step = (2 * pi) / (totalBeads + 2);
    final startAngle = -pi / 2 + step * 1.5;

    final filledPaint = Paint()..color = filledColor;
    final emptyPaint = Paint()..color = emptyColor;
    final ringPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    for (var i = 0; i < totalBeads; i++) {
      final angle = startAngle + i * step;
      final bx = center.dx + radius * cos(angle);
      final by = center.dy + radius * sin(angle);
      final beadCenter = Offset(bx, by);
      final isQuarterMarker = (i + 1) % 27 == 0;
      final beadRadius = isQuarterMarker ? 3.2 : 2.35;

      canvas.drawCircle(
        beadCenter,
        beadRadius,
        i < filledCount ? filledPaint : emptyPaint,
      );
      if (isQuarterMarker) {
        canvas.drawCircle(beadCenter, beadRadius, ringPaint);
      }
    }

    // Draw top Guru Bead (모주) at 12 o'clock.
    final guruCenter = Offset(center.dx, center.dy - radius);
    canvas.drawCircle(
      guruCenter,
      5.2,
      filledCount > 0 ? filledPaint : emptyPaint,
    );
    canvas.drawCircle(
      guruCenter,
      7.2,
      Paint()
        ..color = filledColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _MalaBeadsPainter oldDelegate) {
    return oldDelegate.filledCount != filledCount ||
        oldDelegate.filledColor != filledColor ||
        oldDelegate.emptyColor != emptyColor;
  }
}
