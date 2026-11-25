// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'weekly_schedule.dart';

class WeeklyScheduleMapper extends ClassMapperBase<WeeklySchedule> {
  WeeklyScheduleMapper._();

  static WeeklyScheduleMapper? _instance;
  static WeeklyScheduleMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = WeeklyScheduleMapper._());
      WeekScheduleMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'WeeklySchedule';

  static List<WeekSchedule>? _$list(WeeklySchedule v) => v.list;
  static const Field<WeeklySchedule, List<WeekSchedule>> _f$list = Field(
    'list',
    _$list,
    opt: true,
  );

  @override
  final MappableFields<WeeklySchedule> fields = const {#list: _f$list};

  static WeeklySchedule _instantiate(DecodingData data) {
    return WeeklySchedule(data.dec(_f$list));
  }

  @override
  final Function instantiate = _instantiate;

  static WeeklySchedule fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<WeeklySchedule>(map);
  }

  static WeeklySchedule fromJson(String json) {
    return ensureInitialized().decodeJson<WeeklySchedule>(json);
  }
}

mixin WeeklyScheduleMappable {
  String toJson() {
    return WeeklyScheduleMapper.ensureInitialized().encodeJson<WeeklySchedule>(
      this as WeeklySchedule,
    );
  }

  Map<String, dynamic> toMap() {
    return WeeklyScheduleMapper.ensureInitialized().encodeMap<WeeklySchedule>(
      this as WeeklySchedule,
    );
  }

  WeeklyScheduleCopyWith<WeeklySchedule, WeeklySchedule, WeeklySchedule>
  get copyWith => _WeeklyScheduleCopyWithImpl<WeeklySchedule, WeeklySchedule>(
    this as WeeklySchedule,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return WeeklyScheduleMapper.ensureInitialized().stringifyValue(
      this as WeeklySchedule,
    );
  }

  @override
  bool operator ==(Object other) {
    return WeeklyScheduleMapper.ensureInitialized().equalsValue(
      this as WeeklySchedule,
      other,
    );
  }

  @override
  int get hashCode {
    return WeeklyScheduleMapper.ensureInitialized().hashValue(
      this as WeeklySchedule,
    );
  }
}

extension WeeklyScheduleValueCopy<$R, $Out>
    on ObjectCopyWith<$R, WeeklySchedule, $Out> {
  WeeklyScheduleCopyWith<$R, WeeklySchedule, $Out> get $asWeeklySchedule =>
      $base.as((v, t, t2) => _WeeklyScheduleCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class WeeklyScheduleCopyWith<$R, $In extends WeeklySchedule, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    WeekSchedule,
    WeekScheduleCopyWith<$R, WeekSchedule, WeekSchedule>
  >?
  get list;
  $R call({List<WeekSchedule>? list});
  WeeklyScheduleCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _WeeklyScheduleCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, WeeklySchedule, $Out>
    implements WeeklyScheduleCopyWith<$R, WeeklySchedule, $Out> {
  _WeeklyScheduleCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<WeeklySchedule> $mapper =
      WeeklyScheduleMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    WeekSchedule,
    WeekScheduleCopyWith<$R, WeekSchedule, WeekSchedule>
  >?
  get list => $value.list != null
      ? ListCopyWith(
          $value.list!,
          (v, t) => v.copyWith.$chain(t),
          (v) => call(list: v),
        )
      : null;
  @override
  $R call({Object? list = $none}) =>
      $apply(FieldCopyWithData({if (list != $none) #list: list}));
  @override
  WeeklySchedule $make(CopyWithData data) =>
      WeeklySchedule(data.get(#list, or: $value.list));

  @override
  WeeklyScheduleCopyWith<$R2, WeeklySchedule, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _WeeklyScheduleCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

