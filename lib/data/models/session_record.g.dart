// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SessionRecordImpl _$$SessionRecordImplFromJson(Map<String, dynamic> json) =>
    _$SessionRecordImpl(
      id: json['id'] as String,
      trainerId: json['trainerId'] as String,
      memberId: json['memberId'] as String,
      scheduleId: json['scheduleId'] as String,
      sessionNumber: (json['sessionNumber'] as num).toInt(),
      sessionDate: DateTime.parse(json['sessionDate'] as String),
      attended: json['attended'] as bool? ?? true,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$SessionRecordImplToJson(_$SessionRecordImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trainerId': instance.trainerId,
      'memberId': instance.memberId,
      'scheduleId': instance.scheduleId,
      'sessionNumber': instance.sessionNumber,
      'sessionDate': instance.sessionDate.toIso8601String(),
      'attended': instance.attended,
      'note': instance.note,
      'createdAt': instance.createdAt.toIso8601String(),
    };
