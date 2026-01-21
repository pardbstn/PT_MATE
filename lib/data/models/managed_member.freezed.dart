// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'managed_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ManagedMember _$ManagedMemberFromJson(Map<String, dynamic> json) {
  return _ManagedMember.fromJson(json);
}

/// @nodoc
mixin _$ManagedMember {
  String get id => throw _privateConstructorUsedError;
  String get trainerId => throw _privateConstructorUsedError;
  String? get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get phoneNumber => throw _privateConstructorUsedError;
  String? get membershipType => throw _privateConstructorUsedError;
  MemberGoal get goal => throw _privateConstructorUsedError;
  int get totalSessions => throw _privateConstructorUsedError;
  int get currentSession => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime? get expirationDate => throw _privateConstructorUsedError;
  String? get gender => throw _privateConstructorUsedError;
  int? get age => throw _privateConstructorUsedError;
  String? get memo => throw _privateConstructorUsedError;
  String? get inviteCode => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get lastSessionDate => throw _privateConstructorUsedError;

  /// Serializes this ManagedMember to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ManagedMember
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ManagedMemberCopyWith<ManagedMember> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ManagedMemberCopyWith<$Res> {
  factory $ManagedMemberCopyWith(
    ManagedMember value,
    $Res Function(ManagedMember) then,
  ) = _$ManagedMemberCopyWithImpl<$Res, ManagedMember>;
  @useResult
  $Res call({
    String id,
    String trainerId,
    String? userId,
    String name,
    String? phoneNumber,
    String? membershipType,
    MemberGoal goal,
    int totalSessions,
    int currentSession,
    DateTime startDate,
    DateTime? expirationDate,
    String? gender,
    int? age,
    String? memo,
    String? inviteCode,
    DateTime createdAt,
    DateTime? lastSessionDate,
  });
}

/// @nodoc
class _$ManagedMemberCopyWithImpl<$Res, $Val extends ManagedMember>
    implements $ManagedMemberCopyWith<$Res> {
  _$ManagedMemberCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ManagedMember
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? trainerId = null,
    Object? userId = freezed,
    Object? name = null,
    Object? phoneNumber = freezed,
    Object? membershipType = freezed,
    Object? goal = null,
    Object? totalSessions = null,
    Object? currentSession = null,
    Object? startDate = null,
    Object? expirationDate = freezed,
    Object? gender = freezed,
    Object? age = freezed,
    Object? memo = freezed,
    Object? inviteCode = freezed,
    Object? createdAt = null,
    Object? lastSessionDate = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            trainerId: null == trainerId
                ? _value.trainerId
                : trainerId // ignore: cast_nullable_to_non_nullable
                      as String,
            userId: freezed == userId
                ? _value.userId
                : userId // ignore: cast_nullable_to_non_nullable
                      as String?,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            phoneNumber: freezed == phoneNumber
                ? _value.phoneNumber
                : phoneNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            membershipType: freezed == membershipType
                ? _value.membershipType
                : membershipType // ignore: cast_nullable_to_non_nullable
                      as String?,
            goal: null == goal
                ? _value.goal
                : goal // ignore: cast_nullable_to_non_nullable
                      as MemberGoal,
            totalSessions: null == totalSessions
                ? _value.totalSessions
                : totalSessions // ignore: cast_nullable_to_non_nullable
                      as int,
            currentSession: null == currentSession
                ? _value.currentSession
                : currentSession // ignore: cast_nullable_to_non_nullable
                      as int,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            expirationDate: freezed == expirationDate
                ? _value.expirationDate
                : expirationDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            gender: freezed == gender
                ? _value.gender
                : gender // ignore: cast_nullable_to_non_nullable
                      as String?,
            age: freezed == age
                ? _value.age
                : age // ignore: cast_nullable_to_non_nullable
                      as int?,
            memo: freezed == memo
                ? _value.memo
                : memo // ignore: cast_nullable_to_non_nullable
                      as String?,
            inviteCode: freezed == inviteCode
                ? _value.inviteCode
                : inviteCode // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            lastSessionDate: freezed == lastSessionDate
                ? _value.lastSessionDate
                : lastSessionDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ManagedMemberImplCopyWith<$Res>
    implements $ManagedMemberCopyWith<$Res> {
  factory _$$ManagedMemberImplCopyWith(
    _$ManagedMemberImpl value,
    $Res Function(_$ManagedMemberImpl) then,
  ) = __$$ManagedMemberImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String trainerId,
    String? userId,
    String name,
    String? phoneNumber,
    String? membershipType,
    MemberGoal goal,
    int totalSessions,
    int currentSession,
    DateTime startDate,
    DateTime? expirationDate,
    String? gender,
    int? age,
    String? memo,
    String? inviteCode,
    DateTime createdAt,
    DateTime? lastSessionDate,
  });
}

