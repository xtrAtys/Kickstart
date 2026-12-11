import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit.freezed.dart';
part 'habit.g.dart';

@freezed
abstract class Habit with _$Habit {
  const factory Habit({
    required String id,
    required String title,
    @Default('✨') String emoji,
    @Default('') String description,
    @Default(7) int targetPerWeek,
    @Default(<int>[]) List<int> days,
    required DateTime createdAt,
    @Default(false) bool isArchived,
    String? reminderTime,
  }) = _Habit;

  factory Habit.fromJson(Map<String, dynamic> json) => _$HabitFromJson(json);
}
