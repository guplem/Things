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
  String get dependentId => throw _privateConstructorUsedError; // ThingFS Id
  String get dependentGroupId =>
      throw _privateConstructorUsedError; // GroupFS Id
  String get requiredId => throw _privateConstructorUsedError; // ThingFS Id
  String get requiredGroupId =>
      throw _privateConstructorUsedError; // GroupFS Id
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
      {String dependentId,
      String dependentGroupId,
      String requiredId,
      String requiredGroupId,
      String? id});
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
    Object? dependentId = null,
    Object? dependentGroupId = null,
    Object? requiredId = null,
    Object? requiredGroupId = null,
    Object? id = freezed,
  }) {
    return _then(_value.copyWith(
      dependentId: null == dependentId
          ? _value.dependentId
          : dependentId // ignore: cast_nullable_to_non_nullable
              as String,
      dependentGroupId: null == dependentGroupId
          ? _value.dependentGroupId
          : dependentGroupId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredId: null == requiredId
          ? _value.requiredId
          : requiredId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredGroupId: null == requiredGroupId
          ? _value.requiredGroupId
          : requiredGroupId // ignore: cast_nullable_to_non_nullable
              as String,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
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
      {String dependentId,
      String dependentGroupId,
      String requiredId,
      String requiredGroupId,
      String? id});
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
    Object? dependentId = null,
    Object? dependentGroupId = null,
    Object? requiredId = null,
    Object? requiredGroupId = null,
    Object? id = freezed,
  }) {
    return _then(_$_DependencyFS(
      dependentId: null == dependentId
          ? _value.dependentId
          : dependentId // ignore: cast_nullable_to_non_nullable
              as String,
      dependentGroupId: null == dependentGroupId
          ? _value.dependentGroupId
          : dependentGroupId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredId: null == requiredId
          ? _value.requiredId
          : requiredId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredGroupId: null == requiredGroupId
          ? _value.requiredGroupId
          : requiredGroupId // ignore: cast_nullable_to_non_nullable
              as String,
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
      {required this.dependentId,
      required this.dependentGroupId,
      required this.requiredId,
      required this.requiredGroupId,
      this.id});

  factory _$_DependencyFS.fromJson(Map<String, dynamic> json) =>
      _$$_DependencyFSFromJson(json);

  @override
  final String dependentId;
// ThingFS Id
  @override
  final String dependentGroupId;
// GroupFS Id
  @override
  final String requiredId;
// ThingFS Id
  @override
  final String requiredGroupId;
// GroupFS Id
  @override
  final String? id;

  @override
  String toString() {
    return 'DependencyFS(dependentId: $dependentId, dependentGroupId: $dependentGroupId, requiredId: $requiredId, requiredGroupId: $requiredGroupId, id: $id)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_DependencyFS &&
            (identical(other.dependentId, dependentId) ||
                other.dependentId == dependentId) &&
            (identical(other.dependentGroupId, dependentGroupId) ||
                other.dependentGroupId == dependentGroupId) &&
            (identical(other.requiredId, requiredId) ||
                other.requiredId == requiredId) &&
            (identical(other.requiredGroupId, requiredGroupId) ||
                other.requiredGroupId == requiredGroupId) &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, dependentId, dependentGroupId,
      requiredId, requiredGroupId, id);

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
      {required final String dependentId,
      required final String dependentGroupId,
      required final String requiredId,
      required final String requiredGroupId,
      final String? id}) = _$_DependencyFS;

  factory _DependencyFS.fromJson(Map<String, dynamic> json) =
      _$_DependencyFS.fromJson;

  @override
  String get dependentId;
  @override // ThingFS Id
  String get dependentGroupId;
  @override // GroupFS Id
  String get requiredId;
  @override // ThingFS Id
  String get requiredGroupId;
  @override // GroupFS Id
  String? get id;
  @override
  @JsonKey(ignore: true)
  _$$_DependencyFSCopyWith<_$_DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}
