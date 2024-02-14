// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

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
  String? get activeThing =>
      throw _privateConstructorUsedError; // ID of the active thing
  String? get activeThingGroup =>
      throw _privateConstructorUsedError; // ID of the group of the active thing
  String? get displayName => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get photoURL => throw _privateConstructorUsedError;
  int get materialVersion => throw _privateConstructorUsedError;
  bool? get useLightMode =>
      throw _privateConstructorUsedError; // If null, it means "system"
  int get colorSelected => throw _privateConstructorUsedError;
  DateTime? get sessionStart => throw _privateConstructorUsedError;
  DateTime? get activeThingSetDate => throw _privateConstructorUsedError;
  Duration? get sessionDuration => throw _privateConstructorUsedError;
  Set<String> get avoidedGroups => throw _privateConstructorUsedError;
  WeeklySchedule? get calendarWeeklySchedule =>
      throw _privateConstructorUsedError;
  DateTime? get calendarStartDate => throw _privateConstructorUsedError;
  int get daysUntilAutomaticDeletionOfFinalizedThings =>
      throw _privateConstructorUsedError;
  int get daysUntilPermanentDeletionOfDeletedThings =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UserFSCopyWith<UserFS> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserFSCopyWith<$Res> {
  factory $UserFSCopyWith(UserFS value, $Res Function(UserFS) then) =
      _$UserFSCopyWithImpl<$Res, UserFS>;
  @useResult
  $Res call(
      {String? id,
      String? activeThing,
      String? activeThingGroup,
      String? displayName,
      String? email,
      String? photoURL,
      int materialVersion,
      bool? useLightMode,
      int colorSelected,
      DateTime? sessionStart,
      DateTime? activeThingSetDate,
      Duration? sessionDuration,
      Set<String> avoidedGroups,
      WeeklySchedule? calendarWeeklySchedule,
      DateTime? calendarStartDate,
      int daysUntilAutomaticDeletionOfFinalizedThings,
      int daysUntilPermanentDeletionOfDeletedThings});
}

/// @nodoc
class _$UserFSCopyWithImpl<$Res, $Val extends UserFS>
    implements $UserFSCopyWith<$Res> {
  _$UserFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? activeThing = freezed,
    Object? activeThingGroup = freezed,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? photoURL = freezed,
    Object? materialVersion = null,
    Object? useLightMode = freezed,
    Object? colorSelected = null,
    Object? sessionStart = freezed,
    Object? activeThingSetDate = freezed,
    Object? sessionDuration = freezed,
    Object? avoidedGroups = null,
    Object? calendarWeeklySchedule = freezed,
    Object? calendarStartDate = freezed,
    Object? daysUntilAutomaticDeletionOfFinalizedThings = null,
    Object? daysUntilPermanentDeletionOfDeletedThings = null,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThing: freezed == activeThing
          ? _value.activeThing
          : activeThing // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThingGroup: freezed == activeThingGroup
          ? _value.activeThingGroup
          : activeThingGroup // ignore: cast_nullable_to_non_nullable
              as String?,
      displayName: freezed == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      photoURL: freezed == photoURL
          ? _value.photoURL
          : photoURL // ignore: cast_nullable_to_non_nullable
              as String?,
      materialVersion: null == materialVersion
          ? _value.materialVersion
          : materialVersion // ignore: cast_nullable_to_non_nullable
              as int,
      useLightMode: freezed == useLightMode
          ? _value.useLightMode
          : useLightMode // ignore: cast_nullable_to_non_nullable
              as bool?,
      colorSelected: null == colorSelected
          ? _value.colorSelected
          : colorSelected // ignore: cast_nullable_to_non_nullable
              as int,
      sessionStart: freezed == sessionStart
          ? _value.sessionStart
          : sessionStart // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      activeThingSetDate: freezed == activeThingSetDate
          ? _value.activeThingSetDate
          : activeThingSetDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      sessionDuration: freezed == sessionDuration
          ? _value.sessionDuration
          : sessionDuration // ignore: cast_nullable_to_non_nullable
              as Duration?,
      avoidedGroups: null == avoidedGroups
          ? _value.avoidedGroups
          : avoidedGroups // ignore: cast_nullable_to_non_nullable
              as Set<String>,
      calendarWeeklySchedule: freezed == calendarWeeklySchedule
          ? _value.calendarWeeklySchedule
          : calendarWeeklySchedule // ignore: cast_nullable_to_non_nullable
              as WeeklySchedule?,
      calendarStartDate: freezed == calendarStartDate
          ? _value.calendarStartDate
          : calendarStartDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      daysUntilAutomaticDeletionOfFinalizedThings: null ==
              daysUntilAutomaticDeletionOfFinalizedThings
          ? _value.daysUntilAutomaticDeletionOfFinalizedThings
          : daysUntilAutomaticDeletionOfFinalizedThings // ignore: cast_nullable_to_non_nullable
              as int,
      daysUntilPermanentDeletionOfDeletedThings: null ==
              daysUntilPermanentDeletionOfDeletedThings
          ? _value.daysUntilPermanentDeletionOfDeletedThings
          : daysUntilPermanentDeletionOfDeletedThings // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$_UserFSCopyWith<$Res> implements $UserFSCopyWith<$Res> {
  factory _$$_UserFSCopyWith(_$_UserFS value, $Res Function(_$_UserFS) then) =
      __$$_UserFSCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? id,
      String? activeThing,
      String? activeThingGroup,
      String? displayName,
      String? email,
      String? photoURL,
      int materialVersion,
      bool? useLightMode,
      int colorSelected,
      DateTime? sessionStart,
      DateTime? activeThingSetDate,
      Duration? sessionDuration,
      Set<String> avoidedGroups,
      WeeklySchedule? calendarWeeklySchedule,
      DateTime? calendarStartDate,
      int daysUntilAutomaticDeletionOfFinalizedThings,
      int daysUntilPermanentDeletionOfDeletedThings});
}

