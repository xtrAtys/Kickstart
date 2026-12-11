// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Habit _$HabitFromJson(Map<String, dynamic> json) => _Habit(
  id: json['id'] as String,
  title: json['title'] as String,
  emoji: json['emoji'] as String? ?? '✨',
  description: json['description'] as String? ?? '',
  targetPerWeek: (json['targetPerWeek'] as num?)?.toInt() ?? 7,
  days:
      (json['days'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const <int>[],
  createdAt: DateTime.parse(json['createdAt'] as String),
  isArchived: json['isArchived'] as bool? ?? false,
  reminderTime: json['reminderTime'] as String?,
);

Map<String, dynamic> _$HabitToJson(_Habit instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'emoji': instance.emoji,
  'description': instance.description,
  'targetPerWeek': instance.targetPerWeek,
  'days': instance.days,
  'createdAt': instance.createdAt.toIso8601String(),
  'isArchived': instance.isArchived,
  'reminderTime': instance.reminderTime,
};
