// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'thing_fs.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

ThingFS _$ThingFSFromJson(Map<String, dynamic> json) {
  return _ThingFS.fromJson(json);
}

/// @nodoc
mixin _$ThingFS {
  String? get id => throw _privateConstructorUsedError;
  String get creationId => throw _privateConstructorUsedError;
  String get groupId =>
      throw _privateConstructorUsedError; // Not stored in database, only for use in the front-end
  String? get name => throw _privateConstructorUsedError;
  String? get description =>
      throw _privateConstructorUsedError; // DateTime? completionDate,
  List<DateTime> get completionDates => throw _privateConstructorUsedError;
  DateTime? get deletionDate => throw _privateConstructorUsedError;
  DateTime? get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate =>
      throw _privateConstructorUsedError; // ignore: invalid_annotation_target
  @JsonKey(
      fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
  WeeklySchedule get weeklySchedule => throw _privateConstructorUsedError;
  double get priority => throw _privateConstructorUsedError;
  DateTime? get lastRejection => throw _privateConstructorUsedError;
  Duration? get durationMin => throw _privateConstructorUsedError;
  Duration? get durationMax => throw _privateConstructorUsedError;
  int get repetitions =>
      throw _privateConstructorUsedError; // How many times should be done (repetitions per given unit)
  TimePeriod get repetitionsUnit =>
      throw _privateConstructorUsedError; // The time period in which it should be done [repetitions] times
  int get wait =>
      throw _privateConstructorUsedError; // How much time(s), after it is completed, must pass before it can be recommended again
  TimePeriod get waitUnit => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ThingFSCopyWith<ThingFS> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ThingFSCopyWith<$Res> {
  factory $ThingFSCopyWith(ThingFS value, $Res Function(ThingFS) then) =
      _$ThingFSCopyWithImpl<$Res, ThingFS>;
  @useResult
  $Res call(
      {String? id,
      String creationId,
      String groupId,
      String? name,
      String? description,
      List<DateTime> completionDates,
      DateTime? deletionDate,
      DateTime? startDate,
      DateTime? endDate,
      @JsonKey(fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
          WeeklySchedule weeklySchedule,
      double priority,
      DateTime? lastRejection,
      Duration? durationMin,
      Duration? durationMax,
      int repetitions,
      TimePeriod repetitionsUnit,
      int wait,
      TimePeriod waitUnit});
}

/// @nodoc
class _$ThingFSCopyWithImpl<$Res, $Val extends ThingFS>
    implements $ThingFSCopyWith<$Res> {
  _$ThingFSCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? creationId = null,
    Object? groupId = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? completionDates = null,
    Object? deletionDate = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? weeklySchedule = null,
    Object? priority = null,
    Object? lastRejection = freezed,
    Object? durationMin = freezed,
    Object? durationMax = freezed,
    Object? repetitions = null,
    Object? repetitionsUnit = null,
    Object? wait = null,
    Object? waitUnit = null,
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
      groupId: null == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      completionDates: null == completionDates
          ? _value.completionDates
          : completionDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      deletionDate: freezed == deletionDate
          ? _value.deletionDate
          : deletionDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      weeklySchedule: null == weeklySchedule
          ? _value.weeklySchedule
          : weeklySchedule // ignore: cast_nullable_to_non_nullable
              as WeeklySchedule,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as double,
      lastRejection: freezed == lastRejection
          ? _value.lastRejection
          : lastRejection // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      durationMin: freezed == durationMin
          ? _value.durationMin
          : durationMin // ignore: cast_nullable_to_non_nullable
              as Duration?,
      durationMax: freezed == durationMax
          ? _value.durationMax
          : durationMax // ignore: cast_nullable_to_non_nullable
              as Duration?,
      repetitions: null == repetitions
          ? _value.repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as int,
      repetitionsUnit: null == repetitionsUnit
          ? _value.repetitionsUnit
          : repetitionsUnit // ignore: cast_nullable_to_non_nullable
              as TimePeriod,
      wait: null == wait
          ? _value.wait
          : wait // ignore: cast_nullable_to_non_nullable
              as int,
      waitUnit: null == waitUnit
          ? _value.waitUnit
          : waitUnit // ignore: cast_nullable_to_non_nullable
              as TimePeriod,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$_ThingFSCopyWith<$Res> implements $ThingFSCopyWith<$Res> {
  factory _$$_ThingFSCopyWith(
          _$_ThingFS value, $Res Function(_$_ThingFS) then) =
      __$$_ThingFSCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? id,
      String creationId,
      String groupId,
      String? name,
      String? description,
      List<DateTime> completionDates,
      DateTime? deletionDate,
      DateTime? startDate,
      DateTime? endDate,
      @JsonKey(fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
          WeeklySchedule weeklySchedule,
      double priority,
      DateTime? lastRejection,
      Duration? durationMin,
      Duration? durationMax,
      int repetitions,
      TimePeriod repetitionsUnit,
      int wait,
      TimePeriod waitUnit});
}

/// @nodoc
class __$$_ThingFSCopyWithImpl<$Res>
    extends _$ThingFSCopyWithImpl<$Res, _$_ThingFS>
    implements _$$_ThingFSCopyWith<$Res> {
  __$$_ThingFSCopyWithImpl(_$_ThingFS _value, $Res Function(_$_ThingFS) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? creationId = null,
    Object? groupId = null,
    Object? name = freezed,
    Object? description = freezed,
    Object? completionDates = null,
    Object? deletionDate = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? weeklySchedule = null,
    Object? priority = null,
    Object? lastRejection = freezed,
    Object? durationMin = freezed,
    Object? durationMax = freezed,
    Object? repetitions = null,
    Object? repetitionsUnit = null,
    Object? wait = null,
    Object? waitUnit = null,
  }) {
    return _then(_$_ThingFS(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      creationId: null == creationId
          ? _value.creationId
          : creationId // ignore: cast_nullable_to_non_nullable
              as String,
      groupId: null == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      completionDates: null == completionDates
          ? _value._completionDates
          : completionDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      deletionDate: freezed == deletionDate
          ? _value.deletionDate
          : deletionDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      weeklySchedule: null == weeklySchedule
          ? _value.weeklySchedule
          : weeklySchedule // ignore: cast_nullable_to_non_nullable
              as WeeklySchedule,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as double,
      lastRejection: freezed == lastRejection
          ? _value.lastRejection
          : lastRejection // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      durationMin: freezed == durationMin
          ? _value.durationMin
          : durationMin // ignore: cast_nullable_to_non_nullable
              as Duration?,
      durationMax: freezed == durationMax
          ? _value.durationMax
          : durationMax // ignore: cast_nullable_to_non_nullable
              as Duration?,
      repetitions: null == repetitions
          ? _value.repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as int,
      repetitionsUnit: null == repetitionsUnit
          ? _value.repetitionsUnit
          : repetitionsUnit // ignore: cast_nullable_to_non_nullable
              as TimePeriod,
      wait: null == wait
          ? _value.wait
          : wait // ignore: cast_nullable_to_non_nullable
              as int,
      waitUnit: null == waitUnit
          ? _value.waitUnit
          : waitUnit // ignore: cast_nullable_to_non_nullable
              as TimePeriod,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_ThingFS extends _ThingFS {
  const _$_ThingFS(
      {this.id,
      this.creationId = "",
      required this.groupId,
      this.name,
      this.description,
      final List<DateTime> completionDates = const [],
      this.deletionDate,
      this.startDate,
      this.endDate,
      @JsonKey(fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
          this.weeklySchedule = const WeeklySchedule(),
      this.priority = 0.5,
      this.lastRejection,
      this.durationMin,
      this.durationMax,
      this.repetitions = 1,
      this.repetitionsUnit = TimePeriod.total,
      this.wait = 0,
      this.waitUnit = TimePeriod.minute})
      : _completionDates = completionDates,
        super._();

  factory _$_ThingFS.fromJson(Map<String, dynamic> json) =>
      _$$_ThingFSFromJson(json);

  @override
  final String? id;
  @override
  @JsonKey()
  final String creationId;
  @override
  final String groupId;
// Not stored in database, only for use in the front-end
  @override
  final String? name;
  @override
  final String? description;
// DateTime? completionDate,
  final List<DateTime> _completionDates;
// DateTime? completionDate,
  @override
  @JsonKey()
  List<DateTime> get completionDates {
    if (_completionDates is EqualUnmodifiableListView) return _completionDates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completionDates);
  }

  @override
  final DateTime? deletionDate;
  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;
// ignore: invalid_annotation_target
  @override
  @JsonKey(
      fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
  final WeeklySchedule weeklySchedule;
  @override
  @JsonKey()
  final double priority;
  @override
  final DateTime? lastRejection;
  @override
  final Duration? durationMin;
  @override
  final Duration? durationMax;
  @override
  @JsonKey()
  final int repetitions;
// How many times should be done (repetitions per given unit)
  @override
  @JsonKey()
  final TimePeriod repetitionsUnit;
// The time period in which it should be done [repetitions] times
  @override
  @JsonKey()
  final int wait;
// How much time(s), after it is completed, must pass before it can be recommended again
  @override
  @JsonKey()
  final TimePeriod waitUnit;

  @override
  String toString() {
    return 'ThingFS(id: $id, creationId: $creationId, groupId: $groupId, name: $name, description: $description, completionDates: $completionDates, deletionDate: $deletionDate, startDate: $startDate, endDate: $endDate, weeklySchedule: $weeklySchedule, priority: $priority, lastRejection: $lastRejection, durationMin: $durationMin, durationMax: $durationMax, repetitions: $repetitions, repetitionsUnit: $repetitionsUnit, wait: $wait, waitUnit: $waitUnit)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$_ThingFS &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.creationId, creationId) ||
                other.creationId == creationId) &&
            (identical(other.groupId, groupId) || other.groupId == groupId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other._completionDates, _completionDates) &&
            (identical(other.deletionDate, deletionDate) ||
                other.deletionDate == deletionDate) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.weeklySchedule, weeklySchedule) ||
                other.weeklySchedule == weeklySchedule) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.lastRejection, lastRejection) ||
                other.lastRejection == lastRejection) &&
            (identical(other.durationMin, durationMin) ||
                other.durationMin == durationMin) &&
            (identical(other.durationMax, durationMax) ||
                other.durationMax == durationMax) &&
            (identical(other.repetitions, repetitions) ||
                other.repetitions == repetitions) &&
            (identical(other.repetitionsUnit, repetitionsUnit) ||
                other.repetitionsUnit == repetitionsUnit) &&
            (identical(other.wait, wait) || other.wait == wait) &&
            (identical(other.waitUnit, waitUnit) ||
                other.waitUnit == waitUnit));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      creationId,
      groupId,
      name,
      description,
      const DeepCollectionEquality().hash(_completionDates),
      deletionDate,
      startDate,
      endDate,
      weeklySchedule,
      priority,
      lastRejection,
      durationMin,
      durationMax,
      repetitions,
      repetitionsUnit,
      wait,
      waitUnit);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$_ThingFSCopyWith<_$_ThingFS> get copyWith =>
      __$$_ThingFSCopyWithImpl<_$_ThingFS>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_ThingFSToJson(
      this,
    );
  }
}

