import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/flutter_essentials/library.dart";

part "weekly_schedule.g.dart";

@JsonSerializable()
class WeeklySchedule {
  final Map<DayTimeFrame, WeekdaysSelection> _schedule;

  const WeeklySchedule([this._schedule = const Map.of(other)]);

  factory WeeklySchedule.fromJson(Map<String, dynamic> json) => _$WeeklyScheduleFromJson(json);

  Map<String, dynamic> toJson() => _$WeeklyScheduleToJson(this);

  bool isDateIncluded(DateTime date) {
    if (isEmpty) return true;
    for (final entry in _schedule.entries) {
      if (entry.value.isDateIncluded(date) && entry.key.isInRange(date)) {
        return true;
      }
    }
    return false;
  }

  bool isDateExcluded(DateTime date) {
    return !isDateIncluded(date);
  }

  WeeklySchedule copy() {
    return WeeklySchedule(
      Map.from(_schedule).map((k, v) => MapEntry<DayTimeFrame, WeekdaysSelection>(k, v)),
    );
  }

  void add(DayTimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    var newEntry = {timeFrame: weekdaysSelection};
    if (!_schedule.containsKey(timeFrame)) {
      _schedule.addAll(newEntry);
    }
  }

  void remove(DayTimeFrame timeFrame) {
    _schedule.remove(timeFrame);
  }

  void update(DayTimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    _schedule.update(timeFrame, (value) => weekdaysSelection);
  }

  bool get isEmpty => _schedule.isEmpty;

  bool get isNotEmpty => _schedule.isNotEmpty;

  int get length => _schedule.length;

  MapEntry<DayTimeFrame, WeekdaysSelection> elementAt(int index) => _schedule.elementAt(index) as MapEntry<DayTimeFrame, WeekdaysSelection>;

  WeeklySchedule copyWith(Map<DayTimeFrame, WeekdaysSelection> schedule) {
    return WeeklySchedule(schedule);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeeklySchedule && const DeepCollectionEquality().equals(other._schedule, _schedule);
  }

  @override
  int get hashCode => const DeepCollectionEquality().hash(_schedule);

  @override
  String toString() => "WeeklySchedule(schedule: ${_schedule.toString()})";
}
