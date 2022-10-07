// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target

part of 'user_profile_basic_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

UserProfileBasicData _$UserProfileBasicDataFromJson(Map<String, dynamic> json) {
  return _UserProfileBasicData.fromJson(json);
}

/// @nodoc
mixin _$UserProfileBasicData {
  String? get name => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  String? get photoUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserProfileBasicDataCopyWith<UserProfileBasicData> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserProfileBasicDataCopyWith<$Res> {
  factory $UserProfileBasicDataCopyWith(UserProfileBasicData value,
          $Res Function(UserProfileBasicData) then) =
      _$UserProfileBasicDataCopyWithImpl<$Res>;
  $Res call({String? name, String id, String? photoUrl});
}

/// @nodoc
class _$UserProfileBasicDataCopyWithImpl<$Res>
    implements $UserProfileBasicDataCopyWith<$Res> {
  _$UserProfileBasicDataCopyWithImpl(this._value, this._then);

  final UserProfileBasicData _value;
  // ignore: unused_field
  final $Res Function(UserProfileBasicData) _then;

  @override
  $Res call({
    Object? name = freezed,
    Object? id = freezed,
    Object? photoUrl = freezed,
  }) {
    return _then(_value.copyWith(
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: photoUrl == freezed
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
abstract class _$$_UserProfileBasicDataCopyWith<$Res>
    implements $UserProfileBasicDataCopyWith<$Res> {
  factory _$$_UserProfileBasicDataCopyWith(_$_UserProfileBasicData value,
          $Res Function(_$_UserProfileBasicData) then) =
      __$$_UserProfileBasicDataCopyWithImpl<$Res>;
  @override
  $Res call({String? name, String id, String? photoUrl});
}

/// @nodoc
class __$$_UserProfileBasicDataCopyWithImpl<$Res>
    extends _$UserProfileBasicDataCopyWithImpl<$Res>
    implements _$$_UserProfileBasicDataCopyWith<$Res> {
  __$$_UserProfileBasicDataCopyWithImpl(_$_UserProfileBasicData _value,
      $Res Function(_$_UserProfileBasicData) _then)
      : super(_value, (v) => _then(v as _$_UserProfileBasicData));

  @override
  _$_UserProfileBasicData get _value => super._value as _$_UserProfileBasicData;

  @override
  $Res call({
    Object? name = freezed,
    Object? id = freezed,
    Object? photoUrl = freezed,
  }) {
    return _then(_$_UserProfileBasicData(
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      photoUrl: photoUrl == freezed
          ? _value.photoUrl
          : photoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_UserProfileBasicData
    with DiagnosticableTreeMixin
    implements _UserProfileBasicData {
  const _$_UserProfileBasicData({this.name, required this.id, this.photoUrl});

  factory _$_UserProfileBasicData.fromJson(Map<String, dynamic> json) =>
      _$$_UserProfileBasicDataFromJson(json);

  @override
  final String? name;
  @override
  final String id;
  @override
  final String? photoUrl;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'UserProfileBasicData(name: $name, id: $id, photoUrl: $photoUrl)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'UserProfileBasicData'))
      ..add(DiagnosticsProperty('name', name))
      ..add(DiagnosticsProperty('id', id))
      ..add(DiagnosticsProperty('photoUrl', photoUrl));
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_UserProfileBasicData &&
            const DeepCollectionEquality().equals(other.name, name) &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality().equals(other.photoUrl, photoUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(name),
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(photoUrl));

  @JsonKey(ignore: true)
  @override
  _$$_UserProfileBasicDataCopyWith<_$_UserProfileBasicData> get copyWith =>
      __$$_UserProfileBasicDataCopyWithImpl<_$_UserProfileBasicData>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_UserProfileBasicDataToJson(
      this,
    );
  }
}

abstract class _UserProfileBasicData implements UserProfileBasicData {
  const factory _UserProfileBasicData(
      {final String? name,
      required final String id,
      final String? photoUrl}) = _$_UserProfileBasicData;

  factory _UserProfileBasicData.fromJson(Map<String, dynamic> json) =
      _$_UserProfileBasicData.fromJson;

  @override
  String? get name;
  @override
  String get id;
  @override
  String? get photoUrl;
  @override
  @JsonKey(ignore: true)
  _$$_UserProfileBasicDataCopyWith<_$_UserProfileBasicData> get copyWith =>
      throw _privateConstructorUsedError;
}
