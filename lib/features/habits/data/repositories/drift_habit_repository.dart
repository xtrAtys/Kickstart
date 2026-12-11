import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/models/check_in.dart';
import '../../domain/models/habit.dart';
import '../../domain/repositories/habit_repository.dart';
import '../../domain/streak_calculator.dart';
import '../local/app_database.dart' as db;

class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository(this._database);

  final db.AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Stream<List<Habit>> watchHabits() => _database
      .select(_database.habits)
      .watch()
      .map((rows) => rows.map(_toHabit).toList(growable: false));

  @override
  Stream<List<CheckIn>> watchCheckIns(String habitId) =>
      (_database.select(_database.checkIns)
            ..where((row) => row.habitId.equals(habitId))
            ..orderBy([(row) => drift.OrderingTerm.desc(row.date)]))
          .watch()
          .map((rows) => rows.map(_toCheckIn).toList(growable: false));

  @override
  Stream<List<CheckIn>> watchAllCheckIns() => _database
      .select(_database.checkIns)
      .watch()
      .map((rows) => rows.map(_toCheckIn).toList(growable: false));

  @override
  Future<void> saveHabit(Habit habit) => _database.putHabit(
    db.HabitsCompanion(
      id: drift.Value(habit.id),
      title: drift.Value(habit.title.trim()),
      emoji: drift.Value(habit.emoji),
      description: drift.Value(habit.description),
      targetPerWeek: drift.Value(habit.targetPerWeek),
      days: drift.Value(_database.encodeDays(habit.days)),
      createdAt: drift.Value(habit.createdAt),
      isArchived: drift.Value(habit.isArchived),
      reminderTime: drift.Value(habit.reminderTime),
    ),
  );

  @override
  Future<void> archiveHabit(String id, {required bool archived}) =>
      _database.setArchived(id, archived);

  @override
  Future<void> toggleCheckIn(Habit habit, DateTime date) async {
    final normalizedDate = dateOnly(date);
    final matching =
        await (_database.select(_database.checkIns)..where(
              (row) =>
                  row.habitId.equals(habit.id) &
                  row.date.equals(normalizedDate),
            ))
            .getSingleOrNull();
    if (matching != null) {
      await _database.removeCheckIn(matching.id);
      return;
    }
    await _database.putCheckIn(
      db.CheckInsCompanion.insert(
        id: _uuid.v4(),
        habitId: habit.id,
        date: normalizedDate,
      ),
    );
  }

  @override
  Future<void> seedIfEmpty() async {
    if (await _database.habitCount() > 0) return;
    // Заполняем чистую локальную БД демонстрационными привычками один раз.
    final now = DateTime.now();
    final seeds = <(String, String, String, int)>[
      (AppStrings.seedMorningWalk, '🚶', AppStrings.seedWalkDescription, 5),
      (AppStrings.seedReadTitle, '📚', AppStrings.seedReadDescription, 7),
      (AppStrings.seedWaterTitle, '💧', AppStrings.seedWaterDescription, 7),
      (
        AppStrings.seedMeditationTitle,
        '🧘',
        AppStrings.seedMeditationDescription,
        4,
      ),
      (AppStrings.seedPhoneTitle, '📵', AppStrings.seedPhoneDescription, 5),
      (AppStrings.seedJournalTitle, '✍️', AppStrings.seedJournalDescription, 3),
    ];
    await _database.batch((batch) {
      for (final (title, emoji, description, target) in seeds) {
        batch.insert(
          _database.habits,
          db.HabitsCompanion.insert(
            id: _uuid.v4(),
            title: title,
            emoji: drift.Value(emoji),
            description: drift.Value(description),
            targetPerWeek: drift.Value(target),
            createdAt: now,
          ),
        );
      }
    });
  }

  Habit _toHabit(db.Habit row) => Habit(
    id: row.id,
    title: row.title,
    emoji: row.emoji,
    description: row.description,
    targetPerWeek: row.targetPerWeek,
    days: _database.decodeDays(row.days),
    createdAt: row.createdAt,
    isArchived: row.isArchived,
    reminderTime: row.reminderTime,
  );

  CheckIn _toCheckIn(db.CheckIn row) =>
      CheckIn(id: row.id, habitId: row.habitId, date: row.date, note: row.note);
}
