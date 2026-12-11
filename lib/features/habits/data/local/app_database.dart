import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get emoji => text().withDefault(const Constant('✨'))();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get targetPerWeek => integer().withDefault(const Constant(7))();
  TextColumn get days => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get reminderTime => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CheckIns extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text().references(Habits, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {habitId, date},
  ];
}

@DriftDatabase(tables: [Habits, CheckIns])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'habit_flow'));

  @override
  int get schemaVersion => 1;

  Future<void> putHabit(HabitsCompanion habit) =>
      into(habits).insertOnConflictUpdate(habit);

  Future<void> removeHabit(String id) =>
      (delete(habits)..where((table) => table.id.equals(id))).go();

  Future<void> setArchived(String id, bool archived) =>
      (update(habits)..where((table) => table.id.equals(id))).write(
        HabitsCompanion(isArchived: Value(archived)),
      );

  Future<void> putCheckIn(CheckInsCompanion checkIn) =>
      into(checkIns).insertOnConflictUpdate(checkIn);

  Future<void> removeCheckIn(String id) =>
      (delete(checkIns)..where((table) => table.id.equals(id))).go();

  Future<int> habitCount() async {
    final count = countAll();
    final query = selectOnly(habits)..addColumns([count]);
    return await query.map((row) => row.read(count)!).getSingle();
  }

  String encodeDays(List<int> days) => jsonEncode(days);
  List<int> decodeDays(String days) =>
      (jsonDecode(days) as List<dynamic>).cast<int>();
}
