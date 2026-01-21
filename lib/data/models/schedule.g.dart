// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ScheduleImpl _$$ScheduleImplFromJson(Map<String, dynamic> json) =>
    _$ScheduleImpl(
      id: json['id'] as String,
      trainerId: json['trainerId'] as String,
      memberId: json['memberId'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      duration: (json['duration'] as num?)?.toInt() ?? 60,
      status:
          $enumDecodeNullable(_$ScheduleStatusEnumMap, json['status']) ??
          ScheduleStatus.scheduled,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ScheduleImplToJson(_$ScheduleImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trainerId': instance.trainerId,
      'memberId': instance.memberId,
      'scheduledAt': instance.scheduledAt.toIso8601String(),
      'duration': instance.duration,
      'status': _$ScheduleStatusEnumMap[instance.status]!,
      'note': instance.note,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ScheduleStatusEnumMap = {
  ScheduleStatus.scheduled: 'scheduled',
  ScheduleStatus.completed: 'completed',
  ScheduleStatus.cancelled: 'cancelled',
  ScheduleStatus.noShow: 'noShow',
};
