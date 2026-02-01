// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'user_fs.dart';

class UserFSMapper extends SubClassMapperBase<UserFS> {
  UserFSMapper._();

  static UserFSMapper? _instance;
  static UserFSMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = UserFSMapper._());
      FirestoreDocumentMapper.ensureInitialized().addSubMapper(_instance!);
      WeeklyScheduleMapper.ensureInitialized();
      GroupAvoidanceTypeMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'UserFS';

  static String? _$id(UserFS v) => v.id;
  static const Field<UserFS, String> _f$id = Field('id', _$id, opt: true);
  static String _$creationId(UserFS v) => v.creationId;
  static const Field<UserFS, String> _f$creationId = Field(
    'creationId',
    _$creationId,
    opt: true,
    def: "",
  );
  static String? _$activeThing(UserFS v) => v.activeThing;
  static const Field<UserFS, String> _f$activeThing = Field(
    'activeThing',
    _$activeThing,
    opt: true,
  );
  static String? _$activeThingGroup(UserFS v) => v.activeThingGroup;
  static const Field<UserFS, String> _f$activeThingGroup = Field(
    'activeThingGroup',
    _$activeThingGroup,
    opt: true,
  );
  static String? _$displayName(UserFS v) => v.displayName;
  static const Field<UserFS, String> _f$displayName = Field(
    'displayName',
    _$displayName,
    opt: true,
  );
  static String? _$email(UserFS v) => v.email;
  static const Field<UserFS, String> _f$email = Field(
    'email',
    _$email,
    opt: true,
  );
  static String? _$photoURL(UserFS v) => v.photoURL;
  static const Field<UserFS, String> _f$photoURL = Field(
    'photoURL',
    _$photoURL,
    opt: true,
  );
  static int _$materialVersion(UserFS v) => v.materialVersion;
  static const Field<UserFS, int> _f$materialVersion = Field(
    'materialVersion',
    _$materialVersion,
    opt: true,
    def: 3,
  );
  static bool? _$useLightMode(UserFS v) => v.useLightMode;
  static const Field<UserFS, bool> _f$useLightMode = Field(
    'useLightMode',
    _$useLightMode,
    opt: true,
  );
  static int _$colorSelected(UserFS v) => v.colorSelected;
  static const Field<UserFS, int> _f$colorSelected = Field(
    'colorSelected',
    _$colorSelected,
    opt: true,
    def: 0xFF009688,
  );
  static DateTime? _$sessionStart(UserFS v) => v.sessionStart;
  static const Field<UserFS, DateTime> _f$sessionStart = Field(
    'sessionStart',
    _$sessionStart,
    opt: true,
  );
  static DateTime? _$activeThingSetDate(UserFS v) => v.activeThingSetDate;
  static const Field<UserFS, DateTime> _f$activeThingSetDate = Field(
    'activeThingSetDate',
    _$activeThingSetDate,
    opt: true,
  );
  static Duration? _$sessionDuration(UserFS v) => v.sessionDuration;
  static const Field<UserFS, Duration> _f$sessionDuration = Field(
    'sessionDuration',
    _$sessionDuration,
    opt: true,
  );
  static Set<String> _$avoidedGroups(UserFS v) => v.avoidedGroups;
  static const Field<UserFS, Set<String>> _f$avoidedGroups = Field(
    'avoidedGroups',
    _$avoidedGroups,
    opt: true,
    def: const {},
  );
  static WeeklySchedule? _$calendarWeeklySchedule(UserFS v) =>
      v.calendarWeeklySchedule;
  static const Field<UserFS, WeeklySchedule> _f$calendarWeeklySchedule = Field(
    'calendarWeeklySchedule',
    _$calendarWeeklySchedule,
    opt: true,
  );
  static DateTime? _$calendarStartDate(UserFS v) => v.calendarStartDate;
  static const Field<UserFS, DateTime> _f$calendarStartDate = Field(
    'calendarStartDate',
    _$calendarStartDate,
    opt: true,
  );
  static int _$daysUntilAutomaticDeletionOfFinalizedThings(UserFS v) =>
      v.daysUntilAutomaticDeletionOfFinalizedThings;
  static const Field<UserFS, int>
  _f$daysUntilAutomaticDeletionOfFinalizedThings = Field(
    'daysUntilAutomaticDeletionOfFinalizedThings',
    _$daysUntilAutomaticDeletionOfFinalizedThings,
    opt: true,
    def: 7,
  );
  static int _$daysUntilPermanentDeletionOfDeletedThings(UserFS v) =>
      v.daysUntilPermanentDeletionOfDeletedThings;
  static const Field<UserFS, int> _f$daysUntilPermanentDeletionOfDeletedThings =
      Field(
        'daysUntilPermanentDeletionOfDeletedThings',
        _$daysUntilPermanentDeletionOfDeletedThings,
        opt: true,
        def: 30,
      );
  static bool _$use24hourFormat(UserFS v) => v.use24hourFormat;
  static const Field<UserFS, bool> _f$use24hourFormat = Field(
    'use24hourFormat',
    _$use24hourFormat,
    opt: true,
    def: true,
  );
  static Map<String, Set<String>> _$unmetNeeds(UserFS v) => v.unmetNeeds;
  static const Field<UserFS, Map<String, Set<String>>> _f$unmetNeeds = Field(
    'unmetNeeds',
    _$unmetNeeds,
    key: r'unmetGroupNeeds',
    opt: true,
    def: const {},
  );
  static GroupAvoidanceType _$groupAvoidanceType(UserFS v) =>
      v.groupAvoidanceType;
  static const Field<UserFS, GroupAvoidanceType> _f$groupAvoidanceType = Field(
    'groupAvoidanceType',
    _$groupAvoidanceType,
    opt: true,
    def: GroupAvoidanceType.deprioritize,
  );
  static double _$minimumImportanceRequired(UserFS v) =>
      v.minimumImportanceRequired;
  static const Field<UserFS, double> _f$minimumImportanceRequired = Field(
    'minimumImportanceRequired',
    _$minimumImportanceRequired,
    opt: true,
    def: 0.0,
  );
  static bool _$startSessionWithShortTask(UserFS v) =>
      v.startSessionWithShortTask;
  static const Field<UserFS, bool> _f$startSessionWithShortTask = Field(
    'startSessionWithShortTask',
    _$startSessionWithShortTask,
    opt: true,
    def: true,
  );

  @override
  final MappableFields<UserFS> fields = const {
    #id: _f$id,
    #creationId: _f$creationId,
    #activeThing: _f$activeThing,
    #activeThingGroup: _f$activeThingGroup,
    #displayName: _f$displayName,
    #email: _f$email,
    #photoURL: _f$photoURL,
    #materialVersion: _f$materialVersion,
    #useLightMode: _f$useLightMode,
    #colorSelected: _f$colorSelected,
    #sessionStart: _f$sessionStart,
    #activeThingSetDate: _f$activeThingSetDate,
    #sessionDuration: _f$sessionDuration,
    #avoidedGroups: _f$avoidedGroups,
    #calendarWeeklySchedule: _f$calendarWeeklySchedule,
    #calendarStartDate: _f$calendarStartDate,
    #daysUntilAutomaticDeletionOfFinalizedThings:
        _f$daysUntilAutomaticDeletionOfFinalizedThings,
    #daysUntilPermanentDeletionOfDeletedThings:
        _f$daysUntilPermanentDeletionOfDeletedThings,
    #use24hourFormat: _f$use24hourFormat,
    #unmetNeeds: _f$unmetNeeds,
    #groupAvoidanceType: _f$groupAvoidanceType,
    #minimumImportanceRequired: _f$minimumImportanceRequired,
    #startSessionWithShortTask: _f$startSessionWithShortTask,
  };

  @override
  final String discriminatorKey = 'documentType';
  @override
  final dynamic discriminatorValue = "User";
  @override
  late final ClassMapperBase superMapper =
      FirestoreDocumentMapper.ensureInitialized();

  static UserFS _instantiate(DecodingData data) {
    return UserFS(
      id: data.dec(_f$id),
      creationId: data.dec(_f$creationId),
      activeThing: data.dec(_f$activeThing),
      activeThingGroup: data.dec(_f$activeThingGroup),
      displayName: data.dec(_f$displayName),
      email: data.dec(_f$email),
      photoURL: data.dec(_f$photoURL),
      materialVersion: data.dec(_f$materialVersion),
      useLightMode: data.dec(_f$useLightMode),
      colorSelected: data.dec(_f$colorSelected),
      sessionStart: data.dec(_f$sessionStart),
      activeThingSetDate: data.dec(_f$activeThingSetDate),
      sessionDuration: data.dec(_f$sessionDuration),
      avoidedGroups: data.dec(_f$avoidedGroups),
      calendarWeeklySchedule: data.dec(_f$calendarWeeklySchedule),
      calendarStartDate: data.dec(_f$calendarStartDate),
      daysUntilAutomaticDeletionOfFinalizedThings: data.dec(
        _f$daysUntilAutomaticDeletionOfFinalizedThings,
      ),
      daysUntilPermanentDeletionOfDeletedThings: data.dec(
        _f$daysUntilPermanentDeletionOfDeletedThings,
      ),
      use24hourFormat: data.dec(_f$use24hourFormat),
      unmetNeeds: data.dec(_f$unmetNeeds),
      groupAvoidanceType: data.dec(_f$groupAvoidanceType),
      minimumImportanceRequired: data.dec(_f$minimumImportanceRequired),
      startSessionWithShortTask: data.dec(_f$startSessionWithShortTask),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static UserFS fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<UserFS>(map);
  }

  static UserFS fromJson(String json) {
    return ensureInitialized().decodeJson<UserFS>(json);
  }
}

