import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/omseo_colors.dart';
import '../../core/theme/omseo_theme.dart';
import '../../core/utils/platform_info.dart';
import '../ai_engine/domain/ai_mode.dart';
import '../ai_engine/model_manager/model_catalog.dart';
import '../ai_engine/providers/app_providers.dart';
import '../ai_engine/providers/app_settings_provider.dart';

/// Milestone 1 real-device diagnostic & benchmark lab verifying:
/// 1. Embedding load/infer/Isolate retrieval speed & Top-3 accuracy.
/// 2. Sequential Load -> Infer -> Dispose lifecycle, TTFT, tokens/sec, and RSS.
class PocBenchmarkScreen extends ConsumerStatefulWidget {
  const PocBenchmarkScreen({super.key});

  @override
  ConsumerState<PocBenchmarkScreen> createState() => _PocBenchmarkScreenState();
}

class _PocBenchmarkScreenState extends ConsumerState<PocBenchmarkScreen> {
  final TextEditingController _queryController = TextEditingController(
    text: '오늘 업무가 너무 벅차고 마음이 복잡해서 잠시 멈추어 숨을 고르고 싶다.',
  );

  bool _runningRetrieval = false;
  bool _runningPipeline = false;

  List<(Scripture, double)> _top3 = const [];
  String? _retrievalStats;
  String _streamedOutput = '';
  InferenceMetrics? _lastMetrics;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _runRetrievalBench() async {
    setState(() {
      _runningRetrieval = true;
      _top3 = const [];
      _retrievalStats = null;
    });
    try {
      final orchestrator = ref.read(aiOrchestratorProvider);
      final res = await orchestrator.retrieveTopKOnly(
        _queryController.text.trim(),
        topK: 3,
      );
      if (!mounted) return;
      setState(() {
        _top3 = res.topK;
        _retrievalStats =
            '모델: ${res.modelId} · 로드 ${res.loadMs}ms · 임베딩 ${res.inferMs}ms · Isolate 검색 ${res.searchMs}ms';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _retrievalStats = '오류: $e');
    } finally {
      if (mounted) setState(() => _runningRetrieval = false);
    }
  }

  Future<void> _runSequentialBench() async {
    setState(() {
      _runningPipeline = true;
      _streamedOutput = '';
      _lastMetrics = null;
    });

    try {
      final orchestrator = ref.read(aiOrchestratorProvider);
      await for (final event in orchestrator.recommendAndReflect(
        entryDate: AppDatabase.formatDateKey(DateTime.now()),
        diaryText: _queryController.text.trim(),
        moodTags: const ['피로', '번뇌'],
        mode: AiExecutionMode.full,
        persistToDb: false,
      )) {
        if (!mounted) return;
        setState(() {
          if (event.partialReflection.isNotEmpty) {
            _streamedOutput = event.partialReflection;
          }
          if (event.metrics != null) {
            _lastMetrics = event.metrics;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _runningPipeline = false);
    }
  }

  String _formatMb(int bytes) =>
      bytes <= 0 ? '-' : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final palette = context.omseoColors;
    final settings = ref.watch(appSettingsProvider);
    final modelsDir = ref.watch(modelsBaseDirProvider);
    final seedModelId = ref.watch(seedEmbeddingModelIdProvider);
    final activeLlmPath = resolveActiveLlmPath(settings, modelsDir);
    final activeLiteRtEmb =
        resolveActiveLiteRtEmbedding(settings, modelsDir, seedModelId);
    final orchestrator = ref.watch(aiOrchestratorProvider);

    final currentRss = currentRssBytes;
    final maxRss = maxRssBytes;
    final isIos = isIosPlatform;

    return Scaffold(
      appBar: AppBar(title: const Text('LiteRT AI PoC 랩')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '런타임 & 메모리 진단',
                    style: OmseoTypography.scriptureSource(context),
                  ),
                  const SizedBox(height: 10),
                  _infoRow('플랫폼', platformOperatingSystem),
                  _infoRow('시드 임베딩 ID', seedModelId),
                  _infoRow(
                    '활성 임베딩 엔진',
                    activeLiteRtEmb != null
                        ? 'LiteRT (${activeLiteRtEmb.modelId})'
                        : 'KoHashEmbedder (ko-hash-768-v1)',
                  ),
                  _infoRow(
                    '활성 LLM (.litertlm)',
                    activeLlmPath ?? '미설치 (정적 해설 폴백)',
                  ),
                  _infoRow(
                    '메모리 RSS (현재 / 피크)',
                    '${_formatMb(currentRss)} / ${_formatMb(maxRss)}',
                  ),
                  _infoRow(
                    '모델 적재 상태',
                    'Emb=${orchestrator.isEmbeddingLoaded}, LLM=${orchestrator.isLlmLoaded}',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isIos
                        ? 'LiteRT-LM 백엔드 (iOS는 CPU 전용)'
                        : 'LiteRT-LM 가속 백엔드',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    segments: [
                      const ButtonSegment(value: 'cpu', label: Text('CPU')),
                      ButtonSegment(
                        value: 'gpu',
                        label: const Text('GPU'),
                        enabled: !isIos,
                      ),
                      ButtonSegment(
                        value: 'npu',
                        label: const Text('NPU'),
                        enabled: !isIos,
                      ),
                    ],
                    selected: {
                      isIos ? 'cpu' : settings.preferredBackendName,
                    },
                    onSelectionChanged: (sel) {
                      unawaited(
                        ref
                            .read(appSettingsProvider.notifier)
                            .setPreferredBackend(sel.first),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _queryController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: '테스트 한국어 일기 문장',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _runningRetrieval || _runningPipeline
                      ? null
                      : _runRetrievalBench,
                  child: Text(_runningRetrieval ? '검색 중...' : '1. Top-3 검색 검증'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: _runningRetrieval || _runningPipeline
                      ? null
                      : _runSequentialBench,
                  child: Text(
                    _runningPipeline ? '추론 중...' : '2. 순차 RAG+LLM 실측',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await orchestrator.unloadAllModels();
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.memory_rounded, size: 18),
            label: const Text('적재된 모델 즉시 언로드 (RAM 해제)'),
          ),
          const SizedBox(height: 12),
          Card(
            child: ExpansionTile(
              title: const Text(
                '개발자 모델 오버라이드 (벤치마크 전용)',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: settings.selectedLlmId,
                  decoration: const InputDecoration(labelText: '벤치마크 카탈로그 모델'),
                  items: [
                    for (final m in ModelCatalog.llmModels)
                      DropdownMenuItem(
                        value: m.id,
                        child: Text('${m.name} (${m.sizeLabel})'),
                      ),
                  ],
                  onChanged: (id) {
                    if (id != null) {
                      unawaited(
                        ref
                            .read(appSettingsProvider.notifier)
                            .setSelectedLlmId(id),
                      );
                    }
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => _openSideloadDialog(settings),
                    child: const Text('로컬 경로 / HF 토큰 지정'),
                  ),
                ),
              ],
            ),
          ),
          if (_retrievalStats != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _retrievalStats!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: palette.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final (sc, score) in _top3)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '• [${score.toStringAsFixed(3)}] ${sc.formattedCitation}\n  ${sc.textKo}',
                          style: const TextStyle(fontSize: 13, height: 1.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (_streamedOutput.isNotEmpty || _lastMetrics != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '순차 파이프라인 결과 & 텔레메트리',
                      style: OmseoTypography.scriptureSource(context),
                    ),
                    const SizedBox(height: 8),
                    if (_streamedOutput.isNotEmpty)
                      Text(
                        _streamedOutput,
                        style: OmseoTypography.reflectionBody(context),
                      ),
                    if (_lastMetrics != null) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      _infoRow(
                        'Emb 로드 / 추론 / 검색',
                        '${_lastMetrics!.embeddingLoadMs} / ${_lastMetrics!.embeddingInferMs} / ${_lastMetrics!.retrievalMs} ms',
                      ),
                      _infoRow('LLM 로드 시간', '${_lastMetrics!.llmLoadMs} ms'),
                      _infoRow('TTFT (첫 토큰)', '${_lastMetrics!.ttftMs} ms'),
                      _infoRow(
                        '생성 속도',
                        '${_lastMetrics!.tokensPerSec.toStringAsFixed(1)} tok/s (${_lastMetrics!.totalLlmMs} ms)',
                      ),
                      _infoRow(
                        'Peak RSS',
                        _formatMb(_lastMetrics!.peakRssBytes),
                      ),
                      if (_lastMetrics!.usedStaticFallback)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '폴백 안내: ${_lastMetrics!.fallbackReason ?? "정적 해설 표시"}',
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                color: context.omseoColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSideloadDialog(AppSettingsState settings) async {
    final llmCtrl = TextEditingController(text: settings.customLlmPath ?? '');
    final embCtrl =
        TextEditingController(text: settings.customEmbeddingPath ?? '');
    final tokCtrl =
        TextEditingController(text: settings.customTokenizerPath ?? '');
    final hfCtrl = TextEditingController(text: settings.hfToken ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('개발자 로컬 경로 & 토큰'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: llmCtrl,
                decoration:
                    const InputDecoration(labelText: '.litertlm 로컬 경로'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: embCtrl,
                decoration:
                    const InputDecoration(labelText: '.tflite 로컬 경로'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: tokCtrl,
                decoration: const InputDecoration(
                    labelText: 'sentencepiece.model 경로'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: hfCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'HF Token (선택)'),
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
            child: const Text('저장'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final notifier = ref.read(appSettingsProvider.notifier);
      await notifier.setCustomModelPaths(
        llmPath: llmCtrl.text,
        embeddingPath: embCtrl.text,
        tokenizerPath: tokCtrl.text,
      );
      await notifier.setHfToken(hfCtrl.text);
    }
    llmCtrl.dispose();
    embCtrl.dispose();
    tokCtrl.dispose();
    hfCtrl.dispose();
  }
}
