import 'package:flutter_test/flutter_test.dart';
import 'package:habit_flow/features/habits/domain/streak_calculator.dart';

void main() {
  group('calculateStreak', () {
    final today = DateTime(2026, 12, 11);

    test('counts consecutive days including today', () {
      expect(
        calculateStreak([
          DateTime(2026, 12, 9),
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 11, 19),
        ], today: today),
        3,
      );
    });

    test('keeps yesterday streak when today is not checked in yet', () {
      expect(
        calculateStreak([
          DateTime(2026, 12, 9),
          DateTime(2026, 12, 10),
        ], today: today),
        2,
      );
    });

    test('breaks a streak after a missed day', () {
      expect(
        calculateStreak([
          DateTime(2026, 12, 8),
          DateTime(2026, 12, 10),
        ], today: today),
        1,
      );
    });
  });
}
