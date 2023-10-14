// ignore_for_file: always_use_package_imports

import "package:things/feature/thing/model/thing_fs.dart";

class CalendarBlock {
  DateTime start;
  List<ThingFS> things;

  CalendarBlock({
    required this.start,
    required this.things,
  });

  DateTime get endDateTime {
    DateTime endDateTime = start;
    for (ThingFS thing in things) {
      endDateTime = endDateTime.add(thing.expectedDuration);
    }
    return endDateTime;
  }

  DateTime endDateTimeOfThing(ThingFS thing) {
    DateTime endDateTime = start;
    for (ThingFS thing in things) {
      endDateTime = endDateTime.add(thing.expectedDuration);
      if (thing.id == thing.id) {
        return endDateTime;
      }
    }
    return endDateTime;
  }

  List<ThingFS> get thingsWithExpectedCompletionDates {
    return things.map((thing) {
      return thing.copyWith(
        completionDates: [...thing.completionDates, endDateTimeOfThing(thing)],
      );
    }).toList();
  }
}
