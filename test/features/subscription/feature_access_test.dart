import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/features/subscription/domain/feature.dart';

void main() {
  group('FeatureAccess', () {
    test('free plan supports up to five habits', () {
      expect(FeatureAccess.canCreateHabit(isPro: false, count: 4), isTrue);
      expect(FeatureAccess.canCreateHabit(isPro: false, count: 5), isFalse);
    });

    test('pro unlocks premium capabilities and unlimited habits', () {
      expect(
        FeatureAccess.canAccess(Feature.advancedAnalytics, isPro: true),
        isTrue,
      );
      expect(FeatureAccess.canCreateHabit(isPro: true, count: 100), isTrue);
    });
  });
}
