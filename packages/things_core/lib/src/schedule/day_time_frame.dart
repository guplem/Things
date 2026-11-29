import "package:things_core/src/schedule/day_time.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "day_time_frame.mapper.dart";

@MappableClass(includeCustomMappers: [DayTimeMapper()])
class DayTimeFrame with DayTimeFrameMappable {
  @MappableField(key: "start")
  final DayTime start;
  @MappableField(key: "end")
  final DayTime end;

  // final String d = "DAYTIME";

  const DayTimeFrame({required this.start, required this.end});

  bool isInRange(DateTime date) {
    DayTime dateTime = DayTime.fromDateTime(date);
    return dateTime.isAfter(start) && dateTime.isBefore(end);
  }

  bool isBeforeStart(DateTime date) {
    DayTime dateTime = DayTime.fromDateTime(date);
    return dateTime.isBefore(start);
  }

  bool isAfterStart(DateTime date) {
    DayTime dateTime = DayTime.fromDateTime(date);
    return dateTime.isAfter(start);
  }

  bool isBeforeEnd(DateTime date) {
    DayTime dateTime = DayTime.fromDateTime(date);
    return dateTime.isBefore(end);
  }

  bool isAfterEnd(DateTime date) {
    DayTime dateTime = DayTime.fromDateTime(date);
    return dateTime.isAfter(end);
  }

  // DayTimeFrame copyWith({DayTime? start, DayTime? end}) {
  //   return DayTimeFrame(
  //     start: start ?? this.start,
  //     end: end ?? this.end,
  //   );
  // }

  // From the fields, not from two dates: a date would need a zone, and a time of day has none.
  Duration get duration => Duration(hours: end.hour - start.hour, minutes: end.minute - start.minute);

  // @override
  // bool operator ==(Object other) => identical(this, other) || other is DayTimeFrame && runtimeType == other.runtimeType && start == other.start && end == other.end;
  //
  // @override
  // int get hashCode => start.hashCode ^ end.hashCode;
}
