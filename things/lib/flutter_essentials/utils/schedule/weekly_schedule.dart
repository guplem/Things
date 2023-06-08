import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/flutter_essentials/library.dart";

part "weekly_schedule.g.dart";

@JsonSerializable()
class WeeklySchedule {
  List<WeekSchedule>? list;

  WeeklySchedule([this.list]);

  /// Connect the generated [_$WeeklyScheduleFromJson] function to the `fromJson` factory.
  factory WeeklySchedule.fromJson(Map<String, dynamic> json) => _$WeeklyScheduleFromJson(json);

  /// Connect the generated [_$WeeklyScheduleToJson] function to the `toJson` method.
  Map<String, dynamic> toJson() => _$WeeklyScheduleToJson(this);

  // static WeeklySchedule fromJsonItem(dynamic item) => item == null ? WeeklySchedule() : WeeklySchedule.fromJson(item);
  //
  // static Map<String, dynamic> itemToJson(WeeklySchedule? item) {
  //   item ??= WeeklySchedule();
  //   return item.toJson();
  // }

  bool isDateIncluded(DateTime date) {
    if (isNullOrEmpty) return true;
    for (final entry in list!) {
      if (entry.isDateIncluded(date) && entry.timeFrame.isInRange(date)) {
        return true;
      }
    }
    return false;
  }

  bool isDateExcluded(DateTime date) {
    return !isDateIncluded(date);
  }

  bool containsScheduleWithSameTimeFrame(DayTimeFrame timeFrame) {
    if (isNullOrEmpty) return false;
    for (final entry in list!) {
      if (entry.timeFrame == timeFrame) {
        return true;
      }
    }
    return false;
  }

  void add(WeekSchedule weekSchedule) {
    list ??= [];
    WeekSchedule? inList = list!.firstWhereOrNull((element) => element.id == weekSchedule.id);
    if (inList == null) {
      list!.add(weekSchedule);
    }
  }

  void remove(String id) {
    if (list == null) return;
    list!.removeWhere((element) => element.id == id);
  }

  void update(WeekSchedule weekSchedule) {
    if (list == null) return;
    WeekSchedule? inList = list!.firstWhereOrNull((element) => element.id == weekSchedule.id);
    inList?.updateDataToMatch(weekSchedule);
  }

  bool get isNullOrEmpty => list == null || list!.isEmpty;

  bool get isNotEmpty => !isNullOrEmpty;

  int get length => isNullOrEmpty ? 0 : list!.length;

  WeekSchedule? elementAt(int index) => list?.elementAt(index);

  @override
  bool operator ==(Object other) {
    return other is WeeklySchedule && const DeepCollectionEquality().equals(other.list, list);
  }

  @override
  int get hashCode => const DeepCollectionEquality().hash(list);

  WeeklySchedule? copy() {
    return WeeklySchedule(list == null ? null : List.of(list!));
  }
}
