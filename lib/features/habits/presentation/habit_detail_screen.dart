import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_card.dart';
import '../domain/models/habit.dart';
import '../domain/streak_calculator.dart';

class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({required this.habitId, super.key});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final habitsAsync = ref.watch(watchHabitsProvider);
    final habits = habitsAsync.asData?.value ?? [];
    final Habit? habit = habits.where((item) => item.id == habitId).firstOrNull;
    final checkInsAsync = ref.watch(checkInsProvider(habitId));
    final checkIns = checkInsAsync.asData?.value ?? [];
    if (habitsAsync.hasError || checkInsAsync.hasError) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: ErrorCard(
            onRetry: () {
              ref.invalidate(watchHabitsProvider);
              ref.invalidate(checkInsProvider(habitId));
            },
          ),
        ),
      );
    }
    if (habit == null) {
      return Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: Center(child: CircularProgressIndicator(color: colors.primary)),
      );
    }

    final streak = calculateStreak(checkIns.map((item) => item.date));
    final completion = calculateCompletionRate(
      checkInDates: checkIns.map((item) => item.date),
      createdAt: habit.createdAt,
    );
    final checkInDays = checkIns.map((item) => dateKey(item.date)).toSet();
    final today = DateTime.now();
    final currentWeek = dateOnly(today)
        .subtract(Duration(days: today.weekday - 1));
    final start = currentWeek.subtract(const Duration(days: 77));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(LucideIcons.arrowLeft),
        ),
        title: Text(AppStrings.habitDetail),
        actions: [
          IconButton(
            onPressed: () => ref
                .read(habitRepositoryProvider)
                .archiveHabit(habit.id, archived: !habit.isArchived),
            icon: Icon(
              habit.isArchived
                  ? LucideIcons.archiveRestore
                  : LucideIcons.archive,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceRaised,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (habit.description.isNotEmpty)
                        Text(
                          habit.description,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.textMuted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: LucideIcons.flame,
                    value: '$streak',
                    label: AppStrings.currentStreak,
                    accent: colors.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    icon: LucideIcons.trendingUp,
                    value: '${(completion * 100).round()}%',
                    label: AppStrings.completion,
                    accent: colors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.heatmap12Weeks,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 84,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 12,
                          crossAxisSpacing: 5,
                          mainAxisSpacing: 5,
                        ),
                    itemBuilder: (context, index) {
                      final week = index % 12;
                      final weekday = index ~/ 12;
                      final date = start.add(
                        Duration(days: week * 7 + weekday),
                      );
                      final filled = checkInDays.contains(dateKey(date));
                      return Tooltip(
                        message: '${date.day}.${date.month}.${date.year}',
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: date.isAfter(dateOnly(today))
                                  ? colors.background
                                  : filled
                                  ? colors.primary
                                  : colors.surfaceRaised,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(LucideIcons.flame, size: 15, color: colors.warning),
                      const SizedBox(width: 6),
                      Text(
                        '${checkIns.length} ${AppStrings.completedLabel.toLowerCase()}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppStrings.history,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (checkIns.isEmpty)
              AppCard(
                child: Column(
                  children: [
                    Icon(
                      LucideIcons.calendarDays,
                      color: colors.textMuted,
                      size: 28,
                    ),
                    const SizedBox(height: 10),
                    Text(AppStrings.noHistory),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.noHistoryBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textMuted),
                    ),
                  ],
                ),
              )
            else
              for (final checkIn in checkIns.take(12))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.circleCheck,
                          color: colors.success,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${checkIn.date.day.toString().padLeft(2, '0')}.'
                          '${checkIn.date.month.toString().padLeft(2, '0')}.'
                          '${checkIn.date.year}',
                        ),
                        const Spacer(),
                        Text(
                          AppStrings.completedLabel,
                          style: TextStyle(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: accent),
        const SizedBox(height: 16),
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
        ),
      ],
    ),
  );
}
