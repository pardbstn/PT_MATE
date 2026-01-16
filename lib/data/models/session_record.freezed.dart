// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SessionRecord _$SessionRecordFromJson(Map<String, dynamic> json) {
  return _SessionRecord.fromJson(json);
}

/// @nodoc
mixin _$SessionRecord {
  String get id => throw _privateConstructorUsedError;
  String get trainerId => throw _privateConstructorUsedError;
  String get memberId => throw _privateConstructorUsedError;
  String get scheduleId => throw _privateConstructorUsedError;
  int get sessionNumber => throw _privateConstructorUsedError;
  DateTime get sessionDate => throw _privateConstructorUsedError;
  bool get attended => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SessionRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SessionRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionRecordCopyWith<SessionRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionRecordCopyWith<$Res> {
  factory $SessionRecordCopyWith(
    SessionRecord value,
    $Res Function(SessionRecord) then,
  ) = _$SessionRecordCopyWithImpl<$Res, SessionRecord>;
  @useResult
  $Res call({
    String id,
    String trainerId,
    String memberId,
    String scheduleId,
    int sessionNumber,
    DateTime sessionDate,
    bool attended,
    String? note,
    DateTime createdAt,
  });
}

/// @nodoc
class _$SessionRecordCopyWithImpl<$Res, $Val extends SessionRecord>
    implements $SessionRecordCopyWith<$Res> {
  _$SessionRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? trainerId = null,
    Object? memberId = null,
    Object? scheduleId = null,
    Object? sessionNumber = null,
    Object? sessionDate = null,
    Object? attended = null,
    Object? note = freezed,
    Object? createdAt = null,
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
            memberId: null == memberId
                ? _value.memberId
                : memberId // ignore: cast_nullable_to_non_nullable
                      as String,
            scheduleId: null == scheduleId
                ? _value.scheduleId
                : scheduleId // ignore: cast_nullable_to_non_nullable
                      as String,
            sessionNumber: null == sessionNumber
                ? _value.sessionNumber
                : sessionNumber // ignore: cast_nullable_to_non_nullable
                      as int,
            sessionDate: null == sessionDate
                ? _value.sessionDate
                : sessionDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            attended: null == attended
                ? _value.attended
                : attended // ignore: cast_nullable_to_non_nullable
                      as bool,
            note: freezed == note
                ? _value.note
                : note // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SessionRecordImplCopyWith<$Res>
    implements $SessionRecordCopyWith<$Res> {
  factory _$$SessionRecordImplCopyWith(
    _$SessionRecordImpl value,
    $Res Function(_$SessionRecordImpl) then,
  ) = __$$SessionRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String trainerId,
    String memberId,
    String scheduleId,
    int sessionNumber,
    DateTime sessionDate,
    bool attended,
    String? note,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$SessionRecordImplCopyWithImpl<$Res>
    extends _$SessionRecordCopyWithImpl<$Res, _$SessionRecordImpl>
    implements _$$SessionRecordImplCopyWith<$Res> {
  __$$SessionRecordImplCopyWithImpl(
    _$SessionRecordImpl _value,
    $Res Function(_$SessionRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SessionRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? trainerId = null,
    Object? memberId = null,
    Object? scheduleId = null,
    Object? sessionNumber = null,
    Object? sessionDate = null,
    Object? attended = null,
    Object? note = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$SessionRecordImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        trainerId: null == trainerId
            ? _value.trainerId
            : trainerId // ignore: cast_nullable_to_non_nullable
                  as String,
        memberId: null == memberId
            ? _value.memberId
            : memberId // ignore: cast_nullable_to_non_nullable
                  as String,
        scheduleId: null == scheduleId
            ? _value.scheduleId
            : scheduleId // ignore: cast_nullable_to_non_nullable
                  as String,
        sessionNumber: null == sessionNumber
            ? _value.sessionNumber
            : sessionNumber // ignore: cast_nullable_to_non_nullable
                  as int,
        sessionDate: null == sessionDate
            ? _value.sessionDate
            : sessionDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        attended: null == attended
            ? _value.attended
            : attended // ignore: cast_nullable_to_non_nullable
                  as bool,
        note: freezed == note
            ? _value.note
            : note // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SessionRecordImpl implements _SessionRecord {
  const _$SessionRecordImpl({
    required this.id,
    required this.trainerId,
    required this.memberId,
    required this.scheduleId,
    required this.sessionNumber,
    required this.sessionDate,
    this.attended = true,
    this.note,
    required this.createdAt,
  });

  factory _$SessionRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$SessionRecordImplFromJson(json);

  @override
  final String id;
  @override
  final String trainerId;
  @override
  final String memberId;
  @override
  final String scheduleId;
  @override
  final int sessionNumber;
  @override
  final DateTime sessionDate;
  @override
  @JsonKey()
  final bool attended;
  @override
  final String? note;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'SessionRecord(id: $id, trainerId: $trainerId, memberId: $memberId, scheduleId: $scheduleId, sessionNumber: $sessionNumber, sessionDate: $sessionDate, attended: $attended, note: $note, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.trainerId, trainerId) ||
                other.trainerId == trainerId) &&
            (identical(other.memberId, memberId) ||
                other.memberId == memberId) &&
            (identical(other.scheduleId, scheduleId) ||
                other.scheduleId == scheduleId) &&
            (identical(other.sessionNumber, sessionNumber) ||
                other.sessionNumber == sessionNumber) &&
            (identical(other.sessionDate, sessionDate) ||
                other.sessionDate == sessionDate) &&
            (identical(other.attended, attended) ||
                other.attended == attended) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    trainerId,
    memberId,
    scheduleId,
    sessionNumber,
    sessionDate,
    attended,
    note,
    createdAt,
  );

  /// Create a copy of SessionRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionRecordImplCopyWith<_$SessionRecordImpl> get copyWith =>
      __$$SessionRecordImplCopyWithImpl<_$SessionRecordImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SessionRecordImplToJson(this);
  }
}

abstract class _SessionRecord implements SessionRecord {
  const factory _SessionRecord({
    required final String id,
    required final String trainerId,
    required final String memberId,
    required final String scheduleId,
    required final int sessionNumber,
    required final DateTime sessionDate,
    final bool attended,
    final String? note,
    required final DateTime createdAt,
  }) = _$SessionRecordImpl;

  factory _SessionRecord.fromJson(Map<String, dynamic> json) =
      _$SessionRecordImpl.fromJson;

  @override
  String get id;
  @override
  String get trainerId;
  @override
  String get memberId;
  @override
  String get scheduleId;
  @override
  int get sessionNumber;
  @override
  DateTime get sessionDate;
  @override
  bool get attended;
  @override
  String? get note;
  @override
  DateTime get createdAt;

  /// Create a copy of SessionRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionRecordImplCopyWith<_$SessionRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
