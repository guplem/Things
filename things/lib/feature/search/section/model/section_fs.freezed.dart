// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'section_fs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SectionFS _$SectionFSFromJson(Map<String, dynamic> json) {
  return _SectionFS.fromJson(json);
}

/// @nodoc
mixin _$SectionFS {
  String? get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get sortIndex => throw _privateConstructorUsedError;
  int get group => throw _privateConstructorUsedError;
  bool get enabled => throw _privateConstructorUsedError;
  SectionType get type => throw _privateConstructorUsedError;
  SectionOf get sectionOf => throw _privateConstructorUsedError;
  String? get sectionOfId => throw _privateConstructorUsedError;
  double? get sectionOfMax => throw _privateConstructorUsedError;
  double? get sectionOfMin => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false, includeFromJson: false)
  int? get displayedNumber => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false, includeFromJson: false)
  Set<ThingFS>? get matchingThings => throw _privateConstructorUsedError;
  @JsonKey(includeToJson: false, includeFromJson: false)
  bool get invalidCache => throw _privateConstructorUsedError;

  /// Serializes this SectionFS to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SectionFS
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SectionFSCopyWith<SectionFS> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SectionFSCopyWith<$Res> {
  factory $SectionFSCopyWith(SectionFS value, $Res Function(SectionFS) then) =
      _$SectionFSCopyWithImpl<$Res, SectionFS>;
  @useResult
  $Res call(
      {String? id,
      String name,
      int sortIndex,
      int group,
      bool enabled,
      SectionType type,
      SectionOf sectionOf,
      String? sectionOfId,
      double? sectionOfMax,
      double? sectionOfMin,
      @JsonKey(includeToJson: false, includeFromJson: false)
      int? displayedNumber,
      @JsonKey(includeToJson: false, includeFromJson: false)
      Set<ThingFS>? matchingThings,
      @JsonKey(includeToJson: false, includeFromJson: false)
      bool invalidCache});
}

/// @nodoc
class _$SectionFSCopyWithImpl<$Res, $Val extends SectionFS>
    implements $SectionFSCopyWith<$Res> {
  _$SectionFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SectionFS
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? name = null,
    Object? sortIndex = null,
    Object? group = null,
    Object? enabled = null,
    Object? type = null,
    Object? sectionOf = null,
    Object? sectionOfId = freezed,
    Object? sectionOfMax = freezed,
    Object? sectionOfMin = freezed,
    Object? displayedNumber = freezed,
    Object? matchingThings = freezed,
    Object? invalidCache = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sortIndex: null == sortIndex
          ? _value.sortIndex
          : sortIndex // ignore: cast_nullable_to_non_nullable
              as int,
      group: null == group
          ? _value.group
          : group // ignore: cast_nullable_to_non_nullable
              as int,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as SectionType,
      sectionOf: null == sectionOf
          ? _value.sectionOf
          : sectionOf // ignore: cast_nullable_to_non_nullable
              as SectionOf,
      sectionOfId: freezed == sectionOfId
          ? _value.sectionOfId
          : sectionOfId // ignore: cast_nullable_to_non_nullable
              as String?,
      sectionOfMax: freezed == sectionOfMax
          ? _value.sectionOfMax
          : sectionOfMax // ignore: cast_nullable_to_non_nullable
              as double?,
      sectionOfMin: freezed == sectionOfMin
          ? _value.sectionOfMin
          : sectionOfMin // ignore: cast_nullable_to_non_nullable
              as double?,
      displayedNumber: freezed == displayedNumber
          ? _value.displayedNumber
          : displayedNumber // ignore: cast_nullable_to_non_nullable
              as int?,
      matchingThings: freezed == matchingThings
          ? _value.matchingThings
          : matchingThings // ignore: cast_nullable_to_non_nullable
              as Set<ThingFS>?,
      invalidCache: null == invalidCache
          ? _value.invalidCache
          : invalidCache // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SectionFSImplCopyWith<$Res>
    implements $SectionFSCopyWith<$Res> {
  factory _$$SectionFSImplCopyWith(
          _$SectionFSImpl value, $Res Function(_$SectionFSImpl) then) =
      __$$SectionFSImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? id,
      String name,
      int sortIndex,
      int group,
      bool enabled,
      SectionType type,
      SectionOf sectionOf,
      String? sectionOfId,
      double? sectionOfMax,
      double? sectionOfMin,
      @JsonKey(includeToJson: false, includeFromJson: false)
      int? displayedNumber,
      @JsonKey(includeToJson: false, includeFromJson: false)
      Set<ThingFS>? matchingThings,
      @JsonKey(includeToJson: false, includeFromJson: false)
      bool invalidCache});
}

