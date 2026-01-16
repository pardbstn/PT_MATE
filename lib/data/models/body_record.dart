import 'package:freezed_annotation/freezed_annotation.dart';

part 'body_record.freezed.dart';
part 'body_record.g.dart';

@freezed
class BodyRecord with _$BodyRecord {
  const factory BodyRecord({
    required String id,
    required String memberId,
    required DateTime recordDate,
    String? inbodyImageUrl,
    String? frontImageUrl,
    String? sideImageUrl,
    String? backImageUrl,
    double? weight,
    double? muscleMass,
    double? bodyFatPercent,
    String? note,
    required DateTime createdAt,
  }) = _BodyRecord;

  factory BodyRecord.fromJson(Map<String, dynamic> json) =>
      _$BodyRecordFromJson(json);
}
