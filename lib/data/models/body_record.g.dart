// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'body_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BodyRecordImpl _$$BodyRecordImplFromJson(Map<String, dynamic> json) =>
    _$BodyRecordImpl(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      recordDate: DateTime.parse(json['recordDate'] as String),
      inbodyImageUrl: json['inbodyImageUrl'] as String?,
      frontImageUrl: json['frontImageUrl'] as String?,
      sideImageUrl: json['sideImageUrl'] as String?,
      backImageUrl: json['backImageUrl'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
      muscleMass: (json['muscleMass'] as num?)?.toDouble(),
      bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$BodyRecordImplToJson(_$BodyRecordImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'memberId': instance.memberId,
      'recordDate': instance.recordDate.toIso8601String(),
      'inbodyImageUrl': instance.inbodyImageUrl,
      'frontImageUrl': instance.frontImageUrl,
      'sideImageUrl': instance.sideImageUrl,
      'backImageUrl': instance.backImageUrl,
      'weight': instance.weight,
      'muscleMass': instance.muscleMass,
      'bodyFatPercent': instance.bodyFatPercent,
      'note': instance.note,
      'createdAt': instance.createdAt.toIso8601String(),
    };
