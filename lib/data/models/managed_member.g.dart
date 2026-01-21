// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'managed_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ManagedMemberImpl _$$ManagedMemberImplFromJson(Map<String, dynamic> json) =>
    _$ManagedMemberImpl(
      id: json['id'] as String,
      trainerId: json['trainerId'] as String,
      userId: json['userId'] as String?,
      name: json['name'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      membershipType: json['membershipType'] as String?,
      goal: $enumDecode(_$MemberGoalEnumMap, json['goal']),
      totalSessions: (json['totalSessions'] as num).toInt(),
      currentSession: (json['currentSession'] as num?)?.toInt() ?? 0,
      startDate: DateTime.parse(json['startDate'] as String),
      expirationDate: json['expirationDate'] == null
          ? null
          : DateTime.parse(json['expirationDate'] as String),
      gender: json['gender'] as String?,
      age: (json['age'] as num?)?.toInt(),
      memo: json['memo'] as String?,
      inviteCode: json['inviteCode'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastSessionDate: json['lastSessionDate'] == null
          ? null
          : DateTime.parse(json['lastSessionDate'] as String),
    );

Map<String, dynamic> _$$ManagedMemberImplToJson(_$ManagedMemberImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trainerId': instance.trainerId,
      'userId': instance.userId,
      'name': instance.name,
      'phoneNumber': instance.phoneNumber,
      'membershipType': instance.membershipType,
      'goal': _$MemberGoalEnumMap[instance.goal]!,
      'totalSessions': instance.totalSessions,
      'currentSession': instance.currentSession,
      'startDate': instance.startDate.toIso8601String(),
      'expirationDate': instance.expirationDate?.toIso8601String(),
      'gender': instance.gender,
      'age': instance.age,
      'memo': instance.memo,
      'inviteCode': instance.inviteCode,
      'createdAt': instance.createdAt.toIso8601String(),
      'lastSessionDate': instance.lastSessionDate?.toIso8601String(),
    };

const _$MemberGoalEnumMap = {
  MemberGoal.rehab: 'rehab',
  MemberGoal.diet: 'diet',
  MemberGoal.bulk: 'bulk',
  MemberGoal.posture: 'posture',
  MemberGoal.etc: 'etc',
};
