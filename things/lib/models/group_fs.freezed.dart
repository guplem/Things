// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target

part of 'group_fs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

GroupFS _$GroupFSFromJson(Map<String, dynamic> json) {
  return _GroupFS.fromJson(json);
}

/// @nodoc
mixin _$GroupFS {
  String? get id => throw _privateConstructorUsedError;
  String? get name => throw _privateConstructorUsedError;
  String? get description =>
      throw _privateConstructorUsedError; // required List<UserProfileBasicData> members,
  List<String> get members => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GroupFSCopyWith<GroupFS> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GroupFSCopyWith<$Res> {
  factory $GroupFSCopyWith(GroupFS value, $Res Function(GroupFS) then) =
      _$GroupFSCopyWithImpl<$Res>;
  $Res call(
      {String? id, String? name, String? description, List<String> members});
}

/// @nodoc
class _$GroupFSCopyWithImpl<$Res> implements $GroupFSCopyWith<$Res> {
  _$GroupFSCopyWithImpl(this._value, this._then);

  final GroupFS _value;
  // ignore: unused_field
  final $Res Function(GroupFS) _then;

  @override
  $Res call({
    Object? id = freezed,
    Object? name = freezed,
    Object? description = freezed,
    Object? members = freezed,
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
      description: description == freezed
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      members: members == freezed
          ? _value.members
          : members // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
abstract class _$$_GroupFSCopyWith<$Res> implements $GroupFSCopyWith<$Res> {
  factory _$$_GroupFSCopyWith(
          _$_GroupFS value, $Res Function(_$_GroupFS) then) =
      __$$_GroupFSCopyWithImpl<$Res>;
  @override
  $Res call(
      {String? id, String? name, String? description, List<String> members});
}

/// @nodoc
class __$$_GroupFSCopyWithImpl<$Res> extends _$GroupFSCopyWithImpl<$Res>
    implements _$$_GroupFSCopyWith<$Res> {
  __$$_GroupFSCopyWithImpl(_$_GroupFS _value, $Res Function(_$_GroupFS) _then)
      : super(_value, (v) => _then(v as _$_GroupFS));

  @override
  _$_GroupFS get _value => super._value as _$_GroupFS;

  @override
  $Res call({
    Object? id = freezed,
    Object? name = freezed,
    Object? description = freezed,
    Object? members = freezed,
  }) {
    return _then(_$_GroupFS(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: description == freezed
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      members: members == freezed
          ? _value._members
          : members // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_GroupFS with DiagnosticableTreeMixin implements _GroupFS {
  const _$_GroupFS(
      {this.id,
      this.name,
      this.description,
      required final List<String> members})
      : _members = members;

  factory _$_GroupFS.fromJson(Map<String, dynamic> json) =>
      _$$_GroupFSFromJson(json);

  @override
  final String? id;
  @override
  final String? name;
  @override
  final String? description;
// required List<UserProfileBasicData> members,
  final List<String> _members;
// required List<UserProfileBasicData> members,
  @override
  List<String> get members {
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_members);
  }

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'GroupFS(id: $id, name: $name, description: $description, members: $members)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'GroupFS'))
      ..add(DiagnosticsProperty('id', id))
      ..add(DiagnosticsProperty('name', name))
      ..add(DiagnosticsProperty('description', description))
      ..add(DiagnosticsProperty('members', members));
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_GroupFS &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality().equals(other.name, name) &&
            const DeepCollectionEquality()
                .equals(other.description, description) &&
            const DeepCollectionEquality().equals(other._members, _members));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(name),
      const DeepCollectionEquality().hash(description),
      const DeepCollectionEquality().hash(_members));

  @JsonKey(ignore: true)
  @override
  _$$_GroupFSCopyWith<_$_GroupFS> get copyWith =>
      __$$_GroupFSCopyWithImpl<_$_GroupFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_GroupFSToJson(
      this,
    );
  }
}

abstract class _GroupFS implements GroupFS {
  const factory _GroupFS(
      {final String? id,
      final String? name,
      final String? description,
      required final List<String> members}) = _$_GroupFS;

  factory _GroupFS.fromJson(Map<String, dynamic> json) = _$_GroupFS.fromJson;

  @override
  String? get id;
  @override
  String? get name;
  @override
  String? get description;
  @override // required List<UserProfileBasicData> members,
  List<String> get members;
  @override
  @JsonKey(ignore: true)
  _$$_GroupFSCopyWith<_$_GroupFS> get copyWith =>
      throw _privateConstructorUsedError;
}
