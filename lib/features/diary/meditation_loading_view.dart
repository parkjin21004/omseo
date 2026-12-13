import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';

/// Quiet breathing wait screen without extraneous explanatory prose.
class MeditationLoadingView extends StatefulWidget {
  const MeditationLoadingView({
    super.key,
    required this.stage,
    this.selectedScripture,
    this.streamingReflection = '',
  });

  final ReflectionStage stage;
  final Scripture? selectedScripture;
  final String streamingReflection;

  @override
  State<MeditationLoadingView> createState() => _MeditationLoadingViewState();
}

class _MeditationLoadingViewState extends State<MeditationLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final statusText = widget.stage == ReflectionStage.searchingScripture
        ? '경전을 찾는 중'
        : '경전을 펼치는 중';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final pulse = Curves.easeInOut.transform(_controller.value);
                return SizedBox(
                  width: 132,
                  height: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 84 + pulse * 40,
                        height: 84 + pulse * 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.accent
                                .withValues(alpha: 0.14 + 0.16 * (1 - pulse)),
                          ),
                        ),
                      ),
                      child!,
                    ],
                  ),
                );
              },
              child: Text(
                'ॐ',
                style: TextStyle(
                  fontFamily: OmseoTypography.serifFamily,
                  fontFamilyFallback: OmseoTypography.serifFallback,
                  fontSize: 28,
                  color: palette.accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 13.5,
                letterSpacing: 0.4,
                color: palette.textSecondary,
              ),
            ),
            if (widget.selectedScripture != null) ...[
              const SizedBox(height: 28),
              Text(
                widget.selectedScripture!.textKo,
                textAlign: TextAlign.center,
                style: OmseoTypography.scriptureVerse(context, fontSize: 17),
              ),
              if (widget.streamingReflection.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  widget.streamingReflection,
                  textAlign: TextAlign.center,
                  style: OmseoTypography.reflectionBody(context),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
