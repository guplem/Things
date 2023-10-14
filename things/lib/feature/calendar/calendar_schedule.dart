// ignore_for_file: always_use_package_imports

import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/utils/debug.dart";

class CalendarSchedule {

  static Future<List<CalendarBlock>?> getEntries({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) async {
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

    int iterationLimit = 20;
    int daysWithoutAddingNewThings = 0;
    while (daysWithoutAddingNewThings < 7 && iterationLimit > 0 && allThings.length > blocks.fold<int>(0, (previousValue, element) => previousValue + element.things.length)) {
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

      // Ensure the loop is still going
      if (scheduleForBlock.isNotEmpty) {
        daysWithoutAddingNewThings = 0;
      } else {
        daysWithoutAddingNewThings++;
      }
      Debug.logDev("Iterations left: $iterationLimit. Total blocks: ${blocks.length}. Total number of things in blocks: ${blocks.fold<int>(0, (previousValue, element) => previousValue + element.things.length)}/${allThings.length}");
      iterationLimit--;
    }

    Debug.logWarning(iterationLimit == 0, "CalendarSchedule: Iteration limit reached.");

    return blocks;
  }

}