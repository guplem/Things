// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'thing_reference.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ThingRef _$ThingRefFromJson(Map<String, dynamic> json) {
  return _ThingRef.fromJson(json);
}

/// @nodoc
mixin _$ThingRef {
  String get thingId => throw _privateConstructorUsedError;
  String get groupId => throw _privateConstructorUsedError;

  /// Serializes this ThingRef to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ThingRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ThingRefCopyWith<ThingRef> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ThingRefCopyWith<$Res> {
  factory $ThingRefCopyWith(ThingRef value, $Res Function(ThingRef) then) =
      _$ThingRefCopyWithImpl<$Res, ThingRef>;
  @useResult
  $Res call({String thingId, String groupId});
}

/// @nodoc
class _$ThingRefCopyWithImpl<$Res, $Val extends ThingRef>
    implements $ThingRefCopyWith<$Res> {
  _$ThingRefCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ThingRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thingId = null,
    Object? groupId = null,
  }) {
    return _then(_value.copyWith(
      thingId: null == thingId
          ? _value.thingId
          : thingId // ignore: cast_nullable_to_non_nullable
              as String,
      groupId: null == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ThingRefImplCopyWith<$Res>
    implements $ThingRefCopyWith<$Res> {
  factory _$$ThingRefImplCopyWith(
          _$ThingRefImpl value, $Res Function(_$ThingRefImpl) then) =
      __$$ThingRefImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String thingId, String groupId});
}

/// @nodoc
class __$$ThingRefImplCopyWithImpl<$Res>
    extends _$ThingRefCopyWithImpl<$Res, _$ThingRefImpl>
    implements _$$ThingRefImplCopyWith<$Res> {
  __$$ThingRefImplCopyWithImpl(
      _$ThingRefImpl _value, $Res Function(_$ThingRefImpl) _then)
      : super(_value, _then);

  /// Create a copy of ThingRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thingId = null,
    Object? groupId = null,
  }) {
    return _then(_$ThingRefImpl(
      thingId: null == thingId
          ? _value.thingId
          : thingId // ignore: cast_nullable_to_non_nullable
              as String,
      groupId: null == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ThingRefImpl extends _ThingRef {
  const _$ThingRefImpl({required this.thingId, required this.groupId})
      : super._();

  factory _$ThingRefImpl.fromJson(Map<String, dynamic> json) =>
      _$$ThingRefImplFromJson(json);

  @override
  final String thingId;
  @override
  final String groupId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ThingRefImpl &&
            (identical(other.thingId, thingId) || other.thingId == thingId) &&
            (identical(other.groupId, groupId) || other.groupId == groupId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, thingId, groupId);

  /// Create a copy of ThingRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ThingRefImplCopyWith<_$ThingRefImpl> get copyWith =>
      __$$ThingRefImplCopyWithImpl<_$ThingRefImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ThingRefImplToJson(
      this,
    );
  }
}

abstract class _ThingRef extends ThingRef {
  const factory _ThingRef(
      {required final String thingId,
      required final String groupId}) = _$ThingRefImpl;
  const _ThingRef._() : super._();

  factory _ThingRef.fromJson(Map<String, dynamic> json) =
      _$ThingRefImpl.fromJson;

  @override
  String get thingId;
  @override
  String get groupId;

  /// Create a copy of ThingRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ThingRefImplCopyWith<_$ThingRefImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
