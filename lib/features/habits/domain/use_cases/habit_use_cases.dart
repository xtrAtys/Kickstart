import '../models/habit.dart';
import '../repositories/habit_repository.dart';

class WatchHabits {
  const WatchHabits(this._repository);
  final HabitRepository _repository;
  Stream<List<Habit>> call() => _repository.watchHabits();
}

class SaveHabit {
  const SaveHabit(this._repository);
  final HabitRepository _repository;
  Future<void> call(Habit habit) => _repository.saveHabit(habit);
}

class CheckInHabit {
  const CheckInHabit(this._repository);
  final HabitRepository _repository;
  Future<void> call(Habit habit, DateTime date) =>
      _repository.toggleCheckIn(habit, date);
}
