// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dependency_fs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

DependencyFS _$DependencyFSFromJson(Map<String, dynamic> json) {
  return _DependencyFS.fromJson(json);
}

/// @nodoc
mixin _$DependencyFS {
// ignore: invalid_annotation_target
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  ThingReference get dependent =>
      throw _privateConstructorUsedError; // ignore: invalid_annotation_target
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  ThingReference get required => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DependencyFSCopyWith<DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DependencyFSCopyWith<$Res> {
  factory $DependencyFSCopyWith(
          DependencyFS value, $Res Function(DependencyFS) then) =
      _$DependencyFSCopyWithImpl<$Res, DependencyFS>;
  @useResult
  $Res call(
      {@JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          ThingReference dependent,
      @JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          ThingReference required,
      String? id});

  $ThingReferenceCopyWith<$Res> get dependent;
  $ThingReferenceCopyWith<$Res> get required;
}

/// @nodoc
class _$DependencyFSCopyWithImpl<$Res, $Val extends DependencyFS>
    implements $DependencyFSCopyWith<$Res> {
  _$DependencyFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dependent = null,
    Object? required = null,
    Object? id = freezed,
  }) {
    return _then(_value.copyWith(
      dependent: null == dependent
          ? _value.dependent
          : dependent // ignore: cast_nullable_to_non_nullable
              as ThingReference,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as ThingReference,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $ThingReferenceCopyWith<$Res> get dependent {
    return $ThingReferenceCopyWith<$Res>(_value.dependent, (value) {
      return _then(_value.copyWith(dependent: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $ThingReferenceCopyWith<$Res> get required {
    return $ThingReferenceCopyWith<$Res>(_value.required, (value) {
      return _then(_value.copyWith(required: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$_DependencyFSCopyWith<$Res>
    implements $DependencyFSCopyWith<$Res> {
  factory _$$_DependencyFSCopyWith(
          _$_DependencyFS value, $Res Function(_$_DependencyFS) then) =
      __$$_DependencyFSCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          ThingReference dependent,
      @JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          ThingReference required,
      String? id});

  @override
  $ThingReferenceCopyWith<$Res> get dependent;
  @override
  $ThingReferenceCopyWith<$Res> get required;
}

/// @nodoc
class __$$_DependencyFSCopyWithImpl<$Res>
    extends _$DependencyFSCopyWithImpl<$Res, _$_DependencyFS>
    implements _$$_DependencyFSCopyWith<$Res> {
  __$$_DependencyFSCopyWithImpl(
      _$_DependencyFS _value, $Res Function(_$_DependencyFS) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dependent = null,
    Object? required = null,
    Object? id = freezed,
  }) {
    return _then(_$_DependencyFS(
      dependent: null == dependent
          ? _value.dependent
          : dependent // ignore: cast_nullable_to_non_nullable
              as ThingReference,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as ThingReference,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_DependencyFS implements _DependencyFS {
  const _$_DependencyFS(
      {@JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          required this.dependent,
      @JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          required this.required,
      this.id});

  factory _$_DependencyFS.fromJson(Map<String, dynamic> json) =>
      _$$_DependencyFSFromJson(json);

// ignore: invalid_annotation_target
  @override
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  final ThingReference dependent;
// ignore: invalid_annotation_target
  @override
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  final ThingReference required;
  @override
  final String? id;

  @override
  String toString() {
    return 'DependencyFS(dependent: $dependent, required: $required, id: $id)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_DependencyFS &&
            (identical(other.dependent, dependent) ||
                other.dependent == dependent) &&
            (identical(other.required, required) ||
                other.required == required) &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, dependent, required, id);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$_DependencyFSCopyWith<_$_DependencyFS> get copyWith =>
      __$$_DependencyFSCopyWithImpl<_$_DependencyFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_DependencyFSToJson(
      this,
    );
  }
}

abstract class _DependencyFS implements DependencyFS {
  const factory _DependencyFS(
      {@JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          required final ThingReference dependent,
      @JsonKey(fromJson: DependencyFS.thingReferenceFromJson, toJson: DependencyFS.thingReferenceToJson)
          required final ThingReference required,
      final String? id}) = _$_DependencyFS;

  factory _DependencyFS.fromJson(Map<String, dynamic> json) =
      _$_DependencyFS.fromJson;

  @override // ignore: invalid_annotation_target
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  ThingReference get dependent;
  @override // ignore: invalid_annotation_target
  @JsonKey(
      fromJson: DependencyFS.thingReferenceFromJson,
      toJson: DependencyFS.thingReferenceToJson)
  ThingReference get required;
  @override
  String? get id;
  @override
  @JsonKey(ignore: true)
  _$$_DependencyFSCopyWith<_$_DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}
