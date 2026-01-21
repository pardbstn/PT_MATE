// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'curriculum.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CurriculumPhaseImpl _$$CurriculumPhaseImplFromJson(
  Map<String, dynamic> json,
) => _$CurriculumPhaseImpl(
  id: json['id'] as String,
  memberId: json['memberId'] as String,
  name: json['name'] as String,
  startSession: (json['startSession'] as num).toInt(),
  endSession: (json['endSession'] as num).toInt(),
  purpose: json['purpose'] as String,
  focus: json['focus'] as String?,
  orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$CurriculumPhaseImplToJson(
  _$CurriculumPhaseImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'memberId': instance.memberId,
  'name': instance.name,
  'startSession': instance.startSession,
  'endSession': instance.endSession,
  'purpose': instance.purpose,
  'focus': instance.focus,
  'orderIndex': instance.orderIndex,
};

_$SessionPlanImpl _$$SessionPlanImplFromJson(Map<String, dynamic> json) =>
    _$SessionPlanImpl(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      sessionNumber: (json['sessionNumber'] as num).toInt(),
      title: json['title'] as String,
      purpose: json['purpose'] as String?,
      exercises:
          (json['exercises'] as List<dynamic>?)
              ?.map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$SessionPlanImplToJson(_$SessionPlanImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'memberId': instance.memberId,
      'sessionNumber': instance.sessionNumber,
      'title': instance.title,
      'purpose': instance.purpose,
      'exercises': instance.exercises,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

_$ExerciseItemImpl _$$ExerciseItemImplFromJson(Map<String, dynamic> json) =>
    _$ExerciseItemImpl(
      id: json['id'] as String,
      exerciseId: json['exerciseId'] as String,
      name: json['name'] as String,
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
      reps: (json['reps'] as num?)?.toInt() ?? 10,
      sets: (json['sets'] as num?)?.toInt() ?? 3,
      memo: json['memo'] as String?,
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$ExerciseItemImplToJson(_$ExerciseItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'exerciseId': instance.exerciseId,
      'name': instance.name,
      'weight': instance.weight,
      'reps': instance.reps,
      'sets': instance.sets,
      'memo': instance.memo,
      'orderIndex': instance.orderIndex,
    };

_$ExerciseImpl _$$ExerciseImplFromJson(Map<String, dynamic> json) =>
    _$ExerciseImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$ExerciseImplToJson(_$ExerciseImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'category': instance.category,
      'description': instance.description,
      'imageUrl': instance.imageUrl,
    };

_$ExerciseLogImpl _$$ExerciseLogImplFromJson(Map<String, dynamic> json) =>
    _$ExerciseLogImpl(
      id: json['id'] as String,
      sessionRecordId: json['sessionRecordId'] as String,
      exerciseItemId: json['exerciseItemId'] as String,
      actualWeight: (json['actualWeight'] as num).toDouble(),
      actualReps: (json['actualReps'] as num).toInt(),
      actualSets: (json['actualSets'] as num).toInt(),
      note: json['note'] as String?,
      loggedAt: DateTime.parse(json['loggedAt'] as String),
    );

Map<String, dynamic> _$$ExerciseLogImplToJson(_$ExerciseLogImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sessionRecordId': instance.sessionRecordId,
      'exerciseItemId': instance.exerciseItemId,
      'actualWeight': instance.actualWeight,
      'actualReps': instance.actualReps,
      'actualSets': instance.actualSets,
      'note': instance.note,
      'loggedAt': instance.loggedAt.toIso8601String(),
    };
