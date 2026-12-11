// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CheckIn _$CheckInFromJson(Map<String, dynamic> json) => _CheckIn(
  id: json['id'] as String,
  habitId: json['habitId'] as String,
  date: DateTime.parse(json['date'] as String),
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$CheckInToJson(_CheckIn instance) => <String, dynamic>{
  'id': instance.id,
  'habitId': instance.habitId,
  'date': instance.date.toIso8601String(),
  'note': instance.note,
};
