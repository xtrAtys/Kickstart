import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/primary_button.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _yearly = true;
  bool _loading = false;

  Future<void> _startTrial() async {
    setState(() => _loading = true);
    await ref.read(proStatusProvider.notifier).startTrial();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(AppStrings.purchaseSuccess)));
    context.pop();
  }

  Future<void> _restore() async {
    setState(() => _loading = true);
    await ref.read(proStatusProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.restoreDone)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(LucideIcons.x),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                LucideIcons.sparkles,
                color: colors.primary,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.paywallTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.proValue,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _PlanCard(
                    title: AppStrings.freePlan,
                    features: AppStrings.planFreeFeatures,
                    accent: colors.textMuted,
                    colors: colors,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _PlanCard(
                    title: AppStrings.proPlan,
                    features: AppStrings.planProFeatures,
                    accent: colors.primary,
                    colors: colors,
                    highlighted: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(AppStrings.monthly)),
                ButtonSegment(value: true, label: Text(AppStrings.yearly)),
              ],
              selected: {_yearly},
              onSelectionChanged: (value) =>
                  setState(() => _yearly = value.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 13),
            AppCard(
              padding: const EdgeInsets.all(16),
              color: colors.surfaceRaised,
              child: Row(
                children: [
                  Icon(LucideIcons.badgePercent, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _yearly
                              ? AppStrings.yearlyPrice
                              : AppStrings.monthlyPrice,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          AppStrings.trialDescription,
                          style: TextStyle(color: colors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: _loading ? AppStrings.saving : AppStrings.startTrial,
              onPressed: _loading ? null : _startTrial,
              icon: LucideIcons.arrowRight,
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                AppStrings.trial,
                style: TextStyle(color: colors.textMuted),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loading ? null : _restore,
              child: Text(AppStrings.restore),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.features,
    required this.accent,
    required this.colors,
    this.highlighted = false,
  });

  final String title;
  final String features;
  final Color accent;
  final AppColors colors;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: highlighted ? colors.surfaceRaised : colors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: highlighted ? accent : colors.outline,
        width: highlighted ? 1.5 : 1,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: accent),
        ),
        const SizedBox(height: 13),
        for (final feature in features.split('\n'))
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  highlighted ? LucideIcons.check : LucideIcons.dot,
                  size: 16,
                  color: accent,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    feature,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
