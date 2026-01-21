import 'package:freezed_annotation/freezed_annotation.dart';
import 'enums.dart';

part 'schedule.freezed.dart';
part 'schedule.g.dart';

@freezed
class Schedule with _$Schedule {
  const factory Schedule({
    required String id,
    required String trainerId,
    required String memberId,
    required DateTime scheduledAt,
    @Default(60) int duration,
    @Default(ScheduleStatus.scheduled) ScheduleStatus status,
    String? note,
    required DateTime createdAt,
  }) = _Schedule;

  factory Schedule.fromJson(Map<String, dynamic> json) =>
      _$ScheduleFromJson(json);
}
