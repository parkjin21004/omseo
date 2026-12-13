import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/model_manager/model_catalog.dart';
import '../ai_engine/model_manager/model_download_manager.dart';
import '../ai_engine/providers/app_providers.dart';
import '../ai_engine/providers/app_settings_provider.dart';

/// First-run onboarding introducing OMSEO's privacy-first philosophy and letting
/// the user choose between Lightweight mode and Full on-device LLM mode.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  AiExecutionMode _selectedMode = AiExecutionMode.lightweight;

  Future<void> _finishOnboarding() async {
    await ref
        .read(appSettingsProvider.notifier)
        .completeOnboarding(mode: _selectedMode);
    if (mounted) {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final downloads = ref.watch(modelDownloadControllerProvider);
    final installed =
        ref.watch(installedModelsProvider).asData?.value ?? const {};
    final defaultLlm = ModelCatalog.findById(ModelCatalog.defaultLlmId)!;
    final llmProgress = downloads[defaultLlm.id];
    final llmInstalled = installed[defaultLlm.id] ?? false;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Center(
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accentSoft,
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.45),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'ॐ',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 34,
                    color: palette.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '옴서 (ॐ書)',
              textAlign: TextAlign.center,
              style: OmseoTypography.scriptureVerse(context, fontSize: 24),
            ),
            const SizedBox(height: 10),
            Text(
              '강물의 모든 소리가 하나로 녹아들어 옴(Om)으로 울려 퍼지듯,\n하루의 번뇌와 감정을 기록하면 한 구절의 경전이 고요히 화답합니다.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.65,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.divider),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 15, color: palette.accent),
                    const SizedBox(width: 6),
                    Text(
                      '100% 온디바이스 · 외부 전송 없는 프라이버시 일기장',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              '실행 방식 선택',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            _ModeOptionCard(
              key: const Key('onboarding_lightweight_card'),
              title: '경량 모드 (바로 시작 · 권장)',
              subtitle:
                  '온디바이스 경전 벡터 매칭과 사전 큐레이션된 법담 해설을 제공합니다. 추가 대용량 다운로드 없이 즉시 시작할 수 있습니다.',
              badge: '즉시 실행 · ~3MB',
              selected: _selectedMode == AiExecutionMode.lightweight,
              onTap: () =>
                  setState(() => _selectedMode = AiExecutionMode.lightweight),
            ),
            const SizedBox(height: 12),
            _ModeOptionCard(
              key: const Key('onboarding_full_card'),
              title: '완전 모드 (온디바이스 AI 회답)',
              subtitle:
                  '경전 검색 후 기기 내 소형 LLM(${defaultLlm.name})이 일기와 경전을 잇는 짧은 회답을 직접 생성합니다. Wi-Fi 환경에서 모델 다운로드를 권장합니다.',
              badge: 'Wi-Fi 권장 · ${defaultLlm.sizeLabel}',
              selected: _selectedMode == AiExecutionMode.full,
              onTap: () => setState(() => _selectedMode = AiExecutionMode.full),
            ),
            if (_selectedMode == AiExecutionMode.full) ...[
              const SizedBox(height: 12),
              Card(
                color: palette.surface,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        llmInstalled
                            ? '${defaultLlm.name} 모델이 준비되어 있습니다.'
                            : '${defaultLlm.name} (${defaultLlm.sizeLabel})',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        llmInstalled
                            ? '이제 오프라인에서도 맞춤형 AI 회답을 받을 수 있습니다.'
                            : '지금 미리 받거나, 우선 앱을 시작한 뒤 설정에서 다운로드할 수 있습니다. (미설치 시 정적 해설로 자동 폴백됩니다.)',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: palette.textSecondary,
                        ),
                      ),
                      if (llmProgress != null &&
                          (llmProgress.status ==
                                  ModelDownloadStatus.downloading ||
                              llmProgress.status ==
                                  ModelDownloadStatus.verifying)) ...[
                        const SizedBox(height: 10),
                        LinearProgressIndicator(value: llmProgress.fraction),
                        const SizedBox(height: 6),
                        Text(
                          llmProgress.status == ModelDownloadStatus.verifying
                              ? 'SHA-256 무결성 검증 중...'
                              : '${((llmProgress.fraction ?? 0) * 100).toStringAsFixed(1)}% 다운로드 중',
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                      if (!llmInstalled) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton(
                            onPressed: () {
                              if (llmProgress?.status ==
                                  ModelDownloadStatus.downloading) {
                                ref
                                    .read(modelDownloadControllerProvider
                                        .notifier)
                                    .pauseDownload(defaultLlm.id);
                              } else {
                                ref
                                    .read(modelDownloadControllerProvider
                                        .notifier)
                                    .startDownload(defaultLlm);
                              }
                            },
                            child: Text(
                              llmProgress?.status ==
                                      ModelDownloadStatus.downloading
                                  ? '일시 정지'
                                  : '지금 모델 받기',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 28),
            FilledButton(
              key: const Key('onboarding_start_button'),
              onPressed: _finishOnboarding,
              child: const Text('고요히 시작하기'),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft.withValues(alpha: 0.45) : palette.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.accent : palette.divider,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? palette.accent : palette.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                height: 1.55,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.divider),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11.5,
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
