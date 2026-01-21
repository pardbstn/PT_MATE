import 'package:freezed_annotation/freezed_annotation.dart';
import 'enums.dart';

part 'managed_member.freezed.dart';
part 'managed_member.g.dart';

@freezed
class ManagedMember with _$ManagedMember {
  const ManagedMember._();

  const factory ManagedMember({
    required String id,
    required String trainerId,
    String? userId,
    required String name,
    String? phoneNumber,
    String? membershipType,
    required MemberGoal goal,
    required int totalSessions,
    @Default(0) int currentSession,
    required DateTime startDate,
    DateTime? expirationDate,
    String? gender,
    int? age,
    String? memo,
    String? inviteCode,
    required DateTime createdAt,
    DateTime? lastSessionDate,
  }) = _ManagedMember;

  factory ManagedMember.fromJson(Map<String, dynamic> json) =>
      _$ManagedMemberFromJson(json);

  /// 남은 회차
  int get remainingSessions => totalSessions - currentSession;

  /// 회원 상태 자동 계산
  MemberStatus get status {
    final now = DateTime.now();

    // 만료 체크
    if (remainingSessions <= 0) {
      return MemberStatus.expired;
    }
    if (expirationDate != null && expirationDate!.isBefore(now)) {
      return MemberStatus.expired;
    }

    // 만료예정 체크 (잔여 5회 이하 OR 만료일 7일 이내)
    if (remainingSessions <= 5) {
      return MemberStatus.expiringSoon;
    }
    if (expirationDate != null) {
      final daysUntilExpiration = expirationDate!.difference(now).inDays;
      if (daysUntilExpiration <= 7) {
        return MemberStatus.expiringSoon;
      }
    }

    return MemberStatus.active;
  }
}
