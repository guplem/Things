// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target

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
  String? get id => throw _privateConstructorUsedError;
  String get dependentId => throw _privateConstructorUsedError; // ThingFS Id
  String get dependentGroupId =>
      throw _privateConstructorUsedError; // GroupFS Id
  String get requiredId => throw _privateConstructorUsedError; // ThingFS Id
  String get requiredGroupId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DependencyFSCopyWith<DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DependencyFSCopyWith<$Res> {
  factory $DependencyFSCopyWith(
          DependencyFS value, $Res Function(DependencyFS) then) =
      _$DependencyFSCopyWithImpl<$Res>;
  $Res call(
      {String? id,
      String dependentId,
      String dependentGroupId,
      String requiredId,
      String requiredGroupId});
}

/// @nodoc
class _$DependencyFSCopyWithImpl<$Res> implements $DependencyFSCopyWith<$Res> {
  _$DependencyFSCopyWithImpl(this._value, this._then);

  final DependencyFS _value;
  // ignore: unused_field
  final $Res Function(DependencyFS) _then;

  @override
  $Res call({
    Object? id = freezed,
    Object? dependentId = freezed,
    Object? dependentGroupId = freezed,
    Object? requiredId = freezed,
    Object? requiredGroupId = freezed,
  }) {
    return _then(_value.copyWith(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      dependentId: dependentId == freezed
          ? _value.dependentId
          : dependentId // ignore: cast_nullable_to_non_nullable
              as String,
      dependentGroupId: dependentGroupId == freezed
          ? _value.dependentGroupId
          : dependentGroupId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredId: requiredId == freezed
          ? _value.requiredId
          : requiredId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredGroupId: requiredGroupId == freezed
          ? _value.requiredGroupId
          : requiredGroupId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
abstract class _$$_DependencyFSCopyWith<$Res>
    implements $DependencyFSCopyWith<$Res> {
  factory _$$_DependencyFSCopyWith(
          _$_DependencyFS value, $Res Function(_$_DependencyFS) then) =
      __$$_DependencyFSCopyWithImpl<$Res>;
  @override
  $Res call(
      {String? id,
      String dependentId,
      String dependentGroupId,
      String requiredId,
      String requiredGroupId});
}

/// @nodoc
class __$$_DependencyFSCopyWithImpl<$Res>
    extends _$DependencyFSCopyWithImpl<$Res>
    implements _$$_DependencyFSCopyWith<$Res> {
  __$$_DependencyFSCopyWithImpl(
      _$_DependencyFS _value, $Res Function(_$_DependencyFS) _then)
      : super(_value, (v) => _then(v as _$_DependencyFS));

  @override
  _$_DependencyFS get _value => super._value as _$_DependencyFS;

  @override
  $Res call({
    Object? id = freezed,
    Object? dependentId = freezed,
    Object? dependentGroupId = freezed,
    Object? requiredId = freezed,
    Object? requiredGroupId = freezed,
  }) {
    return _then(_$_DependencyFS(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      dependentId: dependentId == freezed
          ? _value.dependentId
          : dependentId // ignore: cast_nullable_to_non_nullable
              as String,
      dependentGroupId: dependentGroupId == freezed
          ? _value.dependentGroupId
          : dependentGroupId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredId: requiredId == freezed
          ? _value.requiredId
          : requiredId // ignore: cast_nullable_to_non_nullable
              as String,
      requiredGroupId: requiredGroupId == freezed
          ? _value.requiredGroupId
          : requiredGroupId // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_DependencyFS with DiagnosticableTreeMixin implements _DependencyFS {
  const _$_DependencyFS(
      {this.id,
      required this.dependentId,
      required this.dependentGroupId,
      required this.requiredId,
      required this.requiredGroupId});

  factory _$_DependencyFS.fromJson(Map<String, dynamic> json) =>
      _$$_DependencyFSFromJson(json);

  @override
  final String? id;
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

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'DependencyFS(id: $id, dependentId: $dependentId, dependentGroupId: $dependentGroupId, requiredId: $requiredId, requiredGroupId: $requiredGroupId)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'DependencyFS'))
      ..add(DiagnosticsProperty('id', id))
      ..add(DiagnosticsProperty('dependentId', dependentId))
      ..add(DiagnosticsProperty('dependentGroupId', dependentGroupId))
      ..add(DiagnosticsProperty('requiredId', requiredId))
      ..add(DiagnosticsProperty('requiredGroupId', requiredGroupId));
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_DependencyFS &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality()
                .equals(other.dependentId, dependentId) &&
            const DeepCollectionEquality()
                .equals(other.dependentGroupId, dependentGroupId) &&
            const DeepCollectionEquality()
                .equals(other.requiredId, requiredId) &&
            const DeepCollectionEquality()
                .equals(other.requiredGroupId, requiredGroupId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(dependentId),
      const DeepCollectionEquality().hash(dependentGroupId),
      const DeepCollectionEquality().hash(requiredId),
      const DeepCollectionEquality().hash(requiredGroupId));

  @JsonKey(ignore: true)
  @override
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
      {final String? id,
      required final String dependentId,
      required final String dependentGroupId,
      required final String requiredId,
      required final String requiredGroupId}) = _$_DependencyFS;

  factory _DependencyFS.fromJson(Map<String, dynamic> json) =
      _$_DependencyFS.fromJson;

  @override
  String? get id;
  @override
  String get dependentId;
  @override // ThingFS Id
  String get dependentGroupId;
  @override // GroupFS Id
  String get requiredId;
  @override // ThingFS Id
  String get requiredGroupId;
  @override
  @JsonKey(ignore: true)
  _$$_DependencyFSCopyWith<_$_DependencyFS> get copyWith =>
      throw _privateConstructorUsedError;
}
