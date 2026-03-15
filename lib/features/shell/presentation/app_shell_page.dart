import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:upflow_1/core/l10n/l10n.dart';
import 'package:upflow_1/core/routing/app_routes.dart';
import 'package:upflow_1/features/player/presentation/mini_player_bar.dart';

class AppShellPage extends ConsumerWidget {
  const AppShellPage({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  int _indexFromLocation() {
    if (location.startsWith(AppRoutePaths.tabsSleep)) return 1;
    if (location.startsWith(AppRoutePaths.tabsMind)) return 2;
    if (location.startsWith(AppRoutePaths.tabsPrograms)) return 3;
    if (location.startsWith(AppRoutePaths.tabsProfile)) return 4;
    return 0;
  }

  void _goToIndex(BuildContext context, int index) {
    switch (index) {
      case 1:
        context.go(AppRoutePaths.tabsSleep);
        return;
      case 2:
        context.go(AppRoutePaths.tabsMind);
        return;
      case 3:
        context.go(AppRoutePaths.tabsPrograms);
        return;
      case 4:
        context.go(AppRoutePaths.tabsProfile);
        return;
      case 0:
      default:
        context.go(AppRoutePaths.tabsHome);
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = _indexFromLocation();
    final cs = Theme.of(context).colorScheme;

    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayerBar(bottomPadding: 0),
                  Container(
                    decoration: BoxDecoration(
                      color: cs.surface,
                      border: Border(
                          top: BorderSide(
                              color: cs.outlineVariant.withValues(alpha: 0.25), width: 1)),
                    ),
                    child: NavigationBar(
                      selectedIndex: index,
                      onDestinationSelected: (i) => _goToIndex(context, i),
                      indicatorColor: cs.primaryContainer,
                      destinations: [
                        NavigationDestination(
                            icon: Icon(Icons.home_rounded, color: cs.onSurfaceVariant),
                            selectedIcon: Icon(Icons.home_rounded, color: cs.primary),
                            label: l10n.tabHome),
                        NavigationDestination(
                            icon: Icon(Icons.nights_stay_rounded, color: cs.onSurfaceVariant),
                            selectedIcon: Icon(Icons.nights_stay_rounded, color: cs.primary),
                            label: l10n.tabSleep),
                        NavigationDestination(
                            icon: Icon(Icons.self_improvement_rounded, color: cs.onSurfaceVariant),
                            selectedIcon: Icon(Icons.self_improvement_rounded, color: cs.primary),
                            label: l10n.tabMind),
                        NavigationDestination(
                            icon: Icon(Icons.auto_awesome_rounded, color: cs.onSurfaceVariant),
                            selectedIcon: Icon(Icons.auto_awesome_rounded, color: cs.primary),
                            label: l10n.tabPrograms),
                        NavigationDestination(
                            icon: Icon(Icons.person_rounded, color: cs.onSurfaceVariant),
                            selectedIcon: Icon(Icons.person_rounded, color: cs.primary),
                            label: l10n.tabProfile),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
