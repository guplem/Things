import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";

class ScheduleData {
  final DateTime? start;
  final WeeklySchedule weeklySchedule;

  ScheduleData({
    this.start,
    required this.weeklySchedule,
  });

  factory ScheduleData.fromThing(ThingFS thing) {
    return ScheduleData(
      start: thing.startDate,
      weeklySchedule: thing.weeklySchedule?.copy() ?? WeeklySchedule(),
    );
  }

  factory ScheduleData.fromUser(UserFS user) {
    return ScheduleData(
      start: user.calendarStartDate,
      weeklySchedule: user.calendarWeeklySchedule?.copy() ?? WeeklySchedule(),
    );
  }

  ScheduleData copyWith({
    WeeklySchedule? weeklySchedule,
  }) {
    return ScheduleData(
      weeklySchedule: weeklySchedule ?? this.weeklySchedule.copy() ?? WeeklySchedule(),
    );
  }

  ScheduleData copyWithStartDate(DateTime? start) {
    return ScheduleData(start: start, weeklySchedule: weeklySchedule);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ScheduleData && other.start == start && other.weeklySchedule == weeklySchedule;
  }

  @override
  int get hashCode => start.hashCode ^ weeklySchedule.hashCode;
}
