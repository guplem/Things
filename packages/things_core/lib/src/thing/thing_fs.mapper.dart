// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'thing_fs.dart';

class ThingFSMapper extends SubClassMapperBase<ThingFS> {
  ThingFSMapper._();

  static ThingFSMapper? _instance;
  static ThingFSMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ThingFSMapper._());
      FirestoreDocumentMapper.ensureInitialized().addSubMapper(_instance!);
      MapperContainer.globals.useAll([DurationMapper()]);
      WeeklyScheduleMapper.ensureInitialized();
      TimePeriodMapper.ensureInitialized();
      DependencyMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ThingFS';

  static String? _$id(ThingFS v) => v.id;
  static const Field<ThingFS, String> _f$id = Field('id', _$id, opt: true);
  static String _$creationId(ThingFS v) => v.creationId;
  static const Field<ThingFS, String> _f$creationId = Field(
    'creationId',
    _$creationId,
    opt: true,
    def: "",
  );
  static String _$groupId(ThingFS v) => v.groupId;
  static const Field<ThingFS, String> _f$groupId = Field('groupId', _$groupId);
  static String? _$name(ThingFS v) => v.name;
  static const Field<ThingFS, String> _f$name = Field(
    'name',
    _$name,
    opt: true,
  );
  static String? _$description(ThingFS v) => v.description;
  static const Field<ThingFS, String> _f$description = Field(
    'description',
    _$description,
    opt: true,
  );
  static List<DateTime> _$completionDates(ThingFS v) => v.completionDates;
  static const Field<ThingFS, List<DateTime>> _f$completionDates = Field(
    'completionDates',
    _$completionDates,
    opt: true,
    def: const [],
  );
  static DateTime? _$deletionDate(ThingFS v) => v.deletionDate;
  static const Field<ThingFS, DateTime> _f$deletionDate = Field(
    'deletionDate',
    _$deletionDate,
    opt: true,
  );
  static DateTime? _$startDate(ThingFS v) => v.startDate;
  static const Field<ThingFS, DateTime> _f$startDate = Field(
    'startDate',
    _$startDate,
    opt: true,
  );
  static DateTime? _$finishDate(ThingFS v) => v.finishDate;
  static const Field<ThingFS, DateTime> _f$finishDate = Field(
    'finishDate',
    _$finishDate,
    opt: true,
  );
  static WeeklySchedule? _$weeklySchedule(ThingFS v) => v.weeklySchedule;
  static const Field<ThingFS, WeeklySchedule> _f$weeklySchedule = Field(
    'weeklySchedule',
    _$weeklySchedule,
    opt: true,
  );
  static double _$importance(ThingFS v) => v.importance;
  static const Field<ThingFS, double> _f$importance = Field(
    'importance',
    _$importance,
    opt: true,
    def: 2 / 3,
  );
  static Set<String> _$needs(ThingFS v) => v.needs;
  static const Field<ThingFS, Set<String>> _f$needs = Field(
    'needs',
    _$needs,
    opt: true,
    def: const {},
  );
  static DateTime? _$lastRejection(ThingFS v) => v.lastRejection;
  static const Field<ThingFS, DateTime> _f$lastRejection = Field(
    'lastRejection',
    _$lastRejection,
    opt: true,
  );
  static Duration _$durationMin(ThingFS v) => v.durationMin;
  static const Field<ThingFS, Duration> _f$durationMin = Field(
    'durationMin',
    _$durationMin,
    opt: true,
    def: Duration.zero,
  );
  static Duration _$durationMax(ThingFS v) => v.durationMax;
  static const Field<ThingFS, Duration> _f$durationMax = Field(
    'durationMax',
    _$durationMax,
    opt: true,
    def: const Duration(minutes: 5),
  );
  static int _$repetitions(ThingFS v) => v.repetitions;
  static const Field<ThingFS, int> _f$repetitions = Field(
    'repetitions',
    _$repetitions,
    opt: true,
    def: 1,
  );
  static TimePeriod _$repetitionsUnit(ThingFS v) => v.repetitionsUnit;
  static const Field<ThingFS, TimePeriod> _f$repetitionsUnit = Field(
    'repetitionsUnit',
    _$repetitionsUnit,
    opt: true,
    def: TimePeriod.total,
  );
  static int _$wait(ThingFS v) => v.wait;
  static const Field<ThingFS, int> _f$wait = Field(
    'wait',
    _$wait,
    opt: true,
    def: 0,
  );
  static TimePeriod _$waitUnit(ThingFS v) => v.waitUnit;
  static const Field<ThingFS, TimePeriod> _f$waitUnit = Field(
    'waitUnit',
    _$waitUnit,
    opt: true,
    def: TimePeriod.day,
  );
  static Set<Dependency> _$dependencies(ThingFS v) => v.dependencies;
  static const Field<ThingFS, Set<Dependency>> _f$dependencies = Field(
    'dependencies',
    _$dependencies,
    opt: true,
    def: const {},
  );
  static DateTime? _$lastUpdateOfDependants(ThingFS v) =>
      v.lastUpdateOfDependants;
  static const Field<ThingFS, DateTime> _f$lastUpdateOfDependants = Field(
    'lastUpdateOfDependants',
    _$lastUpdateOfDependants,
    opt: true,
  );
  static DateTime? _$updateDate(ThingFS v) => v.updateDate;
  static const Field<ThingFS, DateTime> _f$updateDate = Field(
    'updateDate',
    _$updateDate,
    opt: true,
  );

  @override
  final MappableFields<ThingFS> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
    #groupId: _f$groupId,
    #name: _f$name,
    #description: _f$description,
    #completionDates: _f$completionDates,
    #deletionDate: _f$deletionDate,
    #startDate: _f$startDate,
    #finishDate: _f$finishDate,
    #weeklySchedule: _f$weeklySchedule,
    #importance: _f$importance,
    #needs: _f$needs,
    #lastRejection: _f$lastRejection,
    #durationMin: _f$durationMin,
    #durationMax: _f$durationMax,
    #repetitions: _f$repetitions,
    #repetitionsUnit: _f$repetitionsUnit,
    #wait: _f$wait,
    #waitUnit: _f$waitUnit,
    #dependencies: _f$dependencies,
    #lastUpdateOfDependants: _f$lastUpdateOfDependants,
    #updateDate: _f$updateDate,
  };

  @override
  final String discriminatorKey = 'documentType';
  @override
  final dynamic discriminatorValue = "Thing";
  @override
  late final ClassMapperBase superMapper =
      FirestoreDocumentMapper.ensureInitialized();

  static ThingFS _instantiate(DecodingData data) {
    return ThingFS(
      id: data.dec(_f$id),
      creationId: data.dec(_f$creationId),
      groupId: data.dec(_f$groupId),
      name: data.dec(_f$name),
      description: data.dec(_f$description),
      completionDates: data.dec(_f$completionDates),
      deletionDate: data.dec(_f$deletionDate),
      startDate: data.dec(_f$startDate),
      finishDate: data.dec(_f$finishDate),
      weeklySchedule: data.dec(_f$weeklySchedule),
      importance: data.dec(_f$importance),
      needs: data.dec(_f$needs),
      lastRejection: data.dec(_f$lastRejection),
      durationMin: data.dec(_f$durationMin),
      durationMax: data.dec(_f$durationMax),
      repetitions: data.dec(_f$repetitions),
      repetitionsUnit: data.dec(_f$repetitionsUnit),
      wait: data.dec(_f$wait),
      waitUnit: data.dec(_f$waitUnit),
      dependencies: data.dec(_f$dependencies),
      lastUpdateOfDependants: data.dec(_f$lastUpdateOfDependants),
      updateDate: data.dec(_f$updateDate),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ThingFS fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ThingFS>(map);
  }

  static ThingFS fromJson(String json) {
    return ensureInitialized().decodeJson<ThingFS>(json);
  }
}

