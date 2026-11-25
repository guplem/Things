import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/material.dart";
import "package:things_core/things_core.dart";

extension TimeOfDayExtensions on TimeOfDay {
  bool isAfter([TimeOfDay? other]) {
    other ??= TimeOfDay.now();
    return hour > other.hour || (hour == other.hour && minute > other.minute);
  }

  bool isBefore([TimeOfDay? other]) {
    other ??= TimeOfDay.now();
    return hour < other.hour || (hour == other.hour && minute < other.minute);
  }

  /// Returns the time of day as a string formatted as "HH:MM".
  String get toStringFormatted {
    return "${hour.toString().padLeft(2, "0")}:${minute.toString().padLeft(2, "0")}";
  }

  DateTime asDateTime({DateTime? date}) {
    date ??= DateTime.fromMicrosecondsSinceEpoch(0);
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}

/// Converts between Flutter's [TimeOfDay] (used by the time pickers) and the core's [DayTime] (stored in schedules).
extension TimeOfDayToDayTime on TimeOfDay {
  DayTime toDayTime() => DayTime(hour: hour, minute: minute);
}

extension DayTimeToTimeOfDay on DayTime {
  TimeOfDay toTimeOfDay() => TimeOfDay(hour: hour, minute: minute);
}

class TimeOfDayMapper extends SimpleMapper<TimeOfDay> {
  const TimeOfDayMapper();

  static TimeOfDay parse(String str) {
    List<String> parts = str.split(":");
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  @override
  TimeOfDay decode(dynamic value) {
    return parse(value);
  }

  @override
  dynamic encode(TimeOfDay self) {
    return self.toStringFormatted;
  }
}
