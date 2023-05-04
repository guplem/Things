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
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

ThingReference _$ThingReferenceFromJson(Map<String, dynamic> json) {
  return _ThingReference.fromJson(json);
}

/// @nodoc
mixin _$ThingReference {
  String get thingId => throw _privateConstructorUsedError;
  String get groupId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ThingReferenceCopyWith<ThingReference> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ThingReferenceCopyWith<$Res> {
  factory $ThingReferenceCopyWith(
          ThingReference value, $Res Function(ThingReference) then) =
      _$ThingReferenceCopyWithImpl<$Res, ThingReference>;
  @useResult
  $Res call({String thingId, String groupId});
}

/// @nodoc
class _$ThingReferenceCopyWithImpl<$Res, $Val extends ThingReference>
    implements $ThingReferenceCopyWith<$Res> {
  _$ThingReferenceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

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
abstract class _$$_ThingReferenceCopyWith<$Res>
    implements $ThingReferenceCopyWith<$Res> {
  factory _$$_ThingReferenceCopyWith(
          _$_ThingReference value, $Res Function(_$_ThingReference) then) =
      __$$_ThingReferenceCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String thingId, String groupId});
}

/// @nodoc
class __$$_ThingReferenceCopyWithImpl<$Res>
    extends _$ThingReferenceCopyWithImpl<$Res, _$_ThingReference>
    implements _$$_ThingReferenceCopyWith<$Res> {
  __$$_ThingReferenceCopyWithImpl(
      _$_ThingReference _value, $Res Function(_$_ThingReference) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? thingId = null,
    Object? groupId = null,
  }) {
    return _then(_$_ThingReference(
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
class _$_ThingReference implements _ThingReference {
  const _$_ThingReference({required this.thingId, required this.groupId});

  factory _$_ThingReference.fromJson(Map<String, dynamic> json) =>
      _$$_ThingReferenceFromJson(json);

  @override
  final String thingId;
  @override
  final String groupId;

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_ThingReference &&
            (identical(other.thingId, thingId) || other.thingId == thingId) &&
            (identical(other.groupId, groupId) || other.groupId == groupId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, thingId, groupId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$_ThingReferenceCopyWith<_$_ThingReference> get copyWith =>
      __$$_ThingReferenceCopyWithImpl<_$_ThingReference>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_ThingReferenceToJson(
      this,
    );
  }
}

abstract class _ThingReference implements ThingReference {
  const factory _ThingReference(
      {required final String thingId,
      required final String groupId}) = _$_ThingReference;

  factory _ThingReference.fromJson(Map<String, dynamic> json) =
      _$_ThingReference.fromJson;

  @override
  String get thingId;
  @override
  String get groupId;
  @override
  @JsonKey(ignore: true)
  _$$_ThingReferenceCopyWith<_$_ThingReference> get copyWith =>
      throw _privateConstructorUsedError;
}
