import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/flutter_essentials/library.dart";

part "weekly_schedule.g.dart";

@JsonSerializable()
class WeeklySchedule {
  Map<DayTimeFrame, WeekdaysSelection>? _schedule;

  WeeklySchedule([this._schedule]);

  factory WeeklySchedule.fromJson(Map<String, dynamic>? json) {
    if (json == null) return WeeklySchedule();
    return _$WeeklyScheduleFromJson(json);
  }

  Map<String, dynamic> toJson() => _$WeeklyScheduleToJson(this);

  static WeeklySchedule fromJsonItem(dynamic item) => WeeklySchedule.fromJson(item);

  static Map<String, dynamic> itemToJson(WeeklySchedule? item) {
    item ??= WeeklySchedule();
    return item.toJson();
  }

  bool isDateIncluded(DateTime date) {
    if (isNullOrEmpty) return true;
    for (final entry in _schedule!.entries) {
      if (entry.value.isDateIncluded(date) && entry.key.isInRange(date)) {
        return true;
      }
    }
    return false;
  }

  bool isDateExcluded(DateTime date) {
    return !isDateIncluded(date);
  }

  // WeeklySchedule copy() {
  //   return WeeklySchedule(
  //     Map.from(_schedule).map((k, v) => MapEntry<DayTimeFrame, WeekdaysSelection>(k, v)),
  //   );
  // }

  void add(DayTimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    _schedule ??= {};
    var newEntry = {timeFrame: weekdaysSelection};
    if (!_schedule!.containsKey(timeFrame)) {
      _schedule!.addAll(newEntry);
    }
  }

  void remove(DayTimeFrame timeFrame) {
    if (_schedule == null) return;
    _schedule!.remove(timeFrame);
    if (_schedule!.isEmpty) _schedule = null;
  }

  void update(DayTimeFrame timeFrame, WeekdaysSelection weekdaysSelection) {
    _schedule ??= {};
    _schedule!.update(timeFrame, (value) => weekdaysSelection);
  }

  bool get isNullOrEmpty => _schedule == null || _schedule!.isEmpty;

  bool get isNotEmpty => !isNullOrEmpty;

  int get length => isNullOrEmpty ? 0 : _schedule!.length;

  MapEntry<DayTimeFrame, WeekdaysSelection>? elementAt(int index) => _schedule?.elementAt(index) as MapEntry<DayTimeFrame, WeekdaysSelection>;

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
