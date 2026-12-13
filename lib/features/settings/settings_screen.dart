import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/omseo_colors.dart';
import '../../core/utils/platform_info.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/model_manager/model_catalog.dart';
import '../ai_engine/model_manager/model_download_manager.dart';
import '../ai_engine/providers/app_providers.dart';
import '../ai_engine/providers/app_settings_provider.dart';

/// Minimalist settings screen: single automatic AI reflection toggle, Hanji/Night
/// theme switch, local JSON backup, and hidden 5-tap developer PoC entry.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exporting = false;
  int _devTapCount = 0;

  Future<void> _exportJson() async {
    setState(() => _exporting = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final jsonStr = await db.exportAllDataToJson();
      final ts = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final savedPath =
          await saveJsonBackupFile('omseo_backup_$ts.json', jsonStr);

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('기록 내보내기'),
          content: Text(
            savedPath != null
                ? '기기 내부에 저장되었습니다.\n$savedPath'
                : '${(jsonStr.length / 1024).toStringAsFixed(1)} KB 백업 데이터가 준비되었습니다.',
            style: const TextStyle(fontSize: 13.5, height: 1.55),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: jsonStr));
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('클립보드에 복사했습니다.')),
                );
              },
              child: const Text('복사'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('닫기'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('내보내기 실패: $e')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _handleVersionTap() {
    _devTapCount++;
    if (_devTapCount >= 5) {
      _devTapCount = 0;
      context.push('/poc-lab');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final settings = ref.watch(appSettingsProvider);
    final downloads = ref.watch(modelDownloadControllerProvider);
    final installedMap =
        ref.watch(installedModelsProvider).asData?.value ?? const {};

    final primaryLlm = ModelCatalog.primaryLlm;
    final isInstalled = installedMap[primaryLlm.id] ?? false;
    final progress = downloads[primaryLlm.id];
    final status = progress?.status ?? ModelDownloadStatus.idle;
    final busy = status == ModelDownloadStatus.downloading ||
        status == ModelDownloadStatus.verifying;
    final aiEnabled = settings.executionMode == AiExecutionMode.full;

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _sectionLabel(context, '화면'),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.light, label: Text('한지')),
                ButtonSegment(value: ThemeMode.dark, label: Text('밤')),
                ButtonSegment(value: ThemeMode.system, label: Text('자동')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) {
                unawaited(
                  ref.read(appSettingsProvider.notifier).setThemeMode(s.first),
                );
              },
            ),
            const SizedBox(height: 28),
            _sectionLabel(context, '회답'),
            const SizedBox(height: 6),
            SwitchListTile.adaptive(
              key: const Key('ai_reflection_switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'AI 맞춤 회답',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                '일기와 경전을 잇는 짧은 문장을 기기 안에서 짓습니다.',
                style: TextStyle(fontSize: 13, color: palette.textSecondary),
              ),
              activeTrackColor: palette.accent,
              value: aiEnabled,
              onChanged: (enabled) {
                final nextMode = enabled
                    ? AiExecutionMode.full
                    : AiExecutionMode.lightweight;
                unawaited(
                  ref
                      .read(appSettingsProvider.notifier)
                      .setExecutionMode(nextMode),
                );
                // Ensure the single default model is selected automatically.
                if (enabled && settings.selectedLlmId != primaryLlm.id) {
                  unawaited(
                    ref
                        .read(appSettingsProvider.notifier)
                        .setSelectedLlmId(primaryLlm.id),
                  );
                }
              },
            ),
            if (aiEnabled || isInstalled || busy) ...[
              const SizedBox(height: 6),
              if (isWebPlatform)
                Text(
                  '웹 프리뷰에서는 기본 경전 해설로 동작합니다.',
                  style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isInstalled
                                  ? '회답 엔진 준비됨 · ${primaryLlm.sizeLabel}'
                                  : '회답 엔진 · ${primaryLlm.sizeLabel} (Wi-Fi 권장)',
                              style: TextStyle(
                                fontSize: 13,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          if (isInstalled)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => unawaited(
                                ref
                                    .read(modelDownloadControllerProvider
                                        .notifier)
                                    .deleteModel(primaryLlm),
                              ),
                              child: Text(
                                '비우기',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            )
                          else if (busy)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => ref
                                  .read(
                                      modelDownloadControllerProvider.notifier)
                                  .pauseDownload(primaryLlm.id),
                              child: const Text(
                                '일시 정지',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            )
                          else
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => ref
                                  .read(
                                      modelDownloadControllerProvider.notifier)
                                  .startDownload(primaryLlm),
                              child: Text(
                                status == ModelDownloadStatus.paused
                                    ? '이어받기'
                                    : '받기',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (busy) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: progress?.fraction),
                      ],
                      if (status == ModelDownloadStatus.error &&
                          progress?.errorMessage != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          progress!.errorMessage!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: Divider(),
            ),
            _sectionLabel(context, '기록'),
            const SizedBox(height: 4),
            ListTile(
              key: const Key('export_json_tile'),
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'JSON 백업 내보내기',
                style: TextStyle(fontSize: 15),
              ),
              trailing: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 1.8),
                    )
                  : Icon(
                      Icons.chevron_right_rounded,
                      color: palette.textSecondary,
                    ),
              onTap: _exporting ? null : _exportJson,
            ),
            const SizedBox(height: 44),
            Center(
              child: GestureDetector(
                key: const Key('version_footer_tap'),
                behavior: HitTestBehavior.opaque,
                onTap: _handleVersionTap,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    '옴서 0.1.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        color: context.omseoColors.textSecondary,
      ),
    );
  }
}