mixin ThingFSMappable {
  String toJson() {
    return ThingFSMapper.ensureInitialized().encodeJson<ThingFS>(
      this as ThingFS,
    );
  }

  Map<String, dynamic> toMap() {
    return ThingFSMapper.ensureInitialized().encodeMap<ThingFS>(
      this as ThingFS,
    );
  }

  ThingFSCopyWith<ThingFS, ThingFS, ThingFS> get copyWith =>
      _ThingFSCopyWithImpl<ThingFS, ThingFS>(
        this as ThingFS,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ThingFSMapper.ensureInitialized().stringifyValue(this as ThingFS);
  }

  @override
  bool operator ==(Object other) {
    return ThingFSMapper.ensureInitialized().equalsValue(
      this as ThingFS,
      other,
    );
  }

  @override
  int get hashCode {
    return ThingFSMapper.ensureInitialized().hashValue(this as ThingFS);
  }
}

extension ThingFSValueCopy<$R, $Out> on ObjectCopyWith<$R, ThingFS, $Out> {
  ThingFSCopyWith<$R, ThingFS, $Out> get $asThingFS =>
      $base.as((v, t, t2) => _ThingFSCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ThingFSCopyWith<$R, $In extends ThingFS, $Out>
    implements FirestoreDocumentCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, DateTime, ObjectCopyWith<$R, DateTime, DateTime>>
  get completionDates;
  WeeklyScheduleCopyWith<$R, WeeklySchedule, WeeklySchedule>?
  get weeklySchedule;
  @override
  $R call({
    String? id,
    String? creationId,
    String? groupId,
    String? name,
    String? description,
    List<DateTime>? completionDates,
    DateTime? deletionDate,
    DateTime? startDate,
    DateTime? finishDate,
    WeeklySchedule? weeklySchedule,
    double? importance,
    Set<String>? needs,
    DateTime? lastRejection,
    Duration? durationMin,
    Duration? durationMax,
    int? repetitions,
    TimePeriod? repetitionsUnit,
    int? wait,
    TimePeriod? waitUnit,
    Set<Dependency>? dependencies,
    DateTime? lastUpdateOfDependants,
    DateTime? updateDate,
  });
  ThingFSCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ThingFSCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ThingFS, $Out>
    implements ThingFSCopyWith<$R, ThingFS, $Out> {
  _ThingFSCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ThingFS> $mapper =
      ThingFSMapper.ensureInitialized();
  @override
  ListCopyWith<$R, DateTime, ObjectCopyWith<$R, DateTime, DateTime>>
  get completionDates => ListCopyWith(
    $value.completionDates,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(completionDates: v),
  );
  @override
  WeeklyScheduleCopyWith<$R, WeeklySchedule, WeeklySchedule>?
  get weeklySchedule =>
      $value.weeklySchedule?.copyWith.$chain((v) => call(weeklySchedule: v));
  @override
  $R call({
    Object? id = $none,
    String? creationId,
    String? groupId,
    Object? name = $none,
    Object? description = $none,
    List<DateTime>? completionDates,
    Object? deletionDate = $none,
    Object? startDate = $none,
    Object? finishDate = $none,
    Object? weeklySchedule = $none,
    double? importance,
    Set<String>? needs,
    Object? lastRejection = $none,
    Duration? durationMin,
    Duration? durationMax,
    int? repetitions,
    TimePeriod? repetitionsUnit,
    int? wait,
    TimePeriod? waitUnit,
    Set<Dependency>? dependencies,
    Object? lastUpdateOfDependants = $none,
    Object? updateDate = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (creationId != null) #creationId: creationId,
      if (groupId != null) #groupId: groupId,
      if (name != $none) #name: name,
      if (description != $none) #description: description,
      if (completionDates != null) #completionDates: completionDates,
      if (deletionDate != $none) #deletionDate: deletionDate,
      if (startDate != $none) #startDate: startDate,
      if (finishDate != $none) #finishDate: finishDate,
      if (weeklySchedule != $none) #weeklySchedule: weeklySchedule,
      if (importance != null) #importance: importance,
      if (needs != null) #needs: needs,
      if (lastRejection != $none) #lastRejection: lastRejection,
      if (durationMin != null) #durationMin: durationMin,
      if (durationMax != null) #durationMax: durationMax,
      if (repetitions != null) #repetitions: repetitions,
      if (repetitionsUnit != null) #repetitionsUnit: repetitionsUnit,
      if (wait != null) #wait: wait,
      if (waitUnit != null) #waitUnit: waitUnit,
      if (dependencies != null) #dependencies: dependencies,
      if (lastUpdateOfDependants != $none)
        #lastUpdateOfDependants: lastUpdateOfDependants,
      if (updateDate != $none) #updateDate: updateDate,
    }),
  );
  @override
  ThingFS $make(CopyWithData data) => ThingFS(
    id: data.get(#id, or: $value.id),
    creationId: data.get(#creationId, or: $value.creationId),
    groupId: data.get(#groupId, or: $value.groupId),
    name: data.get(#name, or: $value.name),
    description: data.get(#description, or: $value.description),
    completionDates: data.get(#completionDates, or: $value.completionDates),
    deletionDate: data.get(#deletionDate, or: $value.deletionDate),
    startDate: data.get(#startDate, or: $value.startDate),
    finishDate: data.get(#finishDate, or: $value.finishDate),
    weeklySchedule: data.get(#weeklySchedule, or: $value.weeklySchedule),
    importance: data.get(#importance, or: $value.importance),
    needs: data.get(#needs, or: $value.needs),
    lastRejection: data.get(#lastRejection, or: $value.lastRejection),
    durationMin: data.get(#durationMin, or: $value.durationMin),
    durationMax: data.get(#durationMax, or: $value.durationMax),
    repetitions: data.get(#repetitions, or: $value.repetitions),
    repetitionsUnit: data.get(#repetitionsUnit, or: $value.repetitionsUnit),
    wait: data.get(#wait, or: $value.wait),
    waitUnit: data.get(#waitUnit, or: $value.waitUnit),
    dependencies: data.get(#dependencies, or: $value.dependencies),
    lastUpdateOfDependants: data.get(
      #lastUpdateOfDependants,
      or: $value.lastUpdateOfDependants,
    ),
    updateDate: data.get(#updateDate, or: $value.updateDate),
  );

  @override
  ThingFSCopyWith<$R2, ThingFS, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ThingFSCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

