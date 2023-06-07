import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";

class ScheduleData {
  DateTime? start;
  DateTime? end;
  WeeklySchedule weeklySchedule;

  ScheduleData({
    this.start,
    this.end,
    required this.weeklySchedule,
  });

  factory ScheduleData.fromThing(ThingFS thing) {
    return ScheduleData(
      start: thing.startDate,
      end: thing.endDate,
      weeklySchedule: thing.weeklySchedule?.copy() ?? WeeklySchedule(),
    );
  }

  ScheduleData copyWith({
    DateTime? start,
    DateTime? end,
    WeeklySchedule? weeklySchedule,
  }) {
    return ScheduleData(
      start: start ?? this.start,
      end: end ?? this.end,
      weeklySchedule: weeklySchedule ?? this.weeklySchedule.copy() ?? WeeklySchedule(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ScheduleData && other.start == start && other.end == end && other.weeklySchedule == weeklySchedule;
  }

  @override
  int get hashCode => start.hashCode ^ end.hashCode ^ weeklySchedule.hashCode;
}
