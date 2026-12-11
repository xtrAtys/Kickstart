import 'package:freezed_annotation/freezed_annotation.dart';

part 'check_in.freezed.dart';
part 'check_in.g.dart';

@freezed
abstract class CheckIn with _$CheckIn {
  const factory CheckIn({
    required String id,
    required String habitId,
    required DateTime date,
    @Default('') String note,
  }) = _CheckIn;

  factory CheckIn.fromJson(Map<String, dynamic> json) =>
      _$CheckInFromJson(json);
}
