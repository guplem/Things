// ignore_for_file: always_use_package_imports

import "dart:collection";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";

class CalendarBlock {
  // TODO: Probably the schedule should be a list of things IDs, not the whole ThingFS objects
  late SplayTreeMap<DateTime, ThingFS> thingsSchedule = SplayTreeMap<DateTime, ThingFS>((DateTime a, DateTime b) => a.compareTo(b));
  List<ThingFS> get things => thingsSchedule.values.toList();
  DateTime get start => thingsSchedule.firstKey()!;
  DateTime get end => _endDateTimeOfEntry(thingsSchedule.elementAt(thingsSchedule.length - 1));

  CalendarBlock({required this.thingsSchedule});

  CalendarBlock.fromStart({required DateTime start, required List<ThingFS> things}) {
    Map<DateTime, ThingFS> tempThingsSchedule = {};
    DateTime lastEnd = start;
    for (ThingFS thing in things) {
      tempThingsSchedule[lastEnd] = thing;
      lastEnd = lastEnd.add(thing.expectedDuration);
    }
    thingsSchedule.addAll(tempThingsSchedule);
  }

  DateTime _endDateTimeOfEntry(MapEntry entry) {
    MapEntry<DateTime, ThingFS> entryTyped = entry as MapEntry<DateTime, ThingFS>;
    return entryTyped.key.add(entryTyped.value.expectedDuration);
  }

  DateTime? endDateTimeOfThing(ThingFS thing) {
    MapEntry<DateTime, ThingFS>? entry = thingsSchedule.entries.firstWhereOrNull((element) => element.value.id == thing.id);
    return entry == null ? null : _endDateTimeOfEntry(entry);
  }

  List<ThingFS> get thingsWithExpectedCompletionDates {
    return things.map((ThingFS thing) {
      DateTime? end = endDateTimeOfThing(thing);

      return end == null
          ? thing
          : thing.copyWith(
              completionDates: [...thing.completionDates, end],
            );
    }).toList();
  }
}
