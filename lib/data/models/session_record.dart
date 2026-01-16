import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_record.freezed.dart';
part 'session_record.g.dart';

@freezed
class SessionRecord with _$SessionRecord {
  const factory SessionRecord({
    required String id,
    required String trainerId,
    required String memberId,
    required String scheduleId,
    required int sessionNumber,
    required DateTime sessionDate,
    @Default(true) bool attended,
    String? note,
    required DateTime createdAt,
  }) = _SessionRecord;

  factory SessionRecord.fromJson(Map<String, dynamic> json) =>
      _$SessionRecordFromJson(json);
}
