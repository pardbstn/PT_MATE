// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VerificationImpl _$$VerificationImplFromJson(Map<String, dynamic> json) =>
    _$VerificationImpl(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      trainerId: json['trainerId'] as String,
      type: $enumDecode(_$VerificationTypeEnumMap, json['type']),
      imageUrl: json['imageUrl'] as String,
      verifiedAt: DateTime.parse(json['verifiedAt'] as String),
      mealType: $enumDecodeNullable(_$MealTypeEnumMap, json['mealType']),
      exerciseType: $enumDecodeNullable(
        _$ExerciseTypeEnumMap,
        json['exerciseType'],
      ),
      trainerComment: json['trainerComment'] as String?,
      isChecked: json['isChecked'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$VerificationImplToJson(_$VerificationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'memberId': instance.memberId,
      'trainerId': instance.trainerId,
      'type': _$VerificationTypeEnumMap[instance.type]!,
      'imageUrl': instance.imageUrl,
      'verifiedAt': instance.verifiedAt.toIso8601String(),
      'mealType': _$MealTypeEnumMap[instance.mealType],
      'exerciseType': _$ExerciseTypeEnumMap[instance.exerciseType],
      'trainerComment': instance.trainerComment,
      'isChecked': instance.isChecked,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$VerificationTypeEnumMap = {
  VerificationType.meal: 'meal',
  VerificationType.exercise: 'exercise',
};

const _$MealTypeEnumMap = {
  MealType.breakfast: 'breakfast',
  MealType.lunch: 'lunch',
  MealType.dinner: 'dinner',
  MealType.snack: 'snack',
};

const _$ExerciseTypeEnumMap = {
  ExerciseType.treadmill: 'treadmill',
  ExerciseType.weight: 'weight',
  ExerciseType.stretching: 'stretching',
  ExerciseType.etc: 'etc',
};
