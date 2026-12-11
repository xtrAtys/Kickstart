enum Feature {
  unlimitedHabits,
  advancedAnalytics,
  themes,
  export,
  correlations,
}

abstract final class FeatureAccess {
  static const freeHabitLimit = 5;

  // Все ограничения тарифа проверяются через одну таблицу доступа.
  static bool canAccess(Feature feature, {required bool isPro}) {
    if (isPro) return true;
    return switch (feature) {
      Feature.unlimitedHabits => false,
      Feature.advancedAnalytics ||
      Feature.themes ||
      Feature.export ||
      Feature.correlations => false,
    };
  }

  static bool canCreateHabit({required bool isPro, required int count}) =>
      isPro || count < freeHabitLimit;
}
