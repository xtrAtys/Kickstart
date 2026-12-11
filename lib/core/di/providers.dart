import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/habits/data/local/app_database.dart' hide CheckIn, Habit;
import '../../features/habits/data/repositories/drift_habit_repository.dart';
import '../../features/habits/domain/models/check_in.dart';
import '../../features/habits/domain/models/habit.dart';
import '../../features/habits/domain/repositories/habit_repository.dart';
import '../../features/habits/domain/use_cases/habit_use_cases.dart';
import '../../features/subscription/domain/feature.dart';
import '../../features/subscription/domain/subscription_repository.dart';
import '../services/notification_service.dart';

part 'providers.g.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('SharedPreferences must be overridden in main.'),
);

final firstLaunchProvider = Provider<bool>(
  (ref) =>
      !(ref.watch(sharedPreferencesProvider).getBool('onboarding_completed') ??
          false),
);

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(ref.watch(appDatabaseProvider)),
);

final watchHabitsProvider = StreamProvider<List<Habit>>((ref) async* {
  final repository = ref.watch(habitRepositoryProvider);
  await repository.seedIfEmpty();
  yield* WatchHabits(repository)();
});

final checkInsProvider = StreamProvider.family<List<CheckIn>, String>((
  ref,
  habitId,
) {
  return ref.watch(habitRepositoryProvider).watchCheckIns(habitId);
});

final allCheckInsProvider = StreamProvider<List<CheckIn>>(
  (ref) => ref.watch(habitRepositoryProvider).watchAllCheckIns(),
);

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
  (ref) => DemoSubscriptionRepository(),
);

class ProStatusController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> startTrial() async {
    await ref.read(subscriptionRepositoryProvider).startTrial();
    state = true;
  }

  Future<void> restore() async {
    await ref.read(subscriptionRepositoryProvider).restorePurchases();
    state = await ref.read(subscriptionRepositoryProvider).isPro();
  }
}

final proStatusProvider = NotifierProvider<ProStatusController, bool>(
  ProStatusController.new,
);

final featureAccessProvider = Provider.family<bool, Feature>((ref, feature) {
  return FeatureAccess.canAccess(feature, isPro: ref.watch(proStatusProvider));
});

class ThemeModeController extends Notifier<bool> {
  @override
  bool build() {
    final isPro = ref.watch(proStatusProvider);
    final prefersDark =
        ref.watch(sharedPreferencesProvider).getBool('dark_theme') ?? true;
    return !isPro || prefersDark;
  }

  Future<void> setDark(bool value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setBool('dark_theme', value);
  }
}

final darkThemeProvider = NotifierProvider<ThemeModeController, bool>(
  ThemeModeController.new,
);

class ReminderController extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool('reminders_enabled') ??
      false;

  Future<void> setEnabled(bool value) async {
    state = value;
    await ref
        .read(sharedPreferencesProvider)
        .setBool('reminders_enabled', value);
  }
}

final remindersProvider = NotifierProvider<ReminderController, bool>(
  ReminderController.new,
);

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.initialize();
  return service;
});