/// @nodoc
class __$$SectionFSImplCopyWithImpl<$Res>
    extends _$SectionFSCopyWithImpl<$Res, _$SectionFSImpl>
    implements _$$SectionFSImplCopyWith<$Res> {
  __$$SectionFSImplCopyWithImpl(
      _$SectionFSImpl _value, $Res Function(_$SectionFSImpl) _then)
      : super(_value, _then);

  /// Create a copy of SectionFS
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? name = null,
    Object? sortIndex = null,
    Object? group = null,
    Object? enabled = null,
    Object? type = null,
    Object? sectionOf = null,
    Object? sectionOfId = freezed,
    Object? sectionOfMax = freezed,
    Object? sectionOfMin = freezed,
    Object? displayedNumber = freezed,
    Object? matchingThings = freezed,
    Object? invalidCache = null,
  }) {
    return _then(_$SectionFSImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sortIndex: null == sortIndex
          ? _value.sortIndex
          : sortIndex // ignore: cast_nullable_to_non_nullable
              as int,
      group: null == group
          ? _value.group
          : group // ignore: cast_nullable_to_non_nullable
              as int,
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as SectionType,
      sectionOf: null == sectionOf
          ? _value.sectionOf
          : sectionOf // ignore: cast_nullable_to_non_nullable
              as SectionOf,
      sectionOfId: freezed == sectionOfId
          ? _value.sectionOfId
          : sectionOfId // ignore: cast_nullable_to_non_nullable
              as String?,
      sectionOfMax: freezed == sectionOfMax
          ? _value.sectionOfMax
          : sectionOfMax // ignore: cast_nullable_to_non_nullable
              as double?,
      sectionOfMin: freezed == sectionOfMin
          ? _value.sectionOfMin
          : sectionOfMin // ignore: cast_nullable_to_non_nullable
              as double?,
      displayedNumber: freezed == displayedNumber
          ? _value.displayedNumber
          : displayedNumber // ignore: cast_nullable_to_non_nullable
              as int?,
      matchingThings: freezed == matchingThings
          ? _value._matchingThings
          : matchingThings // ignore: cast_nullable_to_non_nullable
              as Set<ThingFS>?,
      invalidCache: null == invalidCache
          ? _value.invalidCache
          : invalidCache // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SectionFSImpl extends _SectionFS {
  const _$SectionFSImpl(
      {this.id,
      this.name = "Section",
      this.sortIndex = 0,
      this.group = -1,
      this.enabled = true,
      this.type = SectionType.filter,
      this.sectionOf = SectionOf.type,
      this.sectionOfId,
      this.sectionOfMax,
      this.sectionOfMin,
      @JsonKey(includeToJson: false, includeFromJson: false)
      this.displayedNumber,
      @JsonKey(includeToJson: false, includeFromJson: false)
      final Set<ThingFS>? matchingThings,
      @JsonKey(includeToJson: false, includeFromJson: false)
      this.invalidCache = true})
      : _matchingThings = matchingThings,
        super._();

  factory _$SectionFSImpl.fromJson(Map<String, dynamic> json) =>
      _$$SectionFSImplFromJson(json);

  @override
  final String? id;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final int sortIndex;
  @override
  @JsonKey()
  final int group;
  @override
  @JsonKey()
  final bool enabled;
  @override
  @JsonKey()
  final SectionType type;
  @override
  @JsonKey()
  final SectionOf sectionOf;
  @override
  final String? sectionOfId;
  @override
  final double? sectionOfMax;
  @override
  final double? sectionOfMin;
  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  final int? displayedNumber;
  final Set<ThingFS>? _matchingThings;
  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  Set<ThingFS>? get matchingThings {
    final value = _matchingThings;
    if (value == null) return null;
    if (_matchingThings is EqualUnmodifiableSetView) return _matchingThings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(value);
  }

  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  final bool invalidCache;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SectionFSImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.sortIndex, sortIndex) ||
                other.sortIndex == sortIndex) &&
            (identical(other.group, group) || other.group == group) &&
            (identical(other.enabled, enabled) || other.enabled == enabled) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.sectionOf, sectionOf) ||
                other.sectionOf == sectionOf) &&
            (identical(other.sectionOfId, sectionOfId) ||
                other.sectionOfId == sectionOfId) &&
            (identical(other.sectionOfMax, sectionOfMax) ||
                other.sectionOfMax == sectionOfMax) &&
            (identical(other.sectionOfMin, sectionOfMin) ||
                other.sectionOfMin == sectionOfMin) &&
            (identical(other.displayedNumber, displayedNumber) ||
                other.displayedNumber == displayedNumber) &&
            const DeepCollectionEquality()
                .equals(other._matchingThings, _matchingThings) &&
            (identical(other.invalidCache, invalidCache) ||
                other.invalidCache == invalidCache));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      sortIndex,
      group,
      enabled,
      type,
      sectionOf,
      sectionOfId,
      sectionOfMax,
      sectionOfMin,
      displayedNumber,
      const DeepCollectionEquality().hash(_matchingThings),
      invalidCache);

  /// Create a copy of SectionFS
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SectionFSImplCopyWith<_$SectionFSImpl> get copyWith =>
      __$$SectionFSImplCopyWithImpl<_$SectionFSImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SectionFSImplToJson(
      this,
    );
  }
}

abstract class _SectionFS extends SectionFS {
  const factory _SectionFS(
      {final String? id,
      final String name,
      final int sortIndex,
      final int group,
      final bool enabled,
      final SectionType type,
      final SectionOf sectionOf,
      final String? sectionOfId,
      final double? sectionOfMax,
      final double? sectionOfMin,
      @JsonKey(includeToJson: false, includeFromJson: false)
      final int? displayedNumber,
      @JsonKey(includeToJson: false, includeFromJson: false)
      final Set<ThingFS>? matchingThings,
      @JsonKey(includeToJson: false, includeFromJson: false)
      final bool invalidCache}) = _$SectionFSImpl;
  const _SectionFS._() : super._();

  factory _SectionFS.fromJson(Map<String, dynamic> json) =
      _$SectionFSImpl.fromJson;

  @override
  String? get id;
  @override
  String get name;
  @override
  int get sortIndex;
  @override
  int get group;
  @override
  bool get enabled;
  @override
  SectionType get type;
  @override
  SectionOf get sectionOf;
  @override
  String? get sectionOfId;
  @override
  double? get sectionOfMax;
  @override
  double? get sectionOfMin;
  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  int? get displayedNumber;
  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  Set<ThingFS>? get matchingThings;
  @override
  @JsonKey(includeToJson: false, includeFromJson: false)
  bool get invalidCache;

  /// Create a copy of SectionFS
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SectionFSImplCopyWith<_$SectionFSImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
