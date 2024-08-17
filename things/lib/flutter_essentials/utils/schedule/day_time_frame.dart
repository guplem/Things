import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "day_time_frame.mapper.dart";

@MappableClass()
class DayTimeFrame with DayTimeFrameMappable {
  @MappableField(key: "start")
  final TimeOfDay start;
  @MappableField(key: "end")
  final TimeOfDay end;

  // final String d = "DAYTIME";

  const DayTimeFrame({required this.start, required this.end});

  bool isInRange(DateTime date) {
    TimeOfDay dateTime = TimeOfDay.fromDateTime(date);
    return dateTime.isAfter(start) && dateTime.isBefore(end);
  }

  bool isBeforeStart(DateTime date) {
    TimeOfDay dateTime = TimeOfDay.fromDateTime(date);
    return dateTime.isBefore(start);
  }

  bool isAfterStart(DateTime date) {
    TimeOfDay dateTime = TimeOfDay.fromDateTime(date);
    return dateTime.isAfter(start);
  }

  bool isBeforeEnd(DateTime date) {
    TimeOfDay dateTime = TimeOfDay.fromDateTime(date);
    return dateTime.isBefore(end);
  }

  bool isAfterEnd(DateTime date) {
    TimeOfDay dateTime = TimeOfDay.fromDateTime(date);
    return dateTime.isAfter(end);
  }

  // DayTimeFrame copyWith({TimeOfDay? start, TimeOfDay? end}) {
  //   return DayTimeFrame(
  //     start: start ?? this.start,
  //     end: end ?? this.end,
  //   );
  // }

  Duration get duration => end.asDateTime().difference(start.asDateTime());

  // @override
  // bool operator ==(Object other) => identical(this, other) || other is DayTimeFrame && runtimeType == other.runtimeType && start == other.start && end == other.end;
  //
  // @override
  // int get hashCode => start.hashCode ^ end.hashCode;
}
