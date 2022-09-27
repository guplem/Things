// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target

part of 'user_fs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

UserFS _$UserFSFromJson(Map<String, dynamic> json) {
  return _UserFS.fromJson(json);
}

/// @nodoc
mixin _$UserFS {
  String? get id => throw _privateConstructorUsedError;
  String? get name => throw _privateConstructorUsedError;
  String? get activeThing => throw _privateConstructorUsedError;
  String get selectedGroup => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserFSCopyWith<UserFS> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserFSCopyWith<$Res> {
  factory $UserFSCopyWith(UserFS value, $Res Function(UserFS) then) =
      _$UserFSCopyWithImpl<$Res>;
  $Res call(
      {String? id, String? name, String? activeThing, String selectedGroup});
}

/// @nodoc
class _$UserFSCopyWithImpl<$Res> implements $UserFSCopyWith<$Res> {
  _$UserFSCopyWithImpl(this._value, this._then);

  final UserFS _value;
  // ignore: unused_field
  final $Res Function(UserFS) _then;

  @override
  $Res call({
    Object? id = freezed,
    Object? name = freezed,
    Object? activeThing = freezed,
    Object? selectedGroup = freezed,
  }) {
    return _then(_value.copyWith(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThing: activeThing == freezed
          ? _value.activeThing
          : activeThing // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedGroup: selectedGroup == freezed
          ? _value.selectedGroup
          : selectedGroup // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
abstract class _$$_UserFSCopyWith<$Res> implements $UserFSCopyWith<$Res> {
  factory _$$_UserFSCopyWith(_$_UserFS value, $Res Function(_$_UserFS) then) =
      __$$_UserFSCopyWithImpl<$Res>;
  @override
  $Res call(
      {String? id, String? name, String? activeThing, String selectedGroup});
}

/// @nodoc
class __$$_UserFSCopyWithImpl<$Res> extends _$UserFSCopyWithImpl<$Res>
    implements _$$_UserFSCopyWith<$Res> {
  __$$_UserFSCopyWithImpl(_$_UserFS _value, $Res Function(_$_UserFS) _then)
      : super(_value, (v) => _then(v as _$_UserFS));

  @override
  _$_UserFS get _value => super._value as _$_UserFS;

  @override
  $Res call({
    Object? id = freezed,
    Object? name = freezed,
    Object? activeThing = freezed,
    Object? selectedGroup = freezed,
  }) {
    return _then(_$_UserFS(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThing: activeThing == freezed
          ? _value.activeThing
          : activeThing // ignore: cast_nullable_to_non_nullable
              as String?,
      selectedGroup: selectedGroup == freezed
          ? _value.selectedGroup
          : selectedGroup // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_UserFS with DiagnosticableTreeMixin implements _UserFS {
  const _$_UserFS(
      {this.id, this.name, this.activeThing, required this.selectedGroup});

  factory _$_UserFS.fromJson(Map<String, dynamic> json) =>
      _$$_UserFSFromJson(json);

  @override
  final String? id;
  @override
  final String? name;
  @override
  final String? activeThing;
  @override
  final String selectedGroup;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'UserFS(id: $id, name: $name, activeThing: $activeThing, selectedGroup: $selectedGroup)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'UserFS'))
      ..add(DiagnosticsProperty('id', id))
      ..add(DiagnosticsProperty('name', name))
      ..add(DiagnosticsProperty('activeThing', activeThing))
      ..add(DiagnosticsProperty('selectedGroup', selectedGroup));
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_UserFS &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality().equals(other.name, name) &&
            const DeepCollectionEquality()
                .equals(other.activeThing, activeThing) &&
            const DeepCollectionEquality()
                .equals(other.selectedGroup, selectedGroup));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(name),
      const DeepCollectionEquality().hash(activeThing),
      const DeepCollectionEquality().hash(selectedGroup));

  @JsonKey(ignore: true)
  @override
  _$$_UserFSCopyWith<_$_UserFS> get copyWith =>
      __$$_UserFSCopyWithImpl<_$_UserFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_UserFSToJson(
      this,
    );
  }
}

abstract class _UserFS implements UserFS {
  const factory _UserFS(
      {final String? id,
      final String? name,
      final String? activeThing,
      required final String selectedGroup}) = _$_UserFS;

  factory _UserFS.fromJson(Map<String, dynamic> json) = _$_UserFS.fromJson;

  @override
  String? get id;
  @override
  String? get name;
  @override
  String? get activeThing;
  @override
  String get selectedGroup;
  @override
  @JsonKey(ignore: true)
  _$$_UserFSCopyWith<_$_UserFS> get copyWith =>
      throw _privateConstructorUsedError;
}
