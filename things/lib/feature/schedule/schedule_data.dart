import "package:things/feature/thing/model/thing_fs.dart";

class ScheduleData {
  final DateTime? start;
  final DateTime? end;
   

  const ScheduleData({
    this.start,
    this.end,
  });

  factory ScheduleData.fromThing(ThingFS thing) {
    return ScheduleData(
      start: thing.startDate,
      end: thing.endDate,
    );
  }

  ScheduleData copyWith({
    DateTime? start,
    DateTime? end,
  }) {
    return ScheduleData(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ScheduleData && other.start == start && other.end == end;
  }

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}


