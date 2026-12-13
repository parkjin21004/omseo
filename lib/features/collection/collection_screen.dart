import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Placeholder view replaced with full Compendium + 108 Mala Beads in Branch 5.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('경전 서고'),
        actions: [
          IconButton(
            tooltip: '설정',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: const Center(
        child: Text('경전 서고와 108 염주는 다음 단계에서 채워집니다.'),
      ),
    );
  }
}
