// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'day_time_frame.dart';

class DayTimeFrameMapper extends ClassMapperBase<DayTimeFrame> {
  DayTimeFrameMapper._();

  static DayTimeFrameMapper? _instance;
  static DayTimeFrameMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DayTimeFrameMapper._());
      MapperContainer.globals.useAll([DayTimeMapper()]);
    }
    return _instance!;
  }

  @override
  final String id = 'DayTimeFrame';

  static DayTime _$start(DayTimeFrame v) => v.start;
  static const Field<DayTimeFrame, DayTime> _f$start = Field('start', _$start);
  static DayTime _$end(DayTimeFrame v) => v.end;
  static const Field<DayTimeFrame, DayTime> _f$end = Field('end', _$end);

  @override
  final MappableFields<DayTimeFrame> fields = const {
    #start: _f$start,
    #end: _f$end,
  };

  static DayTimeFrame _instantiate(DecodingData data) {
    return DayTimeFrame(start: data.dec(_f$start), end: data.dec(_f$end));
  }

  @override
  final Function instantiate = _instantiate;

  static DayTimeFrame fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DayTimeFrame>(map);
  }

  static DayTimeFrame fromJson(String json) {
    return ensureInitialized().decodeJson<DayTimeFrame>(json);
  }
}

mixin DayTimeFrameMappable {
  String toJson() {
    return DayTimeFrameMapper.ensureInitialized().encodeJson<DayTimeFrame>(
      this as DayTimeFrame,
    );
  }

  Map<String, dynamic> toMap() {
    return DayTimeFrameMapper.ensureInitialized().encodeMap<DayTimeFrame>(
      this as DayTimeFrame,
    );
  }

  DayTimeFrameCopyWith<DayTimeFrame, DayTimeFrame, DayTimeFrame> get copyWith =>
      _DayTimeFrameCopyWithImpl<DayTimeFrame, DayTimeFrame>(
        this as DayTimeFrame,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DayTimeFrameMapper.ensureInitialized().stringifyValue(
      this as DayTimeFrame,
    );
  }

  @override
  bool operator ==(Object other) {
    return DayTimeFrameMapper.ensureInitialized().equalsValue(
      this as DayTimeFrame,
      other,
    );
  }

  @override
  int get hashCode {
    return DayTimeFrameMapper.ensureInitialized().hashValue(
      this as DayTimeFrame,
    );
  }
}

extension DayTimeFrameValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DayTimeFrame, $Out> {
  DayTimeFrameCopyWith<$R, DayTimeFrame, $Out> get $asDayTimeFrame =>
      $base.as((v, t, t2) => _DayTimeFrameCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DayTimeFrameCopyWith<$R, $In extends DayTimeFrame, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({DayTime? start, DayTime? end});
  DayTimeFrameCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DayTimeFrameCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DayTimeFrame, $Out>
    implements DayTimeFrameCopyWith<$R, DayTimeFrame, $Out> {
  _DayTimeFrameCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DayTimeFrame> $mapper =
      DayTimeFrameMapper.ensureInitialized();
  @override
  $R call({DayTime? start, DayTime? end}) => $apply(
    FieldCopyWithData({
      if (start != null) #start: start,
      if (end != null) #end: end,
    }),
  );
  @override
  DayTimeFrame $make(CopyWithData data) => DayTimeFrame(
    start: data.get(#start, or: $value.start),
    end: data.get(#end, or: $value.end),
  );

  @override
  DayTimeFrameCopyWith<$R2, DayTimeFrame, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DayTimeFrameCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

