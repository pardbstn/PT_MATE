// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

BodyRecord _$BodyRecordFromJson(Map<String, dynamic> json) {
  return _BodyRecord.fromJson(json);
}

/// @nodoc
mixin _$BodyRecord {
  String get id => throw _privateConstructorUsedError;
  String get memberId => throw _privateConstructorUsedError;
  DateTime get recordDate => throw _privateConstructorUsedError;
  String? get inbodyImageUrl => throw _privateConstructorUsedError;
  String? get frontImageUrl => throw _privateConstructorUsedError;
  String? get sideImageUrl => throw _privateConstructorUsedError;
  String? get backImageUrl => throw _privateConstructorUsedError;
  double? get weight => throw _privateConstructorUsedError;
  double? get muscleMass => throw _privateConstructorUsedError;
  double? get bodyFatPercent => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this BodyRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BodyRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BodyRecordCopyWith<BodyRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BodyRecordCopyWith<$Res> {
  factory $BodyRecordCopyWith(
    BodyRecord value,
    $Res Function(BodyRecord) then,
  ) = _$BodyRecordCopyWithImpl<$Res, BodyRecord>;
  @useResult
  $Res call({
    String id,
    String memberId,
    DateTime recordDate,
    String? inbodyImageUrl,
    String? frontImageUrl,
    String? sideImageUrl,
    String? backImageUrl,
    double? weight,
    double? muscleMass,
    double? bodyFatPercent,
    String? note,
    DateTime createdAt,
  });
}

/// @nodoc
class _$BodyRecordCopyWithImpl<$Res, $Val extends BodyRecord>
    implements $BodyRecordCopyWith<$Res> {
  _$BodyRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BodyRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? memberId = null,
    Object? recordDate = null,
    Object? inbodyImageUrl = freezed,
    Object? frontImageUrl = freezed,
    Object? sideImageUrl = freezed,
    Object? backImageUrl = freezed,
    Object? weight = freezed,
    Object? muscleMass = freezed,
    Object? bodyFatPercent = freezed,
    Object? note = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            memberId: null == memberId
                ? _value.memberId
                : memberId // ignore: cast_nullable_to_non_nullable
                      as String,
            recordDate: null == recordDate
                ? _value.recordDate
                : recordDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            inbodyImageUrl: freezed == inbodyImageUrl
                ? _value.inbodyImageUrl
                : inbodyImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            frontImageUrl: freezed == frontImageUrl
                ? _value.frontImageUrl
                : frontImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            sideImageUrl: freezed == sideImageUrl
                ? _value.sideImageUrl
                : sideImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            backImageUrl: freezed == backImageUrl
                ? _value.backImageUrl
                : backImageUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
            weight: freezed == weight
                ? _value.weight
                : weight // ignore: cast_nullable_to_non_nullable
                      as double?,
            muscleMass: freezed == muscleMass
                ? _value.muscleMass
                : muscleMass // ignore: cast_nullable_to_non_nullable
                      as double?,
            bodyFatPercent: freezed == bodyFatPercent
                ? _value.bodyFatPercent
                : bodyFatPercent // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$BodyRecordImplCopyWith<$Res>
    implements $BodyRecordCopyWith<$Res> {
  factory _$$BodyRecordImplCopyWith(
    _$BodyRecordImpl value,
    $Res Function(_$BodyRecordImpl) then,
  ) = __$$BodyRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String memberId,
    DateTime recordDate,
    String? inbodyImageUrl,
    String? frontImageUrl,
    String? sideImageUrl,
    String? backImageUrl,
    double? weight,
    double? muscleMass,
    double? bodyFatPercent,
    String? note,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$BodyRecordImplCopyWithImpl<$Res>
    extends _$BodyRecordCopyWithImpl<$Res, _$BodyRecordImpl>
    implements _$$BodyRecordImplCopyWith<$Res> {
  __$$BodyRecordImplCopyWithImpl(
    _$BodyRecordImpl _value,
    $Res Function(_$BodyRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BodyRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? memberId = null,
    Object? recordDate = null,
    Object? inbodyImageUrl = freezed,
    Object? frontImageUrl = freezed,
    Object? sideImageUrl = freezed,
    Object? backImageUrl = freezed,
    Object? weight = freezed,
    Object? muscleMass = freezed,
    Object? bodyFatPercent = freezed,
    Object? note = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$BodyRecordImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        memberId: null == memberId
            ? _value.memberId
            : memberId // ignore: cast_nullable_to_non_nullable
                  as String,
        recordDate: null == recordDate
            ? _value.recordDate
            : recordDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        inbodyImageUrl: freezed == inbodyImageUrl
            ? _value.inbodyImageUrl
            : inbodyImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        frontImageUrl: freezed == frontImageUrl
            ? _value.frontImageUrl
            : frontImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        sideImageUrl: freezed == sideImageUrl
            ? _value.sideImageUrl
            : sideImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        backImageUrl: freezed == backImageUrl
            ? _value.backImageUrl
            : backImageUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        weight: freezed == weight
            ? _value.weight
            : weight // ignore: cast_nullable_to_non_nullable
                  as double?,
        muscleMass: freezed == muscleMass
            ? _value.muscleMass
            : muscleMass // ignore: cast_nullable_to_non_nullable
                  as double?,
        bodyFatPercent: freezed == bodyFatPercent
            ? _value.bodyFatPercent
            : bodyFatPercent // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$BodyRecordImpl implements _BodyRecord {
  const _$BodyRecordImpl({
    required this.id,
    required this.memberId,
    required this.recordDate,
    this.inbodyImageUrl,
    this.frontImageUrl,
    this.sideImageUrl,
    this.backImageUrl,
    this.weight,
    this.muscleMass,
    this.bodyFatPercent,
    this.note,
    required this.createdAt,
  });

  factory _$BodyRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$BodyRecordImplFromJson(json);

  @override
  final String id;
  @override
  final String memberId;
  @override
  final DateTime recordDate;
  @override
  final String? inbodyImageUrl;
  @override
  final String? frontImageUrl;
  @override
  final String? sideImageUrl;
  @override
  final String? backImageUrl;
  @override
  final double? weight;
  @override
  final double? muscleMass;
  @override
  final double? bodyFatPercent;
  @override
  final String? note;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'BodyRecord(id: $id, memberId: $memberId, recordDate: $recordDate, inbodyImageUrl: $inbodyImageUrl, frontImageUrl: $frontImageUrl, sideImageUrl: $sideImageUrl, backImageUrl: $backImageUrl, weight: $weight, muscleMass: $muscleMass, bodyFatPercent: $bodyFatPercent, note: $note, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BodyRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.memberId, memberId) ||
                other.memberId == memberId) &&
            (identical(other.recordDate, recordDate) ||
                other.recordDate == recordDate) &&
            (identical(other.inbodyImageUrl, inbodyImageUrl) ||
                other.inbodyImageUrl == inbodyImageUrl) &&
            (identical(other.frontImageUrl, frontImageUrl) ||
                other.frontImageUrl == frontImageUrl) &&
            (identical(other.sideImageUrl, sideImageUrl) ||
                other.sideImageUrl == sideImageUrl) &&
            (identical(other.backImageUrl, backImageUrl) ||
                other.backImageUrl == backImageUrl) &&
            (identical(other.weight, weight) || other.weight == weight) &&
            (identical(other.muscleMass, muscleMass) ||
                other.muscleMass == muscleMass) &&
            (identical(other.bodyFatPercent, bodyFatPercent) ||
                other.bodyFatPercent == bodyFatPercent) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    memberId,
    recordDate,
    inbodyImageUrl,
    frontImageUrl,
    sideImageUrl,
    backImageUrl,
    weight,
    muscleMass,
    bodyFatPercent,
    note,
    createdAt,
  );

  /// Create a copy of BodyRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BodyRecordImplCopyWith<_$BodyRecordImpl> get copyWith =>
      __$$BodyRecordImplCopyWithImpl<_$BodyRecordImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BodyRecordImplToJson(this);
  }
}

abstract class _BodyRecord implements BodyRecord {
  const factory _BodyRecord({
    required final String id,
    required final String memberId,
    required final DateTime recordDate,
    final String? inbodyImageUrl,
    final String? frontImageUrl,
    final String? sideImageUrl,
    final String? backImageUrl,
    final double? weight,
    final double? muscleMass,
    final double? bodyFatPercent,
    final String? note,
    required final DateTime createdAt,
  }) = _$BodyRecordImpl;

  factory _BodyRecord.fromJson(Map<String, dynamic> json) =
      _$BodyRecordImpl.fromJson;

  @override
  String get id;
  @override
  String get memberId;
  @override
  DateTime get recordDate;
  @override
  String? get inbodyImageUrl;
  @override
  String? get frontImageUrl;
  @override
  String? get sideImageUrl;
  @override
  String? get backImageUrl;
  @override
  double? get weight;
  @override
  double? get muscleMass;
  @override
  double? get bodyFatPercent;
  @override
  String? get note;
  @override
  DateTime get createdAt;

  /// Create a copy of BodyRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BodyRecordImplCopyWith<_$BodyRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
