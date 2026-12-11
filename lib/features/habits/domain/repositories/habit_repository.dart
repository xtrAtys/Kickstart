import '../models/check_in.dart';
import '../models/habit.dart';

abstract interface class HabitRepository {
  Stream<List<Habit>> watchHabits();
  Stream<List<CheckIn>> watchCheckIns(String habitId);
  Stream<List<CheckIn>> watchAllCheckIns();
  Future<void> saveHabit(Habit habit);
  Future<void> archiveHabit(String id, {required bool archived});
  Future<void> toggleCheckIn(Habit habit, DateTime date);
  Future<void> seedIfEmpty();
}