abstract class _ThingFS extends ThingFS {
  const factory _ThingFS(
      {final String? id,
      final String creationId,
      required final String groupId,
      final String? name,
      final String? description,
      final List<DateTime> completionDates,
      final DateTime? deletionDate,
      final DateTime? startDate,
      final DateTime? endDate,
      @JsonKey(fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
          final WeeklySchedule weeklySchedule,
      final double priority,
      final DateTime? lastRejection,
      final Duration? durationMin,
      final Duration? durationMax,
      final int repetitions,
      final TimePeriod repetitionsUnit,
      final int wait,
      final TimePeriod waitUnit}) = _$_ThingFS;
  const _ThingFS._() : super._();

  factory _ThingFS.fromJson(Map<String, dynamic> json) = _$_ThingFS.fromJson;

  @override
  String? get id;
  @override
  String get creationId;
  @override
  String get groupId;
  @override // Not stored in database, only for use in the front-end
  String? get name;
  @override
  String? get description;
  @override // DateTime? completionDate,
  List<DateTime> get completionDates;
  @override
  DateTime? get deletionDate;
  @override
  DateTime? get startDate;
  @override
  DateTime? get endDate;
  @override // ignore: invalid_annotation_target
  @JsonKey(
      fromJson: WeeklySchedule.fromJsonItem, toJson: WeeklySchedule.itemToJson)
  WeeklySchedule get weeklySchedule;
  @override
  double get priority;
  @override
  DateTime? get lastRejection;
  @override
  Duration? get durationMin;
  @override
  Duration? get durationMax;
  @override
  int get repetitions;
  @override // How many times should be done (repetitions per given unit)
  TimePeriod get repetitionsUnit;
  @override // The time period in which it should be done [repetitions] times
  int get wait;
  @override // How much time(s), after it is completed, must pass before it can be recommended again
  TimePeriod get waitUnit;
  @override
  @JsonKey(ignore: true)
  _$$_ThingFSCopyWith<_$_ThingFS> get copyWith =>
      throw _privateConstructorUsedError;
}