/// @nodoc
class __$$ManagedMemberImplCopyWithImpl<$Res>
    extends _$ManagedMemberCopyWithImpl<$Res, _$ManagedMemberImpl>
    implements _$$ManagedMemberImplCopyWith<$Res> {
  __$$ManagedMemberImplCopyWithImpl(
    _$ManagedMemberImpl _value,
    $Res Function(_$ManagedMemberImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ManagedMember
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? trainerId = null,
    Object? userId = freezed,
    Object? name = null,
    Object? phoneNumber = freezed,
    Object? membershipType = freezed,
    Object? goal = null,
    Object? totalSessions = null,
    Object? currentSession = null,
    Object? startDate = null,
    Object? expirationDate = freezed,
    Object? gender = freezed,
    Object? age = freezed,
    Object? memo = freezed,
    Object? inviteCode = freezed,
    Object? createdAt = null,
    Object? lastSessionDate = freezed,
  }) {
    return _then(
      _$ManagedMemberImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        trainerId: null == trainerId
            ? _value.trainerId
            : trainerId // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: freezed == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        phoneNumber: freezed == phoneNumber
            ? _value.phoneNumber
            : phoneNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        membershipType: freezed == membershipType
            ? _value.membershipType
            : membershipType // ignore: cast_nullable_to_non_nullable
                  as String?,
        goal: null == goal
            ? _value.goal
            : goal // ignore: cast_nullable_to_non_nullable
                  as MemberGoal,
        totalSessions: null == totalSessions
            ? _value.totalSessions
            : totalSessions // ignore: cast_nullable_to_non_nullable
                  as int,
        currentSession: null == currentSession
            ? _value.currentSession
            : currentSession // ignore: cast_nullable_to_non_nullable
                  as int,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        expirationDate: freezed == expirationDate
            ? _value.expirationDate
            : expirationDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        gender: freezed == gender
            ? _value.gender
            : gender // ignore: cast_nullable_to_non_nullable
                  as String?,
        age: freezed == age
            ? _value.age
            : age // ignore: cast_nullable_to_non_nullable
                  as int?,
        memo: freezed == memo
            ? _value.memo
            : memo // ignore: cast_nullable_to_non_nullable
                  as String?,
        inviteCode: freezed == inviteCode
            ? _value.inviteCode
            : inviteCode // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastSessionDate: freezed == lastSessionDate
            ? _value.lastSessionDate
            : lastSessionDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ManagedMemberImpl extends _ManagedMember {
  const _$ManagedMemberImpl({
    required this.id,
    required this.trainerId,
    this.userId,
    required this.name,
    this.phoneNumber,
    this.membershipType,
    required this.goal,
    required this.totalSessions,
    this.currentSession = 0,
    required this.startDate,
    this.expirationDate,
    this.gender,
    this.age,
    this.memo,
    this.inviteCode,
    required this.createdAt,
    this.lastSessionDate,
  }) : super._();

  factory _$ManagedMemberImpl.fromJson(Map<String, dynamic> json) =>
      _$$ManagedMemberImplFromJson(json);

  @override
  final String id;
  @override
  final String trainerId;
  @override
  final String? userId;
  @override
  final String name;
  @override
  final String? phoneNumber;
  @override
  final String? membershipType;
  @override
  final MemberGoal goal;
  @override
  final int totalSessions;
  @override
  @JsonKey()
  final int currentSession;
  @override
  final DateTime startDate;
  @override
  final DateTime? expirationDate;
  @override
  final String? gender;
  @override
  final int? age;
  @override
  final String? memo;
  @override
  final String? inviteCode;
  @override
  final DateTime createdAt;
  @override
  final DateTime? lastSessionDate;

  @override
  String toString() {
    return 'ManagedMember(id: $id, trainerId: $trainerId, userId: $userId, name: $name, phoneNumber: $phoneNumber, membershipType: $membershipType, goal: $goal, totalSessions: $totalSessions, currentSession: $currentSession, startDate: $startDate, expirationDate: $expirationDate, gender: $gender, age: $age, memo: $memo, inviteCode: $inviteCode, createdAt: $createdAt, lastSessionDate: $lastSessionDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ManagedMemberImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.trainerId, trainerId) ||
                other.trainerId == trainerId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.membershipType, membershipType) ||
                other.membershipType == membershipType) &&
            (identical(other.goal, goal) || other.goal == goal) &&
            (identical(other.totalSessions, totalSessions) ||
                other.totalSessions == totalSessions) &&
            (identical(other.currentSession, currentSession) ||
                other.currentSession == currentSession) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.expirationDate, expirationDate) ||
                other.expirationDate == expirationDate) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.memo, memo) || other.memo == memo) &&
            (identical(other.inviteCode, inviteCode) ||
                other.inviteCode == inviteCode) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastSessionDate, lastSessionDate) ||
                other.lastSessionDate == lastSessionDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    trainerId,
    userId,
    name,
    phoneNumber,
    membershipType,
    goal,
    totalSessions,
    currentSession,
    startDate,
    expirationDate,
    gender,
    age,
    memo,
    inviteCode,
    createdAt,
    lastSessionDate,
  );

  /// Create a copy of ManagedMember
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ManagedMemberImplCopyWith<_$ManagedMemberImpl> get copyWith =>
      __$$ManagedMemberImplCopyWithImpl<_$ManagedMemberImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ManagedMemberImplToJson(this);
  }
}

