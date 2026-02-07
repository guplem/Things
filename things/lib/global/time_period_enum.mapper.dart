// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'time_period_enum.dart';

class TimePeriodMapper extends EnumMapper<TimePeriod> {
  TimePeriodMapper._();

  static TimePeriodMapper? _instance;
  static TimePeriodMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TimePeriodMapper._());
    }
    return _instance!;
  }

  static TimePeriod fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  TimePeriod decode(dynamic value) {
    switch (value) {
      case 0:
        return TimePeriod.minute;
      case 1:
        return TimePeriod.hour;
      case 2:
        return TimePeriod.day;
      case 3:
        return TimePeriod.week;
      case 4:
        return TimePeriod.month;
      case 5:
        return TimePeriod.year;
      case -1:
        return TimePeriod.total;
      case -2:
        return TimePeriod.anyTime;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(TimePeriod self) {
    switch (self) {
      case TimePeriod.minute:
        return 0;
      case TimePeriod.hour:
        return 1;
      case TimePeriod.day:
        return 2;
      case TimePeriod.week:
        return 3;
      case TimePeriod.month:
        return 4;
      case TimePeriod.year:
        return 5;
      case TimePeriod.total:
        return -1;
      case TimePeriod.anyTime:
        return -2;
    }
  }
}

extension TimePeriodMapperExtension on TimePeriod {
  dynamic toValue() {
    TimePeriodMapper.ensureInitialized();
    return MapperContainer.globals.toValue<TimePeriod>(this);
  }
}

