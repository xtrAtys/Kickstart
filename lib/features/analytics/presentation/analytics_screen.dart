import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../features/subscription/domain/feature.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  bool _monthly = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final habits = ref.watch(watchHabitsProvider).asData?.value ?? [];
    final checkIns = ref.watch(allCheckInsProvider).asData?.value ?? [];
    final today = DateTime.now();
    final periodDays = _monthly ? 30 : 7;
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: periodDays - 1));
    final relevant = checkIns
        .where(
          (item) =>
              !item.date.isBefore(start) &&
              item.date.isBefore(
                DateTime(today.year, today.month, today.day + 1),
              ),
        )
        .toList();
    final access = ref.watch(featureAccessProvider(Feature.advancedAnalytics));
    final dailyCounts = List<int>.generate(_monthly ? 5 : 7, (index) {
      final bucketLength = _monthly ? 7 : 1;
      final bucketStart = start.add(Duration(days: index * bucketLength));
      final bucketEnd = bucketStart.add(Duration(days: bucketLength));
      return relevant
          .where(
            (item) =>
                !item.date.isBefore(bucketStart) &&
                item.date.isBefore(bucketEnd),
          )
          .map(
            (item) =>
                '${item.habitId}:${item.date.year}-${item.date.month}-${item.date.day}',
          )
          .toSet()
          .length;
    });
    final maxY =
        (dailyCounts.isEmpty ? 1 : dailyCounts.reduce((a, b) => a > b ? a : b))
            .clamp(1, habits.isNotEmpty ? habits.length : 5)
            .toDouble();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          Text(
            AppStrings.analytics,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.todayProgress,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 20),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(AppStrings.week)),
              ButtonSegment(value: true, label: Text(AppStrings.month)),
            ],
            selected: {_monthly},
            onSelectionChanged: (value) =>
                setState(() => _monthly = value.first),
            showSelectedIcon: false,
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _monthly ? AppStrings.periodMonth : AppStrings.periodWeek,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 190,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      minY: 0,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY <= 1
                            ? 1
                            : (maxY / 3).ceilToDouble(),
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: colors.outline.withValues(alpha: 0.45),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) => SideTitleWidget(
                              meta: meta,
                              child: Text(
                                _monthly
                                    ? '${value.toInt() + 1} ${AppStrings.weekShort}'
                                    : AppStrings.weekdayInitials[value
                                          .toInt()
                                          .clamp(0, 6)],
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: colors.textMuted),
                              ),
                            ),
                          ),
                        ),
                      ),
                      barGroups: [
                        for (final (index, count) in dailyCounts.indexed)
                          BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: count == 0 ? 0.08 : count.toDouble(),
                                color: index == dailyCounts.length - 1
                                    ? colors.primary
                                    : colors.secondary,
                                width: _monthly ? 24 : 20,
                                borderRadius: BorderRadius.circular(7),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
                                  color: colors.surfaceRaised,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 320),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${relevant.length} ${AppStrings.totalCompletions.toLowerCase()}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: LucideIcons.checkCheck,
                  value: '${relevant.length}',
                  label: AppStrings.totalCompletions,
                  color: colors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: LucideIcons.target,
                  value: habits.isEmpty
                      ? '0%'
                      : '${(relevant.length / (habits.length * periodDays) * 100).round()}%',
                  label: AppStrings.avgCompletion,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: access ? null : () => context.push('/paywall'),
            child: AppCard(
              color: colors.secondary.withValues(alpha: 0.12),
              child: Row(
                children: [
                  Icon(LucideIcons.sparkles, color: colors.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.correlations,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          access
                              ? AppStrings.correlationsBody
                              : AppStrings.premiumOnly,
                          style: TextStyle(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (!access)
                    Icon(
                      LucideIcons.lockKeyhole,
                      color: colors.secondary,
                      size: 18,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 15),
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).extension<AppColors>()!.textMuted,
          ),
        ),
      ],
    ),
  );
}
