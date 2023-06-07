import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";

class ScheduleData {
  final DateTime? start;
  final DateTime? end;
  final WeeklySchedule weeklySchedule;

  const ScheduleData({
    this.start,
    this.end,
    this.weeklySchedule = const WeeklySchedule({}),
  });

  factory ScheduleData.fromThing(ThingFS thing) {
    return ScheduleData(
      start: thing.startDate,
      end: thing.endDate,
      weeklySchedule: thing.weeklySchedule,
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
      weeklySchedule: weeklySchedule ?? this.weeklySchedule,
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