mixin UserFSMappable {
  String toJson() {
    return UserFSMapper.ensureInitialized().encodeJson<UserFS>(this as UserFS);
  }

  Map<String, dynamic> toMap() {
    return UserFSMapper.ensureInitialized().encodeMap<UserFS>(this as UserFS);
  }

  UserFSCopyWith<UserFS, UserFS, UserFS> get copyWith =>
      _UserFSCopyWithImpl<UserFS, UserFS>(this as UserFS, $identity, $identity);
  @override
  String toString() {
    return UserFSMapper.ensureInitialized().stringifyValue(this as UserFS);
  }

  @override
  bool operator ==(Object other) {
    return UserFSMapper.ensureInitialized().equalsValue(this as UserFS, other);
  }

  @override
  int get hashCode {
    return UserFSMapper.ensureInitialized().hashValue(this as UserFS);
  }
}

extension UserFSValueCopy<$R, $Out> on ObjectCopyWith<$R, UserFS, $Out> {
  UserFSCopyWith<$R, UserFS, $Out> get $asUserFS =>
      $base.as((v, t, t2) => _UserFSCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class UserFSCopyWith<$R, $In extends UserFS, $Out>
    implements FirestoreDocumentCopyWith<$R, $In, $Out> {
  WeeklyScheduleCopyWith<$R, WeeklySchedule, WeeklySchedule>?
  get calendarWeeklySchedule;
  MapCopyWith<
    $R,
    String,
    Set<String>,
    ObjectCopyWith<$R, Set<String>, Set<String>>
  >
  get unmetNeeds;
  @override
  $R call({
    String? id,
    String? creationId,
    String? activeThing,
    String? activeThingGroup,
    String? displayName,
    String? email,
    String? photoURL,
    int? materialVersion,
    bool? useLightMode,
    int? colorSelected,
    DateTime? sessionStart,
    DateTime? activeThingSetDate,
    Duration? sessionDuration,
    Set<String>? avoidedGroups,
    WeeklySchedule? calendarWeeklySchedule,
    DateTime? calendarStartDate,
    int? daysUntilAutomaticDeletionOfFinalizedThings,
    int? daysUntilPermanentDeletionOfDeletedThings,
    bool? use24hourFormat,
    Map<String, Set<String>>? unmetNeeds,
    GroupAvoidanceType? groupAvoidanceType,
    double? minimumImportanceRequired,
    bool? startSessionWithShortTask,
  });
  UserFSCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _UserFSCopyWithImpl<$R, $Out> extends ClassCopyWithBase<$R, UserFS, $Out>
    implements UserFSCopyWith<$R, UserFS, $Out> {
  _UserFSCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<UserFS> $mapper = UserFSMapper.ensureInitialized();
  @override
  WeeklyScheduleCopyWith<$R, WeeklySchedule, WeeklySchedule>?
  get calendarWeeklySchedule => $value.calendarWeeklySchedule?.copyWith.$chain(
    (v) => call(calendarWeeklySchedule: v),
  );
  @override
  MapCopyWith<
    $R,
    String,
    Set<String>,
    ObjectCopyWith<$R, Set<String>, Set<String>>
  >
  get unmetNeeds => MapCopyWith(
    $value.unmetNeeds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(unmetNeeds: v),
  );
  @override
  $R call({
    Object? id = $none,
    String? creationId,
    Object? activeThing = $none,
    Object? activeThingGroup = $none,
    Object? displayName = $none,
    Object? email = $none,
    Object? photoURL = $none,
    int? materialVersion,
    Object? useLightMode = $none,
    int? colorSelected,
    Object? sessionStart = $none,
    Object? activeThingSetDate = $none,
    Object? sessionDuration = $none,
    Set<String>? avoidedGroups,
    Object? calendarWeeklySchedule = $none,
    Object? calendarStartDate = $none,
    int? daysUntilAutomaticDeletionOfFinalizedThings,
    int? daysUntilPermanentDeletionOfDeletedThings,
    bool? use24hourFormat,
    Map<String, Set<String>>? unmetNeeds,
    GroupAvoidanceType? groupAvoidanceType,
    double? minimumImportanceRequired,
    bool? startSessionWithShortTask,
  }) => $apply(
    FieldCopyWithData({
      if (id != $none) #id: id,
      if (creationId != null) #creationId: creationId,
      if (activeThing != $none) #activeThing: activeThing,
      if (activeThingGroup != $none) #activeThingGroup: activeThingGroup,
      if (displayName != $none) #displayName: displayName,
      if (email != $none) #email: email,
      if (photoURL != $none) #photoURL: photoURL,
      if (materialVersion != null) #materialVersion: materialVersion,
      if (useLightMode != $none) #useLightMode: useLightMode,
      if (colorSelected != null) #colorSelected: colorSelected,
      if (sessionStart != $none) #sessionStart: sessionStart,
      if (activeThingSetDate != $none) #activeThingSetDate: activeThingSetDate,
      if (sessionDuration != $none) #sessionDuration: sessionDuration,
      if (avoidedGroups != null) #avoidedGroups: avoidedGroups,
      if (calendarWeeklySchedule != $none)
        #calendarWeeklySchedule: calendarWeeklySchedule,
      if (calendarStartDate != $none) #calendarStartDate: calendarStartDate,
      if (daysUntilAutomaticDeletionOfFinalizedThings != null)
        #daysUntilAutomaticDeletionOfFinalizedThings:
            daysUntilAutomaticDeletionOfFinalizedThings,
      if (daysUntilPermanentDeletionOfDeletedThings != null)
        #daysUntilPermanentDeletionOfDeletedThings:
            daysUntilPermanentDeletionOfDeletedThings,
      if (use24hourFormat != null) #use24hourFormat: use24hourFormat,
      if (unmetNeeds != null) #unmetNeeds: unmetNeeds,
      if (groupAvoidanceType != null) #groupAvoidanceType: groupAvoidanceType,
      if (minimumImportanceRequired != null)
        #minimumImportanceRequired: minimumImportanceRequired,
      if (startSessionWithShortTask != null)
        #startSessionWithShortTask: startSessionWithShortTask,
    }),
  );
  @override
  UserFS $make(CopyWithData data) => UserFS(
    id: data.get(#id, or: $value.id),
    creationId: data.get(#creationId, or: $value.creationId),
    activeThing: data.get(#activeThing, or: $value.activeThing),
    activeThingGroup: data.get(#activeThingGroup, or: $value.activeThingGroup),
    displayName: data.get(#displayName, or: $value.displayName),
    email: data.get(#email, or: $value.email),
    photoURL: data.get(#photoURL, or: $value.photoURL),
    materialVersion: data.get(#materialVersion, or: $value.materialVersion),
    useLightMode: data.get(#useLightMode, or: $value.useLightMode),
    colorSelected: data.get(#colorSelected, or: $value.colorSelected),
    sessionStart: data.get(#sessionStart, or: $value.sessionStart),
    activeThingSetDate: data.get(
      #activeThingSetDate,
      or: $value.activeThingSetDate,
    ),
    sessionDuration: data.get(#sessionDuration, or: $value.sessionDuration),
    avoidedGroups: data.get(#avoidedGroups, or: $value.avoidedGroups),
    calendarWeeklySchedule: data.get(
      #calendarWeeklySchedule,
      or: $value.calendarWeeklySchedule,
    ),
    calendarStartDate: data.get(
      #calendarStartDate,
      or: $value.calendarStartDate,
    ),
    daysUntilAutomaticDeletionOfFinalizedThings: data.get(
      #daysUntilAutomaticDeletionOfFinalizedThings,
      or: $value.daysUntilAutomaticDeletionOfFinalizedThings,
    ),
    daysUntilPermanentDeletionOfDeletedThings: data.get(
      #daysUntilPermanentDeletionOfDeletedThings,
      or: $value.daysUntilPermanentDeletionOfDeletedThings,
    ),
    use24hourFormat: data.get(#use24hourFormat, or: $value.use24hourFormat),
    unmetNeeds: data.get(#unmetNeeds, or: $value.unmetNeeds),
    groupAvoidanceType: data.get(
      #groupAvoidanceType,
      or: $value.groupAvoidanceType,
    ),
    minimumImportanceRequired: data.get(
      #minimumImportanceRequired,
      or: $value.minimumImportanceRequired,
    ),
    startSessionWithShortTask: data.get(
      #startSessionWithShortTask,
      or: $value.startSessionWithShortTask,
    ),
  );

  @override
  UserFSCopyWith<$R2, UserFS, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _UserFSCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