/// @nodoc
class __$$_UserFSCopyWithImpl<$Res>
    extends _$UserFSCopyWithImpl<$Res, _$_UserFS>
    implements _$$_UserFSCopyWith<$Res> {
  __$$_UserFSCopyWithImpl(_$_UserFS _value, $Res Function(_$_UserFS) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? activeThing = freezed,
    Object? activeThingGroup = freezed,
    Object? displayName = freezed,
    Object? email = freezed,
    Object? photoURL = freezed,
    Object? materialVersion = null,
    Object? useLightMode = freezed,
    Object? colorSelected = null,
    Object? sessionStart = freezed,
    Object? activeThingSetDate = freezed,
    Object? sessionDuration = freezed,
    Object? avoidedGroups = null,
    Object? calendarWeeklySchedule = freezed,
    Object? calendarStartDate = freezed,
    Object? daysUntilAutomaticDeletionOfFinalizedThings = null,
    Object? daysUntilPermanentDeletionOfDeletedThings = null,
  }) {
    return _then(_$_UserFS(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThing: freezed == activeThing
          ? _value.activeThing
          : activeThing // ignore: cast_nullable_to_non_nullable
              as String?,
      activeThingGroup: freezed == activeThingGroup
          ? _value.activeThingGroup
          : activeThingGroup // ignore: cast_nullable_to_non_nullable
              as String?,
      displayName: freezed == displayName
          ? _value.displayName
          : displayName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      photoURL: freezed == photoURL
          ? _value.photoURL
          : photoURL // ignore: cast_nullable_to_non_nullable
              as String?,
      materialVersion: null == materialVersion
          ? _value.materialVersion
          : materialVersion // ignore: cast_nullable_to_non_nullable
              as int,
      useLightMode: freezed == useLightMode
          ? _value.useLightMode
          : useLightMode // ignore: cast_nullable_to_non_nullable
              as bool?,
      colorSelected: null == colorSelected
          ? _value.colorSelected
          : colorSelected // ignore: cast_nullable_to_non_nullable
              as int,
      sessionStart: freezed == sessionStart
          ? _value.sessionStart
          : sessionStart // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      activeThingSetDate: freezed == activeThingSetDate
          ? _value.activeThingSetDate
          : activeThingSetDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      sessionDuration: freezed == sessionDuration
          ? _value.sessionDuration
          : sessionDuration // ignore: cast_nullable_to_non_nullable
              as Duration?,
      avoidedGroups: null == avoidedGroups
          ? _value._avoidedGroups
          : avoidedGroups // ignore: cast_nullable_to_non_nullable
              as Set<String>,
      calendarWeeklySchedule: freezed == calendarWeeklySchedule
          ? _value.calendarWeeklySchedule
          : calendarWeeklySchedule // ignore: cast_nullable_to_non_nullable
              as WeeklySchedule?,
      calendarStartDate: freezed == calendarStartDate
          ? _value.calendarStartDate
          : calendarStartDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      daysUntilAutomaticDeletionOfFinalizedThings: null ==
              daysUntilAutomaticDeletionOfFinalizedThings
          ? _value.daysUntilAutomaticDeletionOfFinalizedThings
          : daysUntilAutomaticDeletionOfFinalizedThings // ignore: cast_nullable_to_non_nullable
              as int,
      daysUntilPermanentDeletionOfDeletedThings: null ==
              daysUntilPermanentDeletionOfDeletedThings
          ? _value.daysUntilPermanentDeletionOfDeletedThings
          : daysUntilPermanentDeletionOfDeletedThings // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_UserFS extends _UserFS {
  const _$_UserFS(
      {this.id,
      this.activeThing,
      this.activeThingGroup,
      this.displayName,
      this.email,
      this.photoURL,
      this.materialVersion = 3,
      this.useLightMode,
      this.colorSelected = 0xFF009688,
      this.sessionStart,
      this.activeThingSetDate,
      this.sessionDuration,
      final Set<String> avoidedGroups = const {},
      this.calendarWeeklySchedule,
      this.calendarStartDate,
      this.daysUntilAutomaticDeletionOfFinalizedThings = 7,
      this.daysUntilPermanentDeletionOfDeletedThings = 30})
      : _avoidedGroups = avoidedGroups,
        super._();

  factory _$_UserFS.fromJson(Map<String, dynamic> json) =>
      _$$_UserFSFromJson(json);

  @override
  final String? id;
  @override
  final String? activeThing;
// ID of the active thing
  @override
  final String? activeThingGroup;
// ID of the group of the active thing
  @override
  final String? displayName;
  @override
  final String? email;
  @override
  final String? photoURL;
  @override
  @JsonKey()
  final int materialVersion;
  @override
  final bool? useLightMode;
// If null, it means "system"
  @override
  @JsonKey()
  final int colorSelected;
  @override
  final DateTime? sessionStart;
  @override
  final DateTime? activeThingSetDate;
  @override
  final Duration? sessionDuration;
  final Set<String> _avoidedGroups;
  @override
  @JsonKey()
  Set<String> get avoidedGroups {
    if (_avoidedGroups is EqualUnmodifiableSetView) return _avoidedGroups;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_avoidedGroups);
  }

  @override
  final WeeklySchedule? calendarWeeklySchedule;
  @override
  final DateTime? calendarStartDate;
  @override
  @JsonKey()
  final int daysUntilAutomaticDeletionOfFinalizedThings;
  @override
  @JsonKey()
  final int daysUntilPermanentDeletionOfDeletedThings;

  @override
  String toString() {
    return 'UserFS(id: $id, activeThing: $activeThing, activeThingGroup: $activeThingGroup, displayName: $displayName, email: $email, photoURL: $photoURL, materialVersion: $materialVersion, useLightMode: $useLightMode, colorSelected: $colorSelected, sessionStart: $sessionStart, activeThingSetDate: $activeThingSetDate, sessionDuration: $sessionDuration, avoidedGroups: $avoidedGroups, calendarWeeklySchedule: $calendarWeeklySchedule, calendarStartDate: $calendarStartDate, daysUntilAutomaticDeletionOfFinalizedThings: $daysUntilAutomaticDeletionOfFinalizedThings, daysUntilPermanentDeletionOfDeletedThings: $daysUntilPermanentDeletionOfDeletedThings)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_UserFS &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.activeThing, activeThing) ||
                other.activeThing == activeThing) &&
            (identical(other.activeThingGroup, activeThingGroup) ||
                other.activeThingGroup == activeThingGroup) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.photoURL, photoURL) ||
                other.photoURL == photoURL) &&
            (identical(other.materialVersion, materialVersion) ||
                other.materialVersion == materialVersion) &&
            (identical(other.useLightMode, useLightMode) ||
                other.useLightMode == useLightMode) &&
            (identical(other.colorSelected, colorSelected) ||
                other.colorSelected == colorSelected) &&
            (identical(other.sessionStart, sessionStart) ||
                other.sessionStart == sessionStart) &&
            (identical(other.activeThingSetDate, activeThingSetDate) ||
                other.activeThingSetDate == activeThingSetDate) &&
            (identical(other.sessionDuration, sessionDuration) ||
                other.sessionDuration == sessionDuration) &&
            const DeepCollectionEquality()
                .equals(other._avoidedGroups, _avoidedGroups) &&
            (identical(other.calendarWeeklySchedule, calendarWeeklySchedule) ||
                other.calendarWeeklySchedule == calendarWeeklySchedule) &&
            (identical(other.calendarStartDate, calendarStartDate) ||
                other.calendarStartDate == calendarStartDate) &&
            (identical(other.daysUntilAutomaticDeletionOfFinalizedThings,
                    daysUntilAutomaticDeletionOfFinalizedThings) ||
                other.daysUntilAutomaticDeletionOfFinalizedThings ==
                    daysUntilAutomaticDeletionOfFinalizedThings) &&
            (identical(other.daysUntilPermanentDeletionOfDeletedThings,
                    daysUntilPermanentDeletionOfDeletedThings) ||
                other.daysUntilPermanentDeletionOfDeletedThings ==
                    daysUntilPermanentDeletionOfDeletedThings));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      activeThing,
      activeThingGroup,
      displayName,
      email,
      photoURL,
      materialVersion,
      useLightMode,
      colorSelected,
      sessionStart,
      activeThingSetDate,
      sessionDuration,
      const DeepCollectionEquality().hash(_avoidedGroups),
      calendarWeeklySchedule,
      calendarStartDate,
      daysUntilAutomaticDeletionOfFinalizedThings,
      daysUntilPermanentDeletionOfDeletedThings);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$_UserFSCopyWith<_$_UserFS> get copyWith =>
      __$$_UserFSCopyWithImpl<_$_UserFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_UserFSToJson(
      this,
    );
  }
}

