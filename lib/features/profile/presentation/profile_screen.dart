import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/di/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final isDark = ref.watch(darkThemeProvider);
    final reminders = ref.watch(remindersProvider);
    final isPro = ref.watch(proStatusProvider);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
        children: [
          Text(
            AppStrings.profileSettings,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 22),
          AppCard(
            color: colors.primary.withValues(alpha: 0.1),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(LucideIcons.userRound, color: colors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.greetingName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPro
                            ? AppStrings.proDescription
                            : AppStrings.freeDescription,
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
                if (isPro)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      AppStrings.premiumBadge,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Text(
            AppStrings.appearance,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: isDark,
              onChanged: (value) {
                if (value) {
                  ref.read(darkThemeProvider.notifier).setDark(true);
                } else if (isPro) {
                  ref.read(darkThemeProvider.notifier).setDark(false);
                } else {
                  context.push('/paywall');
                }
              },
              secondary: Icon(
                isDark ? LucideIcons.moon : LucideIcons.sun,
                color: colors.primary,
              ),
              title: Text(AppStrings.darkTheme),
              subtitle: Text(AppStrings.appearanceDescription),
              activeTrackColor: colors.primary,
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: reminders,
              onChanged: (value) async {
                if (value) {
                  final granted = await ref
                      .read(notificationServiceProvider)
                      .requestPermission();
                  if (!granted) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            AppStrings.notificationsPermissionDenied,
                          ),
                        ),
                      );
                    }
                    return;
                  }
                }
                await ref.read(remindersProvider.notifier).setEnabled(value);
              },
              secondary: Icon(LucideIcons.bell, color: colors.secondary),
              title: Text(AppStrings.reminders),
              subtitle: Text(AppStrings.reminderDescription),
              activeTrackColor: colors.primary,
            ),
          ),
          const SizedBox(height: 26),
          Text(
            AppStrings.subscription,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.sparkles, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isPro ? AppStrings.premium : AppStrings.freePlan,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      isPro ? AppStrings.proPlan : AppStrings.freePlan,
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isPro
                      ? AppStrings.proDescription
                      : AppStrings.freeDescription,
                  style: TextStyle(color: colors.textMuted),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/paywall'),
                    child: Text(
                      isPro ? AppStrings.subscription : AppStrings.upgrade,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(LucideIcons.download, color: colors.textMuted),
              title: Text(AppStrings.exportData),
              subtitle: Text(AppStrings.exportDescription),
              trailing: isPro
                  ? Icon(LucideIcons.chevronRight, color: colors.textMuted)
                  : Icon(
                      LucideIcons.lockKeyhole,
                      color: colors.secondary,
                      size: 18,
                    ),
              onTap: () {
                if (isPro) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(AppStrings.exportReady)),
                  );
                } else {
                  context.push('/paywall');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
