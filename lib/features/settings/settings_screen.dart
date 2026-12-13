import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Placeholder view replaced with full Settings & Model Manager in Branch 5.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.push('/poc-lab'),
          child: const Text('LiteRT PoC 랩 열기'),
        ),
      ),
    );
  }
}
