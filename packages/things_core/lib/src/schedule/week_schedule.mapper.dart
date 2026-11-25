// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'week_schedule.dart';

class WeekScheduleMapper extends ClassMapperBase<WeekSchedule> {
  WeekScheduleMapper._();

  static WeekScheduleMapper? _instance;
  static WeekScheduleMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = WeekScheduleMapper._());
      DayTimeFrameMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'WeekSchedule';

  static DayTimeFrame _$timeFrame(WeekSchedule v) => v.timeFrame;
  static const Field<WeekSchedule, DayTimeFrame> _f$timeFrame = Field(
    'timeFrame',
    _$timeFrame,
  );
  static bool _$monday(WeekSchedule v) => v.monday;
  static const Field<WeekSchedule, bool> _f$monday = Field(
    'monday',
    _$monday,
    opt: true,
    def: false,
  );
  static bool _$tuesday(WeekSchedule v) => v.tuesday;
  static const Field<WeekSchedule, bool> _f$tuesday = Field(
    'tuesday',
    _$tuesday,
    opt: true,
    def: false,
  );
  static bool _$wednesday(WeekSchedule v) => v.wednesday;
  static const Field<WeekSchedule, bool> _f$wednesday = Field(
    'wednesday',
    _$wednesday,
    opt: true,
    def: false,
  );
  static bool _$thursday(WeekSchedule v) => v.thursday;
  static const Field<WeekSchedule, bool> _f$thursday = Field(
    'thursday',
    _$thursday,
    opt: true,
    def: false,
  );
  static bool _$friday(WeekSchedule v) => v.friday;
  static const Field<WeekSchedule, bool> _f$friday = Field(
    'friday',
    _$friday,
    opt: true,
    def: false,
  );
  static bool _$saturday(WeekSchedule v) => v.saturday;
  static const Field<WeekSchedule, bool> _f$saturday = Field(
    'saturday',
    _$saturday,
    opt: true,
    def: false,
  );
  static bool _$sunday(WeekSchedule v) => v.sunday;
  static const Field<WeekSchedule, bool> _f$sunday = Field(
    'sunday',
    _$sunday,
    opt: true,
    def: false,
  );
  static String _$id(WeekSchedule v) => v.id;
  static const Field<WeekSchedule, String> _f$id = Field('id', _$id, opt: true);

  @override
  final MappableFields<WeekSchedule> fields = const {
    #timeFrame: _f$timeFrame,
    #monday: _f$monday,
    #tuesday: _f$tuesday,
    #wednesday: _f$wednesday,
    #thursday: _f$thursday,
    #friday: _f$friday,
    #saturday: _f$saturday,
    #sunday: _f$sunday,
    #id: _f$id,
  };

  static WeekSchedule _instantiate(DecodingData data) {
    return WeekSchedule(
      data.dec(_f$timeFrame),
      monday: data.dec(_f$monday),
      tuesday: data.dec(_f$tuesday),
      wednesday: data.dec(_f$wednesday),
      thursday: data.dec(_f$thursday),
      friday: data.dec(_f$friday),
      saturday: data.dec(_f$saturday),
      sunday: data.dec(_f$sunday),
      id: data.dec(_f$id),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static WeekSchedule fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<WeekSchedule>(map);
  }

  static WeekSchedule fromJson(String json) {
    return ensureInitialized().decodeJson<WeekSchedule>(json);
  }
}

mixin WeekScheduleMappable {
  String toJson() {
    return WeekScheduleMapper.ensureInitialized().encodeJson<WeekSchedule>(
      this as WeekSchedule,
    );
  }

  Map<String, dynamic> toMap() {
    return WeekScheduleMapper.ensureInitialized().encodeMap<WeekSchedule>(
      this as WeekSchedule,
    );
  }

  WeekScheduleCopyWith<WeekSchedule, WeekSchedule, WeekSchedule> get copyWith =>
      _WeekScheduleCopyWithImpl<WeekSchedule, WeekSchedule>(
        this as WeekSchedule,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return WeekScheduleMapper.ensureInitialized().stringifyValue(
      this as WeekSchedule,
    );
  }

  @override
  bool operator ==(Object other) {
    return WeekScheduleMapper.ensureInitialized().equalsValue(
      this as WeekSchedule,
      other,
    );
  }

  @override
  int get hashCode {
    return WeekScheduleMapper.ensureInitialized().hashValue(
      this as WeekSchedule,
    );
  }
}

extension WeekScheduleValueCopy<$R, $Out>
    on ObjectCopyWith<$R, WeekSchedule, $Out> {
  WeekScheduleCopyWith<$R, WeekSchedule, $Out> get $asWeekSchedule =>
      $base.as((v, t, t2) => _WeekScheduleCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class WeekScheduleCopyWith<$R, $In extends WeekSchedule, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  DayTimeFrameCopyWith<$R, DayTimeFrame, DayTimeFrame> get timeFrame;
  $R call({
    DayTimeFrame? timeFrame,
    bool? monday,
    bool? tuesday,
    bool? wednesday,
    bool? thursday,
    bool? friday,
    bool? saturday,
    bool? sunday,
    String? id,
  });
  WeekScheduleCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _WeekScheduleCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, WeekSchedule, $Out>
    implements WeekScheduleCopyWith<$R, WeekSchedule, $Out> {
  _WeekScheduleCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<WeekSchedule> $mapper =
      WeekScheduleMapper.ensureInitialized();
  @override
  DayTimeFrameCopyWith<$R, DayTimeFrame, DayTimeFrame> get timeFrame =>
      $value.timeFrame.copyWith.$chain((v) => call(timeFrame: v));
  @override
  $R call({
    DayTimeFrame? timeFrame,
    bool? monday,
    bool? tuesday,
    bool? wednesday,
    bool? thursday,
    bool? friday,
    bool? saturday,
    bool? sunday,
    Object? id = $none,
  }) => $apply(
    FieldCopyWithData({
      if (timeFrame != null) #timeFrame: timeFrame,
      if (monday != null) #monday: monday,
      if (tuesday != null) #tuesday: tuesday,
      if (wednesday != null) #wednesday: wednesday,
      if (thursday != null) #thursday: thursday,
      if (friday != null) #friday: friday,
      if (saturday != null) #saturday: saturday,
      if (sunday != null) #sunday: sunday,
      if (id != $none) #id: id,
    }),
  );
  @override
  WeekSchedule $make(CopyWithData data) => WeekSchedule(
    data.get(#timeFrame, or: $value.timeFrame),
    monday: data.get(#monday, or: $value.monday),
    tuesday: data.get(#tuesday, or: $value.tuesday),
    wednesday: data.get(#wednesday, or: $value.wednesday),
    thursday: data.get(#thursday, or: $value.thursday),
    friday: data.get(#friday, or: $value.friday),
    saturday: data.get(#saturday, or: $value.saturday),
    sunday: data.get(#sunday, or: $value.sunday),
    id: data.get(#id, or: $value.id),
  );

  @override
  WeekScheduleCopyWith<$R2, WeekSchedule, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _WeekScheduleCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

