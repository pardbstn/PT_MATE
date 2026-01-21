import 'package:freezed_annotation/freezed_annotation.dart';

part 'curriculum.freezed.dart';
part 'curriculum.g.dart';

/// 커리큘럼 구간
@freezed
class CurriculumPhase with _$CurriculumPhase {
  const factory CurriculumPhase({
    required String id,
    required String memberId,
    required String name,
    required int startSession,
    required int endSession,
    required String purpose,
    String? focus,
    @Default(0) int orderIndex,
  }) = _CurriculumPhase;

  factory CurriculumPhase.fromJson(Map<String, dynamic> json) =>
      _$CurriculumPhaseFromJson(json);
}

/// 회차별 운동 계획
@freezed
class SessionPlan with _$SessionPlan {
  const factory SessionPlan({
    required String id,
    required String memberId,
    required int sessionNumber,
    required String title,
    String? purpose,
    @Default([]) List<ExerciseItem> exercises,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _SessionPlan;

  factory SessionPlan.fromJson(Map<String, dynamic> json) =>
      _$SessionPlanFromJson(json);
}

/// 개별 운동 항목
@freezed
class ExerciseItem with _$ExerciseItem {
  const factory ExerciseItem({
    required String id,
    required String exerciseId,
    required String name,
    @Default(0) double weight,
    @Default(10) int reps,
    @Default(3) int sets,
    String? memo,
    @Default(0) int orderIndex,
  }) = _ExerciseItem;

  factory ExerciseItem.fromJson(Map<String, dynamic> json) =>
      _$ExerciseItemFromJson(json);
}

/// 운동 라이브러리 (마스터 데이터)
@freezed
class Exercise with _$Exercise {
  const factory Exercise({
    required String id,
    required String name,
    required String category,
    String? description,
    String? imageUrl,
  }) = _Exercise;

  factory Exercise.fromJson(Map<String, dynamic> json) =>
      _$ExerciseFromJson(json);
}

/// 실제 수행 기록
@freezed
class ExerciseLog with _$ExerciseLog {
  const factory ExerciseLog({
    required String id,
    required String sessionRecordId,
    required String exerciseItemId,
    required double actualWeight,
    required int actualReps,
    required int actualSets,
    String? note,
    required DateTime loggedAt,
  }) = _ExerciseLog;

  factory ExerciseLog.fromJson(Map<String, dynamic> json) =>
      _$ExerciseLogFromJson(json);
}
