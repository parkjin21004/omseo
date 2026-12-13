import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';

/// Breathing concentric ripple meditation view shown while on-device embedding
/// search and LLM streaming unfold.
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
        ? '강물에 하루를 띄워 보내는 중...'
        : '오늘의 경전을 펼치는 중...';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final pulse = Curves.easeInOut.transform(_controller.value);
              return SizedBox(
                width: 170,
                height: 170,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 112 + pulse * 52,
                      height: 112 + pulse * 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.16 + 0.14 * (1 - pulse)),
                          width: 1.2,
                        ),
                      ),
                    ),
                    Container(
                      width: 86 + pulse * 30,
                      height: 86 + pulse * 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accentSoft.withValues(alpha: 0.35 + 0.25 * pulse),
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
                fontFamily: 'Georgia',
                fontSize: 34,
                color: palette.accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            statusText,
            style: OmseoTypography.scriptureVerse(context, fontSize: 17),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '모든 과정은 외부 서버 없이 기기 안에서 고요히 이루어집니다.',
            style: TextStyle(
              fontSize: 13,
              color: palette.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (widget.selectedScripture != null) ...[
            const SizedBox(height: 28),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.selectedScripture!.formattedCitation,
                      style: OmseoTypography.scriptureSource(context),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.selectedScripture!.textKo,
                      style: OmseoTypography.scriptureVerse(context, fontSize: 16.5),
                    ),
                    if (widget.streamingReflection.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Divider(),
                      ),
                      Text(
                        widget.streamingReflection,
                        style: OmseoTypography.reflectionBody(context),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
