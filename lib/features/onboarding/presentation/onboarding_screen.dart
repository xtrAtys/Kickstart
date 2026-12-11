import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../habits/domain/models/habit.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  final _goals = <String>{AppStrings.goalHealth, AppStrings.goalFocus};
  final _starters = <String>{
    AppStrings.starterWalk,
    AppStrings.starterRead,
    AppStrings.starterWater,
  };
  int _page = 0;
  bool _saving = false;

  final _starterData = const {
    AppStrings.starterWalk: (AppStrings.starterWalkTitle, '🚶', 5),
    AppStrings.starterRead: (AppStrings.starterReadTitle, '📚', 7),
    AppStrings.starterWater: (AppStrings.starterWaterTitle, '💧', 7),
  };

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final repository = ref.read(habitRepositoryProvider);
    for (final starter in _starters) {
      final data = _starterData[starter]!;
      await repository.saveHabit(
        Habit(
          id: const Uuid().v4(),
          title: data.$1,
          emoji: data.$2,
          targetPerWeek: data.$3,
          createdAt: DateTime.now(),
        ),
      );
    }
    await ref
        .read(sharedPreferencesProvider)
        .setBool('onboarding_completed', true);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList('selected_goals', _goals.toList());
    if (mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    AppStrings.appName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      _starters.clear();
                      await _finish();
                    },
                    child: Text(AppStrings.skip),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    _IntroPage(
                      icon: LucideIcons.sparkles,
                      title: AppStrings.onboardingSlideOneTitle,
                      body: AppStrings.onboardingSlideOneBody,
                      colors: colors,
                    ),
                    _ChoicePage(
                      title: AppStrings.chooseGoals,
                      body: AppStrings.onboardingSlideTwoBody,
                      options: [
                        AppStrings.goalHealth,
                        AppStrings.goalFocus,
                        AppStrings.goalCalm,
                        AppStrings.goalGrowth,
                      ],
                      selected: _goals,
                      onToggle: (value) => setState(() {
                        _goals.contains(value)
                            ? _goals.remove(value)
                            : _goals.add(value);
                      }),
                      colors: colors,
                    ),
                    _ChoicePage(
                      title: AppStrings.starterHabits,
                      body: AppStrings.onboardingSlideThreeBody,
                      options: [
                        AppStrings.starterWalk,
                        AppStrings.starterRead,
                        AppStrings.starterWater,
                      ],
                      selected: _starters,
                      onToggle: (value) => setState(() {
                        _starters.contains(value)
                            ? _starters.remove(value)
                            : _starters.add(value);
                      }),
                      colors: colors,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == index ? 24 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: _page == index ? colors.primary : colors.outline,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: _page == 2
                    ? AppStrings.startLabel
                    : AppStrings.continueLabel,
                onPressed: _saving
                    ? null
                    : () {
                        if (_page == 2) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.icon,
    required this.title,
    required this.body,
    required this.colors,
  });

  final IconData icon;
  final String title;
  final String body;
  final AppColors colors;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(42),
          ),
          child: Icon(icon, size: 62, color: colors.primary),
        ),
        const SizedBox(height: 32),
        Text(
          AppStrings.onboardingTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 14),
        Text(
          body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: colors.textMuted),
        ),
      ],
    ),
  );
}

class _ChoicePage extends StatelessWidget {
  const _ChoicePage({
    required this.title,
    required this.body,
    required this.options,
    required this.selected,
    required this.onToggle,
    required this.colors,
  });

  final String title;
  final String body;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final AppColors colors;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineLarge),
      const SizedBox(height: 12),
      Text(
        body,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: colors.textMuted),
      ),
      const SizedBox(height: 28),
      for (final (index, option) in options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: CheckboxListTile(
              value: selected.contains(option),
              onChanged: (_) => onToggle(option),
              title: Text(option),
              activeColor: colors.primary,
              checkColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              secondary: Icon(
                index == 0 ? LucideIcons.heart : LucideIcons.circle,
                color: selected.contains(option)
                    ? colors.primary
                    : colors.textMuted,
              ),
            ),
          ),
        ),
    ],
  );
}