abstract class _ManagedMember extends ManagedMember {
  const factory _ManagedMember({
    required final String id,
    required final String trainerId,
    final String? userId,
    required final String name,
    final String? phoneNumber,
    final String? membershipType,
    required final MemberGoal goal,
    required final int totalSessions,
    final int currentSession,
    required final DateTime startDate,
    final DateTime? expirationDate,
    final String? gender,
    final int? age,
    final String? memo,
    final String? inviteCode,
    required final DateTime createdAt,
    final DateTime? lastSessionDate,
  }) = _$ManagedMemberImpl;
  const _ManagedMember._() : super._();

  factory _ManagedMember.fromJson(Map<String, dynamic> json) =
      _$ManagedMemberImpl.fromJson;

  @override
  String get id;
  @override
  String get trainerId;
  @override
  String? get userId;
  @override
  String get name;
  @override
  String? get phoneNumber;
  @override
  String? get membershipType;
  @override
  MemberGoal get goal;
  @override
  int get totalSessions;
  @override
  int get currentSession;
  @override
  DateTime get startDate;
  @override
  DateTime? get expirationDate;
  @override
  String? get gender;
  @override
  int? get age;
  @override
  String? get memo;
  @override
  String? get inviteCode;
  @override
  DateTime get createdAt;
  @override
  DateTime? get lastSessionDate;

  /// Create a copy of ManagedMember
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ManagedMemberImplCopyWith<_$ManagedMemberImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
