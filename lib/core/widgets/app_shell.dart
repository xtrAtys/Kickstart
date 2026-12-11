import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final labels = [
      AppStrings.today,
      AppStrings.habits,
      AppStrings.stats,
      AppStrings.profile,
    ];
    final icons = [
      LucideIcons.sun,
      LucideIcons.checkSquare,
      LucideIcons.chartNoAxesColumnIncreasing,
      LucideIcons.userRound,
    ];
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withValues(alpha: 0.13),
        destinations: [
          for (var index = 0; index < labels.length; index++)
            NavigationDestination(
              icon: Icon(icons[index]),
              selectedIcon: Icon(icons[index], color: colors.primary),
              label: labels[index],
            ),
        ],
      ),
    );
  }
}
