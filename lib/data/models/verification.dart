import 'package:freezed_annotation/freezed_annotation.dart';
import 'enums.dart';

part 'verification.freezed.dart';
part 'verification.g.dart';

@freezed
class Verification with _$Verification {
  const factory Verification({
    required String id,
    required String memberId,
    required String trainerId,
    required VerificationType type,
    required String imageUrl,
    required DateTime verifiedAt,
    MealType? mealType,
    ExerciseType? exerciseType,
    String? trainerComment,
    @Default(false) bool isChecked,
    required DateTime createdAt,
  }) = _Verification;

  factory Verification.fromJson(Map<String, dynamic> json) =>
      _$VerificationFromJson(json);
}
