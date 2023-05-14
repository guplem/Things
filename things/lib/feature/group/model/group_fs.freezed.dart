// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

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
  String get creationId => throw _privateConstructorUsedError;
  String? get name => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  Set<String> get members => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GroupFSCopyWith<GroupFS> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GroupFSCopyWith<$Res> {
  factory $GroupFSCopyWith(GroupFS value, $Res Function(GroupFS) then) =
      _$GroupFSCopyWithImpl<$Res, GroupFS>;
  @useResult
  $Res call(
      {String? id,
      String creationId,
      String? name,
      String? description,
      Set<String> members});
}

/// @nodoc
class _$GroupFSCopyWithImpl<$Res, $Val extends GroupFS>
    implements $GroupFSCopyWith<$Res> {
  _$GroupFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? creationId = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? members = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      creationId: null == creationId
          ? _value.creationId
          : creationId // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      members: null == members
          ? _value.members
          : members // ignore: cast_nullable_to_non_nullable
              as Set<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$_GroupFSCopyWith<$Res> implements $GroupFSCopyWith<$Res> {
  factory _$$_GroupFSCopyWith(
          _$_GroupFS value, $Res Function(_$_GroupFS) then) =
      __$$_GroupFSCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? id,
      String creationId,
      String? name,
      String? description,
      Set<String> members});
}

/// @nodoc
class __$$_GroupFSCopyWithImpl<$Res>
    extends _$GroupFSCopyWithImpl<$Res, _$_GroupFS>
    implements _$$_GroupFSCopyWith<$Res> {
  __$$_GroupFSCopyWithImpl(_$_GroupFS _value, $Res Function(_$_GroupFS) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? creationId = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? members = null,
  }) {
    return _then(_$_GroupFS(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      creationId: null == creationId
          ? _value.creationId
          : creationId // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      members: null == members
          ? _value._members
          : members // ignore: cast_nullable_to_non_nullable
              as Set<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_GroupFS extends _GroupFS {
  const _$_GroupFS(
      {this.id,
      this.creationId = "",
      this.name,
      this.description,
      required final Set<String> members})
      : _members = members,
        super._();

  factory _$_GroupFS.fromJson(Map<String, dynamic> json) =>
      _$$_GroupFSFromJson(json);

  @override
  final String? id;
  @override
  @JsonKey()
  final String creationId;
  @override
  final String? name;
  @override
  final String? description;
  final Set<String> _members;
  @override
  Set<String> get members {
    if (_members is EqualUnmodifiableSetView) return _members;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_members);
  }

  @override
  String toString() {
    return 'GroupFS(id: $id, creationId: $creationId, name: $name, description: $description, members: $members)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_GroupFS &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.creationId, creationId) ||
                other.creationId == creationId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality().equals(other._members, _members));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, creationId, name,
      description, const DeepCollectionEquality().hash(_members));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$_GroupFSCopyWith<_$_GroupFS> get copyWith =>
      __$$_GroupFSCopyWithImpl<_$_GroupFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_GroupFSToJson(
      this,
    );
  }
}

abstract class _GroupFS extends GroupFS {
  const factory _GroupFS(
      {final String? id,
      final String creationId,
      final String? name,
      final String? description,
      required final Set<String> members}) = _$_GroupFS;
  const _GroupFS._() : super._();

  factory _GroupFS.fromJson(Map<String, dynamic> json) = _$_GroupFS.fromJson;

  @override
  String? get id;
  @override
  String get creationId;
  @override
  String? get name;
  @override
  String? get description;
  @override
  Set<String> get members;
  @override
  @JsonKey(ignore: true)
  _$$_GroupFSCopyWith<_$_GroupFS> get copyWith =>
      throw _privateConstructorUsedError;
}
