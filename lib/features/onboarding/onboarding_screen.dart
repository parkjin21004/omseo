import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/providers/app_settings_provider.dart';

/// Austere single-screen onboarding focusing strictly on whitespace and intent.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    await ref
        .read(appSettingsProvider.notifier)
        .completeOnboarding(mode: AiExecutionMode.lightweight);
    if (context.mounted) {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.omseoColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 3),
              Text(
                'ॐ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: OmseoTypography.serifFamily,
                  fontFamilyFallback: OmseoTypography.serifFallback,
                  fontSize: 36,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                '옴서',
                textAlign: TextAlign.center,
                style: OmseoTypography.scriptureVerse(context, fontSize: 24)
                    .copyWith(letterSpacing: 2.0),
              ),
              const SizedBox(height: 16),
              Text(
                '하루를 적으면 한 구절의 경전이 답합니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.7,
                  color: palette.textSecondary,
                ),
              ),
              const Spacer(flex: 4),
              Text(
                '모든 기록은 기기 안에만 머뭅니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textSecondary.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('onboarding_start_button'),
                onPressed: () => _start(context, ref),
                child: const Text('시작하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
