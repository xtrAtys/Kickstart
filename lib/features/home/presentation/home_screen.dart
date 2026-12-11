import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_card.dart';
import '../../habits/presentation/widgets/habit_tile.dart';
import 'widgets/progress_ring.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 18) return AppStrings.greetingAfternoon;
    return AppStrings.greetingEvening;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final habits = ref.watch(watchHabitsProvider);
    final checkInsAsync = ref.watch(allCheckInsProvider);
    final checkIns = checkInsAsync.asData?.value ?? [];
    final activeHabits =
        habits.asData?.value.where((habit) => !habit.isArchived).toList() ?? [];
    final activeIds = activeHabits.map((habit) => habit.id).toSet();
    final todayKey = DateTime.now();
    final completed = checkIns
        .where(
          (checkIn) =>
              checkIn.date.year == todayKey.year &&
              checkIn.date.month == todayKey.month &&
              checkIn.date.day == todayKey.day,
        )
        .where((checkIn) => activeIds.contains(checkIn.habitId))
        .map((checkIn) => checkIn.habitId)
        .toSet()
        .length;
    final progress = activeHabits.isEmpty
        ? 0.0
        : completed / activeHabits.length;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.textMuted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.yourDay,
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.go('/profile'),
                      icon: const Icon(LucideIcons.settings2),
                    ),
                  ],
                ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
                const SizedBox(height: 22),
                AppCard(
                  color: colors.surfaceRaised,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.todayProgress,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$completed ${AppStrings.done} ${AppStrings.outOf} '
                              '${activeHabits.length}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.textMuted),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Icon(
                                  LucideIcons.sparkles,
                                  color: colors.primary,
                                  size: 17,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  AppStrings.habitsDoneToday,
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(color: colors.textMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ProgressRing(
                        progress: progress.clamp(0, 1),
                        completed: completed,
                        total: activeHabits.length,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 90.ms, duration: 350.ms),
                if (checkInsAsync.hasError) ...[
                  const SizedBox(height: 10),
                  ErrorCard(onRetry: () => ref.invalidate(allCheckInsProvider)),
                ],
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.today,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/habits'),
                      child: Text(AppStrings.seeAll),
                    ),
                  ],
                ),
                if (habits.hasError)
                  ErrorCard(onRetry: () => ref.invalidate(watchHabitsProvider))
                else if (habits.isLoading && activeHabits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (activeHabits.isEmpty)
                  _EmptyHabits(colors: colors)
                else
                  for (final (index, habit) in activeHabits.indexed)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: index == activeHabits.length - 1 ? 0 : 11,
                      ),
                      child: HabitTile(habit: habit)
                          .animate()
                          .fadeIn(delay: (index * 45).ms, duration: 250.ms)
                          .slideY(begin: 0.05),
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        Icon(LucideIcons.leaf, size: 34, color: colors.primary),
        const SizedBox(height: 12),
        Text(
          AppStrings.noHabits,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.noHabitsBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => context.go('/habits'),
          child: Text(AppStrings.homeEmptyAction),
        ),
      ],
    ),
  );
}