abstract class _UserFS extends UserFS {
  const factory _UserFS(
      {final String? id,
      final String? activeThing,
      final String? activeThingGroup,
      final String? displayName,
      final String? email,
      final String? photoURL,
      final int materialVersion,
      final bool? useLightMode,
      final int colorSelected,
      final DateTime? sessionStart,
      final DateTime? activeThingSetDate,
      final Duration? sessionDuration,
      final Set<String> avoidedGroups,
      final WeeklySchedule? calendarWeeklySchedule,
      final DateTime? calendarStartDate,
      final int daysUntilAutomaticDeletionOfFinalizedThings,
      final int daysUntilPermanentDeletionOfDeletedThings}) = _$_UserFS;
  const _UserFS._() : super._();

  factory _UserFS.fromJson(Map<String, dynamic> json) = _$_UserFS.fromJson;

  @override
  String? get id;
  @override
  String? get activeThing;
  @override // ID of the active thing
  String? get activeThingGroup;
  @override // ID of the group of the active thing
  String? get displayName;
  @override
  String? get email;
  @override
  String? get photoURL;
  @override
  int get materialVersion;
  @override
  bool? get useLightMode;
  @override // If null, it means "system"
  int get colorSelected;
  @override
  DateTime? get sessionStart;
  @override
  DateTime? get activeThingSetDate;
  @override
  Duration? get sessionDuration;
  @override
  Set<String> get avoidedGroups;
  @override
  WeeklySchedule? get calendarWeeklySchedule;
  @override
  DateTime? get calendarStartDate;
  @override
  int get daysUntilAutomaticDeletionOfFinalizedThings;
  @override
  int get daysUntilPermanentDeletionOfDeletedThings;
  @override
  @JsonKey(ignore: true)
  _$$_UserFSCopyWith<_$_UserFS> get copyWith =>
      throw _privateConstructorUsedError;
}
