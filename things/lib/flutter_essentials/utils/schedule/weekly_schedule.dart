import "dart:convert";

import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

part "weekly_schedule.g.dart";

@JsonSerializable()
class WeeklySchedule {
  Map<String, WeekSchedule>? map;

  WeeklySchedule([this.map]);

  /// Connect the generated [_$WeeklyScheduleFromJson] function to the `fromJson` factory.
  factory WeeklySchedule.fromJson(Map<String, dynamic> json) => _$WeeklyScheduleFromJson(json);

  /// Connect the generated [_$WeeklyScheduleToJson] function to the `toJson` method.
  Map<String, dynamic> toJson() => _$WeeklyScheduleToJson(this);

  static WeeklySchedule fromJsonItem(dynamic item) => item == null ? WeeklySchedule() : WeeklySchedule.fromJson(item);

  static Map<String, dynamic> itemToJson(WeeklySchedule? item) {
    item ??= WeeklySchedule();
    return item.toJson();
  }

  bool isDateIncluded(DateTime date) {
    if (isNullOrEmpty) return true;
    for (final entry in map!.entries) {
      if (entry.value.isDateIncluded(date) && entry.value.timeFrame.isInRange(date)) {
        return true;
      }
    }
    return false;
  }

  bool isDateExcluded(DateTime date) {
    return !isDateIncluded(date);
  }

  void add(WeekSchedule weekdaysSelection) {
    map ??= {};
    var newEntry = {const Uuid().v1(): weekdaysSelection};
    if (!map!.containsKey(newEntry.keys.first)) {
      map!.addAll(newEntry);
    }
  }

  void remove(String key) {
    if (map == null) return;
    map!.remove(key);
  }

  void update(String id, WeekSchedule weekdaysSelection) {
    map ??= {};
    map!.update(id, (value) => weekdaysSelection);
  }

  bool get isNullOrEmpty => map == null || map!.isEmpty;

  bool get isNotEmpty => !isNullOrEmpty;

  int get length => isNullOrEmpty ? 0 : map!.length;

  MapEntry<String, WeekSchedule>? elementAt(int index) => map?.elementAt(index) as MapEntry<String, WeekSchedule>;

  @override
  bool operator ==(Object other) {
    return other is WeeklySchedule && const DeepCollectionEquality().equals(other.map, map);
  }

  @override
  int get hashCode => const DeepCollectionEquality().hash(map);

  WeeklySchedule? copy() {
    return WeeklySchedule(map == null ? null : Map.of(map!));
  }
}
