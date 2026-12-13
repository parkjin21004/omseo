import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/omseo_colors.dart';
import 'core/theme/omseo_theme.dart';
import 'features/ai_engine/providers/app_providers.dart';
import 'features/ai_engine/providers/app_settings_provider.dart';
import 'features/archive/archive_screen.dart';
import 'features/collection/collection_screen.dart';
import 'features/diary/today_diary_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/settings/poc_benchmark_screen.dart';
import 'features/settings/settings_screen.dart';

/// Root OMSEO widget hosting GoRouter, Hanji/Night themes, and OS lifecycle
/// memory-release defense (`WidgetsBindingObserver`).
class OmseoApp extends ConsumerStatefulWidget {
  const OmseoApp({super.key});

  @override
  ConsumerState<OmseoApp> createState() => _OmseoAppState();
}

class _OmseoAppState extends ConsumerState<OmseoApp>
    with WidgetsBindingObserver {
  final ValueNotifier<int> _routerRefresh = ValueNotifier<int>(0);
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _router = GoRouter(
      initialLocation: '/today',
      refreshListenable: _routerRefresh,
      redirect: (context, state) {
        final onboarded = ref.read(appSettingsProvider).hasCompletedOnboarding;
        final atOnboarding = state.matchedLocation == '/onboarding';
        if (!onboarded && !atOnboarding) {
          return '/onboarding';
        }
        if (onboarded && atOnboarding) {
          return '/today';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/poc-lab',
          builder: (context, state) => const PocBenchmarkScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return _OmseoShellScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/today',
                  builder: (context, state) => const TodayDiaryScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/archive',
                  builder: (context, state) => const ArchiveScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/collection',
                  builder: (context, state) => const CollectionScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      unawaited(ref.read(aiOrchestratorProvider).unloadAllModels());
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      appSettingsProvider.select((s) => s.hasCompletedOnboarding),
      (_, __) => _routerRefresh.value++,
    );
    final themeMode = ref.watch(
      appSettingsProvider.select((s) => s.themeMode),
    );

    return MaterialApp.router(
      title: '옴서 (OMSEO)',
      debugShowCheckedModeBanner: false,
      theme: OmseoTheme.light,
      darkTheme: OmseoTheme.dark,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}

class _OmseoShellScaffold extends StatelessWidget {
  const _OmseoShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<OmseoPalette>() ??
        OmseoPalette.hanji;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: palette.divider, width: 0.8),
          ),
        ),
        child: NavigationBar(
          height: 60,
          backgroundColor: palette.background,
          indicatorColor: Colors.transparent,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.edit_note_outlined, size: 22),
              selectedIcon: Icon(Icons.edit_note_rounded, size: 22),
              label: '기록',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined, size: 19),
              selectedIcon: Icon(Icons.calendar_today_rounded, size: 19),
              label: '보관함',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined, size: 20),
              selectedIcon: Icon(Icons.grid_view_rounded, size: 20),
              label: '서고',
            ),
          ],
        ),
      ),
    );
  }
}
