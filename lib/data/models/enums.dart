/// 사용자 역할
enum UserRole {
  trainer('trainer', 'PT 트레이너'),
  member('member', '회원');

  final String value;
  final String label;

  const UserRole(this.value, this.label);
}

/// 회원 목적
enum MemberGoal {
  rehab('rehab', '재활'),
  diet('diet', '다이어트'),
  bulk('bulk', '벌크업'),
  posture('posture', '체형교정'),
  etc('etc', '기타');

  final String value;
  final String label;

  const MemberGoal(this.value, this.label);
}

/// 일정 상태
enum ScheduleStatus {
  scheduled('scheduled', '예정'),
  completed('completed', '완료'),
  cancelled('cancelled', '취소'),
  noShow('noShow', '노쇼');

  final String value;
  final String label;

  const ScheduleStatus(this.value, this.label);
}

/// 인증 유형
enum VerificationType {
  meal('meal', '식단'),
  exercise('exercise', '운동');

  final String value;
  final String label;

  const VerificationType(this.value, this.label);
}

/// 식사 유형
enum MealType {
  breakfast('breakfast', '아침'),
  lunch('lunch', '점심'),
  dinner('dinner', '저녁'),
  snack('snack', '간식');

  final String value;
  final String label;

  const MealType(this.value, this.label);
}

/// 운동 유형 (개인운동)
enum ExerciseType {
  treadmill('treadmill', '러닝머신'),
  weight('weight', '웨이트'),
  stretching('stretching', '스트레칭'),
  etc('etc', '기타');

  final String value;
  final String label;

  const ExerciseType(this.value, this.label);
}

/// 인증 상태
enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
}

/// 회원 상태 (회원권 기준)
enum MemberStatus {
  active('active', '이용중'),
  expiringSoon('expiringSoon', '만료예정'),
  expired('expired', '만료');

  final String value;
  final String label;

  const MemberStatus(this.value, this.label);
}
