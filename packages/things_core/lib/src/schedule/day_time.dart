import "package:dart_mappable/dart_mappable.dart";
import "package:things_core/src/util/date_time_extensions.dart";

/// A time of day (hour and minute) with no date.
///
/// The core cannot use Flutter's `TimeOfDay`. The app converts between the two
/// at the widget boundary.
class DayTime {
  final int hour;
  final int minute;

  const DayTime({required this.hour, required this.minute});

  /// The hour and minute of [date].
  factory DayTime.fromDateTime(DateTime date) => DayTime(hour: date.hour, minute: date.minute);

  /// Parses the stored "HH:MM" form.
  factory DayTime.parse(String text) {
    final List<String> parts = text.split(":");
    return DayTime(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  bool isAfter(DayTime other) => hour > other.hour || (hour == other.hour && minute > other.minute);

  bool isBefore(DayTime other) => hour < other.hour || (hour == other.hour && minute < other.minute);

  /// The stored "HH:MM" form.
  String get toStringFormatted => "${hour.toString().padLeft(2, "0")}:${minute.toString().padLeft(2, "0")}";

  /// This time of day on the date of [date] (default: the Unix epoch day), in the zone of [date].
  DateTime asDateTime({DateTime? date}) {
    date ??= DateTime.fromMicrosecondsSinceEpoch(0);
    return date.atSameZone(date.year, date.month, date.day, hour, minute);
  }

  @override
  bool operator ==(Object other) => other is DayTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => toStringFormatted;
}

/// Stores a [DayTime] as "HH:MM", the same form the app stored for Flutter's `TimeOfDay`.
class DayTimeMapper extends SimpleMapper<DayTime> {
  const DayTimeMapper();

  @override
  DayTime decode(dynamic value) => DayTime.parse(value as String);

  @override
  dynamic encode(DayTime self) => self.toStringFormatted;
}
