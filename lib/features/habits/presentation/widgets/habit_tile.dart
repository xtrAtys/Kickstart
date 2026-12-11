import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/models/habit.dart';
import '../../domain/streak_calculator.dart';

class HabitTile extends ConsumerWidget {
  const HabitTile({required this.habit, super.key});

  final Habit habit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final checkIns = ref.watch(checkInsProvider(habit.id)).asData?.value ?? [];
    final today = dateKey(DateTime.now());
    final checked = checkIns.any((item) => dateKey(item.date) == today);
    final streak = calculateStreak(checkIns.map((item) => item.date));
    return PressScale(
      onTap: () => context.push('/habit/${habit.id}'),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surfaceRaised,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.flame, size: 14, color: colors.warning),
                      const SizedBox(width: 4),
                      Text(
                        '$streak ${AppStrings.streak}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () async {
                final wasChecked = checked;
                await ref
                    .read(habitRepositoryProvider)
                    .toggleCheckIn(habit, DateTime.now());
                if (!wasChecked && ref.read(remindersProvider)) {
                  await ref
                      .read(notificationServiceProvider)
                      .showCheckIn(habit.title);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: checked ? colors.primary : colors.surfaceRaised,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: checked ? colors.primary : colors.outline,
                    width: 1.3,
                  ),
                ),
                child:
                    Icon(
                          checked ? LucideIcons.check : LucideIcons.plus,
                          size: 20,
                          color: checked
                              ? Theme.of(context).colorScheme.onPrimary
                              : colors.textMuted,
                        )
                        .animate(target: checked ? 1 : 0)
                        .scale(
                          begin: const Offset(0.65, 0.65),
                          duration: 180.ms,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
