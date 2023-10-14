import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

class CalendarSchedule {

  static List<CalendarEntry> get entries {
    _entries ??= _computeEntries();
    return _entries ?? [];
  }

  static List<CalendarEntry>? _entries;

  static List<CalendarEntry>? _computeEntries({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    allThings ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    if (user.calendarWeeklySchedule == null) {
      return null;
    }

    // Set the initial date
    DateTime startTimeOfNextBlock = date;
    if (user.calendarStartDate != null && user.calendarStartDate!.isAfter(date)) {
      startTimeOfNextBlock = user.calendarStartDate!;
    }
    DateTime calendarBlockEnd = user.calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: date);

    // Get the best thing to do in that instant
    List<ThingFS> scheduleForBlock = PrioritizationAlgorithm.getSchedule(date: startTimeOfNextBlock, allDependencies: allDependencies, thingsToSchedule: allThings, user: user, endDate: calendarBlockEnd);
    // TODO: FINISH

    return null;
  }

}

class CalendarEntry {
  DateTime start;
  ThingFS thing;

  CalendarEntry({
    required this.start,
    required this.thing,
  });

  DateTime get endDateTime => start.add(thing.expectedDuration);

  ThingFS get completedThing => thing.copyWith(
    completionDates: thing.completionDates..add(endDateTime),
  );

}