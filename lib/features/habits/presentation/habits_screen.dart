import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../features/subscription/domain/feature.dart';
import '../domain/models/habit.dart';
import 'widgets/habit_tile.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  bool _showArchived = false;

  Future<void> _openEditor({Habit? habit}) async {
    final habits = ref.read(watchHabitsProvider).asData?.value ?? [];
    final activeCount = habits.where((item) => !item.isArchived).length;
    final isPro = ref.read(proStatusProvider);
    if (habit == null &&
        !FeatureAccess.canCreateHabit(isPro: isPro, count: activeCount)) {
      await context.push('/paywall');
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).extension<AppColors>()!.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _HabitEditor(habit: habit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final habitsAsync = ref.watch(watchHabitsProvider);
    final allHabits = habitsAsync.asData?.value ?? [];
    final shown = allHabits
        .where((habit) => habit.isArchived == _showArchived)
        .toList(growable: false);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.allHabits,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                    IconButton.filled(
                      onPressed: () => _openEditor(),
                      icon: const Icon(LucideIcons.plus),
                      style: IconButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: Theme.of(context)
                            .colorScheme
                            .onPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(AppStrings.activeHabits),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(AppStrings.archivedHabits),
                    ),
                  ],
                  selected: {_showArchived},
                  onSelectionChanged: (values) =>
                      setState(() => _showArchived = values.first),
                  showSelectedIcon: false,
                ),
                const SizedBox(height: 20),
                if (habitsAsync.hasError)
                  ErrorCard(onRetry: () => ref.invalidate(watchHabitsProvider))
                else if (habitsAsync.isLoading && allHabits.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (shown.isEmpty)
                  _EmptyList(
                    colors: colors,
                    onAdd: _showArchived ? null : () => _openEditor(),
                  )
                else
                  for (final habit in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          HabitTile(habit: habit),
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerRight,
                            child: PopupMenuButton<String>(
                              onSelected: (action) async {
                                if (action == 'edit') {
                                  await _openEditor(habit: habit);
                                } else {
                                  await ref
                                      .read(habitRepositoryProvider)
                                      .archiveHabit(
                                        habit.id,
                                        archived: !_showArchived,
                                      );
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text(AppStrings.editHabit),
                                ),
                                PopupMenuItem(
                                  value: 'archive',
                                  child: Text(
                                    _showArchived
                                        ? AppStrings.activeHabits
                                        : AppStrings.archive,
                                  ),
                                ),
                              ],
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                child: Text(
                                  AppStrings.editHabit,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: colors.textMuted),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList({required this.colors, required this.onAdd});
  final AppColors colors;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        Icon(LucideIcons.leaf, size: 36, color: colors.primary),
        const SizedBox(height: 14),
        Text(
          AppStrings.noHabits,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.noHabitsBody,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.textMuted),
        ),
        if (onAdd != null) ...[
          const SizedBox(height: 18),
          PrimaryButton(label: AppStrings.homeEmptyAction, onPressed: onAdd),
        ],
      ],
    ),
  );
}

class _HabitEditor extends ConsumerStatefulWidget {
  const _HabitEditor({this.habit});
  final Habit? habit;

  @override
  ConsumerState<_HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends ConsumerState<_HabitEditor> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _emoji;
  late String _schedule;
  late int _target;
  late Set<int> _days;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _title = TextEditingController(text: habit?.title ?? '');
    _description = TextEditingController(text: habit?.description ?? '');
    _emoji = TextEditingController(text: habit?.emoji ?? '✨');
    _target = habit?.targetPerWeek ?? 7;
    _days = habit?.days.toSet() ?? {};
    _schedule = habit == null || habit.days.isEmpty
        ? (habit?.targetPerWeek == 7 ? 'daily' : 'count')
        : 'days';
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _emoji.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving || (_schedule == 'days' && _days.isEmpty)) {
      return;
    }
    setState(() => _saving = true);
    final habit = widget.habit;
    final newHabit = Habit(
      id: habit?.id ?? const Uuid().v4(),
      title: title,
      emoji: _emoji.text.trim().isEmpty ? '✨' : _emoji.text.trim(),
      description: _description.text.trim(),
      targetPerWeek: _schedule == 'daily'
          ? 7
          : _schedule == 'days'
          ? _days.length
          : _target,
      days: _schedule == 'days' ? (_days.toList()..sort()) : const [],
      createdAt: habit?.createdAt ?? DateTime.now(),
      isArchived: habit?.isArchived ?? false,
      reminderTime: habit?.reminderTime,
    );
    await ref.read(habitRepositoryProvider).saveHabit(newHabit);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        16,
        22,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outline,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              widget.habit == null ? AppStrings.addHabit : AppStrings.editHabit,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                SizedBox(
                  width: 76,
                  child: TextField(
                    controller: _emoji,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: AppStrings.emojiLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _title,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: AppStrings.habitName,
                      hintText: AppStrings.habitNameHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _description,
              decoration: InputDecoration(
                labelText: AppStrings.descriptionLabel,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppStrings.targetLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'daily',
                  label: Text(AppStrings.dailySchedule),
                ),
                ButtonSegment(
                  value: 'days',
                  label: Text(AppStrings.weekdaysSchedule),
                ),
                ButtonSegment(
                  value: 'count',
                  label: Text(AppStrings.customSchedule),
                ),
              ],
              selected: {_schedule},
              onSelectionChanged: (values) =>
                  setState(() => _schedule = values.first),
              showSelectedIcon: false,
            ),
            if (_schedule == 'days') ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(AppStrings.weekdayInitials[day - 1]),
                      selected: _days.contains(day),
                      onSelected: (selected) => setState(() {
                        selected ? _days.add(day) : _days.remove(day);
                      }),
                      selectedColor: colors.primary.withValues(alpha: 0.25),
                    ),
                ],
              ),
            ],
            if (_schedule == 'count') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _target.clamp(1, 7),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: [
                  for (var value = 1; value <= 7; value++)
                    DropdownMenuItem(
                      value: value,
                      child: Text('$value ${AppStrings.weeklyGoal}'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _target = value);
                },
              ),
            ],
            const SizedBox(height: 22),
            PrimaryButton(
              label: _saving ? AppStrings.saving : AppStrings.save,
              onPressed: _saving || (_schedule == 'days' && _days.isEmpty)
                  ? null
                  : _save,
            ),
          ],
        ),
      ),
    );
  }
}
