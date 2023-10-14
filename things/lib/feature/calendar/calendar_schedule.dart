import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

class CalendarSchedule {

  static List<CalendarBlock> get entries {
    _entries ??= _computeEntries();
    return _entries ?? [];
  }

  static List<CalendarBlock>? _entries;

  static List<CalendarBlock>? _computeEntries({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    allThings ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    List<CalendarBlock> blocks = [];

    if (user.calendarWeeklySchedule == null) {
      return null;
    }

    // Set the initial date of the calendar schedule
    DateTime startTimeOfNextBlock = date;
    if (user.calendarStartDate != null && user.calendarStartDate!.isAfter(date)) {
      startTimeOfNextBlock = user.calendarStartDate!;
    }

    //// LOOP START //// - // TODO: CREATE LOOP. Do this until there is nothing else added to the blocks in +1 week

    // Save the end of the calendar block
    DateTime calendarBlockEnd = user.calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: startTimeOfNextBlock);

    // Get the schedule for the block
    List<ThingFS> scheduleForBlock = PrioritizationAlgorithm.getSchedule(start: startTimeOfNextBlock, endOfAvailableTime: calendarBlockEnd, thingsToSchedule: allThings, allDependencies: allDependencies);

    // Add the Things suggested by  the schedule to the calendar schedule
    CalendarBlock calendarBlock = CalendarBlock(
      start: startTimeOfNextBlock,
      things: scheduleForBlock,
    );
    blocks.add(calendarBlock);

    // Set the start of the next block
    startTimeOfNextBlock = user.calendarWeeklySchedule!.getNextStartDate(date: calendarBlock.endDateTime);

    // Update Things
    // Remove the Things that were scheduled
    for (CalendarBlock block in blocks) {
      allThings.removeWhere((thing) => block.things.contains(thing));
    }
    // Remove add back the completed things
    for (CalendarBlock block in blocks) {
      allThings.addAll(block.thingsWithExpectedCompletionDates);
    }

    //// LOOP END ////

    return blocks;
  }

}

class CalendarBlock {
  DateTime start;
  List<ThingFS> things;

  CalendarBlock({
    required this.start,
    required this.things,
  });

  DateTime get endDateTime {
    DateTime endDateTime = start;
    for(ThingFS thing in things) {
      endDateTime = endDateTime.add(thing.expectedDuration);
    }
    return endDateTime;
  }

  DateTime endDateTimeOfThing(ThingFS thing) {
    DateTime endDateTime = start;
    for(ThingFS thing in things) {
      endDateTime = endDateTime.add(thing.expectedDuration);
      if (thing.id == thing.id) {
        return endDateTime;
      }
    }
    return endDateTime;
  }

  List<ThingFS> get thingsWithExpectedCompletionDates {
    return things.map((thing) => thing.copyWith(
      completionDates: thing.completionDates..add(endDateTimeOfThing(thing)),
    )).toList();
  }

}