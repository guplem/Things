import "package:things/flutter_essentials/library.dart";

class WeeklySchedule {
  final Map<TimeFrame, WeekdaysSelection> _schedule;

  const WeeklySchedule([this._schedule = const {}]);

  factory WeeklySchedule.fromJson(Map<String, dynamic> json) {
    return WeeklySchedule(
      json["schedule"] != null ? Map.from(json["schedule"]).map((k, v) => MapEntry<TimeFrame, WeekdaysSelection>(TimeFrame.fromJson(k), WeekdaysSelection.fromJson(v))) : {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "schedule": Map.from(_schedule).map((k, v) => MapEntry<String, dynamic>(k.toJson(), v.toJson())),
    };
  }

  static WeeklySchedule fromJsonItem(dynamic item) => WeeklySchedule.fromJson(item);

  static Map<String, dynamic> itemToJson(WeeklySchedule item) => item.toJson();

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
      Map.from(_schedule).map((k, v) => MapEntry<TimeFrame, WeekdaysSelection>(k, v)),
    );
  }

  void add(TimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    _schedule.addAll({timeFrame: weekdaysSelection});
  }

  void remove(TimeFrame timeFrame) {
    _schedule.remove(timeFrame);
  }

  void update(TimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    _schedule.update(timeFrame, (value) => weekdaysSelection);
  }

  bool get isEmpty => _schedule.isEmpty;

  bool get isNotEmpty => _schedule.isNotEmpty;

  WeeklySchedule copyWith(Map<TimeFrame, WeekdaysSelection> schedule) {
    return WeeklySchedule(schedule);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WeeklySchedule && other._schedule == _schedule;
  }

  @override
  int get hashCode => _schedule.hashCode;

  @override
  String toString() => "WeeklySchedule(schedule: $_schedule)";
}
