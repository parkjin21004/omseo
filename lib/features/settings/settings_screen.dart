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

/// Application settings covering execution mode, on-device model downloads,
/// theme selection, local JSON export, and the LiteRT PoC Benchmark Lab.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _exporting = false;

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
          title: const Text('로컬 JSON 내보내기 완료'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (savedPath != null) ...[
                Text('저장 경로:\n$savedPath',
                    style: const TextStyle(fontSize: 12.5)),
                const SizedBox(height: 12),
              ],
              Text(
                savedPath != null
                    ? '총 ${(jsonStr.length / 1024).toStringAsFixed(1)} KB 분량의 일기와 서고 기록이 기기 내부에 저장되었습니다.'
                    : '총 ${(jsonStr.length / 1024).toStringAsFixed(1)} KB 분량의 백업 JSON이 준비되었습니다. 아래 버튼으로 복사할 수 있습니다.',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: jsonStr));
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('JSON 백업 내용을 클립보드에 복사했습니다.')),
                );
              },
              child: const Text('JSON 복사'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('확인'),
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

  Future<void> _editTokenDialog(String? current) async {
    final ctrl = TextEditingController(text: current ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('HuggingFace 토큰 설정'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'hf_... (게이트 모델 다운로드 시에만 필요)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('저장'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref.read(appSettingsProvider.notifier).setHfToken(ctrl.text);
    }
    ctrl.dispose();
  }

  Future<void> _editCustomPathsDialog(AppSettingsState settings) async {
    final llmCtrl = TextEditingController(text: settings.customLlmPath ?? '');
    final embCtrl =
        TextEditingController(text: settings.customEmbeddingPath ?? '');
    final tokCtrl =
        TextEditingController(text: settings.customTokenizerPath ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('로컬 모델 파일 직접 지정 (PoC용)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: llmCtrl,
                decoration: const InputDecoration(
                  labelText: '.litertlm 모델 경로 (선택)',
                  hintText: '/data/local/tmp/model.litertlm',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: embCtrl,
                decoration: const InputDecoration(
                  labelText: '.tflite 임베딩 모델 경로 (선택)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tokCtrl,
                decoration: const InputDecoration(
                  labelText: 'sentencepiece.model 경로 (선택)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('적용'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref.read(appSettingsProvider.notifier).setCustomModelPaths(
            llmPath: llmCtrl.text,
            embeddingPath: embCtrl.text,
            tokenizerPath: tokCtrl.text,
          );
    }
    llmCtrl.dispose();
    embCtrl.dispose();
    tokCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final settings = ref.watch(appSettingsProvider);
    final downloads = ref.watch(modelDownloadControllerProvider);
    final installedMap =
        ref.watch(installedModelsProvider).asData?.value ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          _sectionTitle(context, 'AI 실행 모드'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                RadioGroup<AiExecutionMode>(
                  groupValue: settings.executionMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      unawaited(
                        ref
                            .read(appSettingsProvider.notifier)
                            .setExecutionMode(mode),
                      );
                    }
                  },
                  child: const Column(
                    children: [
                      RadioListTile<AiExecutionMode>(
                        value: AiExecutionMode.lightweight,
                        title: Text('경량 모드 (임베딩 + 정적 해설)'),
                        subtitle: Text('RAM 사용을 최소화하며 항상 즉시 동작합니다.'),
                      ),
                      Divider(height: 1),
                      RadioListTile<AiExecutionMode>(
                        value: AiExecutionMode.full,
                        title: Text('완전 모드 (온디바이스 LLM 회답)'),
                        subtitle: Text('설치된 .litertlm 모델이 일기와 경전을 잇는 회답을 생성합니다.'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(context, '테마'),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('따뜻한 한지')),
              ButtonSegment(value: ThemeMode.dark, label: Text('사찰의 밤')),
              ButtonSegment(value: ThemeMode.system, label: Text('기기 설정')),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) {
              unawaited(
                ref.read(appSettingsProvider.notifier).setThemeMode(s.first),
              );
            },
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(context, '온디바이스 모델 관리'),
              TextButton(
                onPressed: () => _editTokenDialog(settings.hfToken),
                child: Text(
                  settings.hfToken == null ? 'HF 토큰 등록' : 'HF 토큰 변경',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final spec in ModelCatalog.allModels) ...[
            _ModelDownloadCard(
              spec: spec,
              isInstalled: installedMap[spec.id] ?? false,
              isSelected: settings.selectedLlmId == spec.id,
              progress: downloads[spec.id],
              onSelect: spec.kind == ModelArtifactKind.llm
                  ? () => unawaited(
                        ref
                            .read(appSettingsProvider.notifier)
                            .setSelectedLlmId(spec.id),
                      )
                  : null,
              onDownloadOrResume: () => ref
                  .read(modelDownloadControllerProvider.notifier)
                  .startDownload(spec),
              onPause: () => ref
                  .read(modelDownloadControllerProvider.notifier)
                  .pauseDownload(spec.id),
              onDelete: () => unawaited(
                ref
                    .read(modelDownloadControllerProvider.notifier)
                    .deleteModel(spec),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Card(
            child: ListTile(
              leading: Icon(Icons.folder_open_outlined, color: palette.accent),
              title: const Text('사이드로드 모델 경로 직접 지정'),
              subtitle: Text(
                settings.customLlmPath ?? 'adb push / Finder로 넣은 로컬 파일 경로 지정',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _editCustomPathsDialog(settings),
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(context, '데이터 및 검증 도구'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('export_json_tile'),
                  leading:
                      Icon(Icons.download_outlined, color: palette.accent),
                  title: const Text('로컬 JSON 내보내기'),
                  subtitle: const Text('일기와 서고 수집 기록을 기기 내 JSON 파일로 백업합니다.'),
                  trailing: _exporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: _exporting ? null : _exportJson,
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('open_poc_lab_tile'),
                  leading: Icon(Icons.speed_rounded, color: palette.accent),
                  title: const Text('LiteRT 온디바이스 AI PoC 랩'),
                  subtitle: const Text('실기기 임베딩 검색 속도 · 순차 로드/언로드 · TTFT/RAM 실측'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/poc-lab'),
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: context.omseoColors.textSecondary,
      ),
    );
  }
}

class _ModelDownloadCard extends StatelessWidget {
  const _ModelDownloadCard({
    required this.spec,
    required this.isInstalled,
    required this.isSelected,
    required this.progress,
    required this.onSelect,
    required this.onDownloadOrResume,
    required this.onPause,
    required this.onDelete,
  });

  final ModelArtifactSpec spec;
  final bool isInstalled;
  final bool isSelected;
  final ModelDownloadProgress? progress;
  final VoidCallback? onSelect;
  final VoidCallback onDownloadOrResume;
  final VoidCallback onPause;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final status = progress?.status ?? ModelDownloadStatus.idle;
    final busy = status == ModelDownloadStatus.downloading ||
        status == ModelDownloadStatus.verifying;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    spec.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    spec.sizeLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              spec.description,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: palette.textSecondary,
              ),
            ),
            if (spec.recommendedNote != null) ...[
              const SizedBox(height: 4),
              Text(
                '${spec.license} · ${spec.recommendedNote}',
                style: TextStyle(fontSize: 11.5, color: palette.accent),
              ),
            ],
            if (busy) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress?.fraction),
              const SizedBox(height: 6),
              Text(
                status == ModelDownloadStatus.verifying
                    ? 'SHA-256 무결성 검증 중...'
                    : '${((progress?.fraction ?? 0) * 100).toStringAsFixed(1)}% (${((progress?.downloadedBytes ?? 0) / (1024 * 1024)).toStringAsFixed(1)} MB)',
                style: TextStyle(fontSize: 12, color: palette.textSecondary),
              ),
            ],
            if (status == ModelDownloadStatus.error &&
                progress?.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                progress!.errorMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isInstalled && onSelect != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: isSelected
                        ? Chip(
                            label: const Text('사용 중'),
                            backgroundColor: palette.accentSoft,
                          )
                        : OutlinedButton(
                            onPressed: onSelect,
                            child: const Text('선택'),
                          ),
                  ),
                if (isInstalled)
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('삭제'),
                  )
                else if (busy)
                  OutlinedButton.icon(
                    onPressed: onPause,
                    icon: const Icon(Icons.pause_rounded, size: 17),
                    label: const Text('일시 정지'),
                  )
                else
                  FilledButton.icon(
                    onPressed: onDownloadOrResume,
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: Text(
                      status == ModelDownloadStatus.paused ? '이어받기' : '다운로드',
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
