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
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DependencyFS _$DependencyFSFromJson(Map<String, dynamic> json) {
  return _DependencyFS.fromJson(json);
}

/// @nodoc
mixin _$DependencyFS {
  ThingRef get dependent => throw _privateConstructorUsedError;
  ThingRef get required => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;

  /// Serializes this DependencyFS to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DependencyFSCopyWith<DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DependencyFSCopyWith<$Res> {
  factory $DependencyFSCopyWith(
          DependencyFS value, $Res Function(DependencyFS) then) =
      _$DependencyFSCopyWithImpl<$Res, DependencyFS>;
  @useResult
  $Res call({ThingRef dependent, ThingRef required, String? id});

  $ThingRefCopyWith<$Res> get dependent;
  $ThingRefCopyWith<$Res> get required;
}

/// @nodoc
class _$DependencyFSCopyWithImpl<$Res, $Val extends DependencyFS>
    implements $DependencyFSCopyWith<$Res> {
  _$DependencyFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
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
              as ThingRef,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as ThingRef,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ThingRefCopyWith<$Res> get dependent {
    return $ThingRefCopyWith<$Res>(_value.dependent, (value) {
      return _then(_value.copyWith(dependent: value) as $Val);
    });
  }

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ThingRefCopyWith<$Res> get required {
    return $ThingRefCopyWith<$Res>(_value.required, (value) {
      return _then(_value.copyWith(required: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DependencyFSImplCopyWith<$Res>
    implements $DependencyFSCopyWith<$Res> {
  factory _$$DependencyFSImplCopyWith(
          _$DependencyFSImpl value, $Res Function(_$DependencyFSImpl) then) =
      __$$DependencyFSImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({ThingRef dependent, ThingRef required, String? id});

  @override
  $ThingRefCopyWith<$Res> get dependent;
  @override
  $ThingRefCopyWith<$Res> get required;
}

/// @nodoc
class __$$DependencyFSImplCopyWithImpl<$Res>
    extends _$DependencyFSCopyWithImpl<$Res, _$DependencyFSImpl>
    implements _$$DependencyFSImplCopyWith<$Res> {
  __$$DependencyFSImplCopyWithImpl(
      _$DependencyFSImpl _value, $Res Function(_$DependencyFSImpl) _then)
      : super(_value, _then);

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dependent = null,
    Object? required = null,
    Object? id = freezed,
  }) {
    return _then(_$DependencyFSImpl(
      dependent: null == dependent
          ? _value.dependent
          : dependent // ignore: cast_nullable_to_non_nullable
              as ThingRef,
      required: null == required
          ? _value.required
          : required // ignore: cast_nullable_to_non_nullable
              as ThingRef,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DependencyFSImpl implements _DependencyFS {
  const _$DependencyFSImpl(
      {required this.dependent, required this.required, this.id});

  factory _$DependencyFSImpl.fromJson(Map<String, dynamic> json) =>
      _$$DependencyFSImplFromJson(json);

  @override
  final ThingRef dependent;
  @override
  final ThingRef required;
  @override
  final String? id;

  @override
  String toString() {
    return 'DependencyFS(dependent: $dependent, required: $required, id: $id)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DependencyFSImpl &&
            (identical(other.dependent, dependent) ||
                other.dependent == dependent) &&
            (identical(other.required, required) ||
                other.required == required) &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, dependent, required, id);

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DependencyFSImplCopyWith<_$DependencyFSImpl> get copyWith =>
      __$$DependencyFSImplCopyWithImpl<_$DependencyFSImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DependencyFSImplToJson(
      this,
    );
  }
}

abstract class _DependencyFS implements DependencyFS {
  const factory _DependencyFS(
      {required final ThingRef dependent,
      required final ThingRef required,
      final String? id}) = _$DependencyFSImpl;

  factory _DependencyFS.fromJson(Map<String, dynamic> json) =
      _$DependencyFSImpl.fromJson;

  @override
  ThingRef get dependent;
  @override
  ThingRef get required;
  @override
  String? get id;

  /// Create a copy of DependencyFS
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DependencyFSImplCopyWith<_$DependencyFSImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
