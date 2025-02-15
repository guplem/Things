// ignore_for_file: always_use_package_imports

import "package:flutter/foundation.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";

class CalendarSchedule {
  static Future<List<CalendarBlock>?> getEntries({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) async {
    allThings ??= ThingRepository().data;
    allDependencies ??= DependencyRepository().data;
    user ??= LoggedUserService().userNotifier.value!;
    date ??= DateTime.now();

    // Use the compute function to run _getEntries in a separate isolate (AKA thread). Running it in a Future really only waits for the main thread to "have a moment" to compute it, potentially blocking it.
    return await compute(_getEntries, {
      "allThings": allThings.map((e) => e.copyWith()).toSet(),
      "allDependencies": allDependencies.map((e) => e.copyWith()).toSet(),
      "user": user.copyWith(),
      "date": date.copyWith(),
    });
  }

  static Future<List<CalendarBlock>?> _getEntries(Map<String, dynamic> params) async {
    Set<ThingFS> allThings = params["allThings"];
    Set<DependencyFS> allDependencies = params["allDependencies"];
    UserFS user = params["user"];
    DateTime date = params["date"];

    List<CalendarBlock> blocks = [];

    if (user.calendarWeeklySchedule == null) {
      return null;
    }

    // Set the initial date of the calendar schedule
    DateTime startTimeOfNextBlock = user.calendarWeeklySchedule!.getNextDateIncluded(date: date);
    if (user.calendarStartDate != null && user.calendarStartDate!.isAfter(date)) {
      startTimeOfNextBlock = user.calendarStartDate!;
    }

    int iterationLimit = 200;
    int daysWithoutAddingNewThings = 0;
    Debug.log(signature: "📅 ", messageColor: ColorsConsole.green, "Creating calendar schedule for ${allThings.length} things. Maximum number of iterations: $iterationLimit. Start date: $startTimeOfNextBlock");

    while (daysWithoutAddingNewThings < 7 && iterationLimit > 0 && allThings.length > blocks.fold<int>(0, (previousValue, element) => previousValue + element.thingsSchedule.length)) {
      // Wait for the UI to update, so it is not fully frozen while in the loop
      await Future.delayed(Duration.zero);

      // Save the end of the calendar block
      DateTime calendarBlockEndMax = user.calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: startTimeOfNextBlock);

      // Get the schedule for the block
      List<ThingFS> thingsScheduledForBlock = PrioritizationAlgorithm.getSchedule(avoidedGroups: user.avoidedGroups, start: startTimeOfNextBlock, endOfAvailableTime: calendarBlockEndMax, thingsToSchedule: allThings, allDependencies: allDependencies);

      // Add the Things suggested by  the schedule to the calendar schedule
      CalendarBlock newCalendarBlock = CalendarBlock.fromStart(
        start: startTimeOfNextBlock,
        things: thingsScheduledForBlock,
      );
      Debug.logDev("Things scheduled for block (${thingsScheduledForBlock.length}), from $startTimeOfNextBlock to $calendarBlockEndMax which resulted to actually be from ${newCalendarBlock.start} to ${newCalendarBlock.end} (duration = ${newCalendarBlock.end.difference(newCalendarBlock.start)}):\n "
          "${thingsScheduledForBlock.fold<String>("", (previousValue, element) => "$previousValue${element.id ?? "null"} (${element.expectedDuration.inMinutes}min), ")}");

      blocks.add(newCalendarBlock);

      // Set the start of the next block
      startTimeOfNextBlock = user.calendarWeeklySchedule!.getNextStartDate(date: newCalendarBlock.end);

      // Update the things (adding completion dates) scheduled for the block from the list of all things
      for (ThingFS thing in newCalendarBlock.things) {
        allThings.removeWhere((element) => element.id == thing.id);
        ThingFS completedThing = thing.copyWith(
          completionDates: [...thing.completionDates, newCalendarBlock.endDateTimeOfThing(thing)!],
        );
        allThings.add(completedThing);
      }
      Debug.logDev(signature: "✅ ", "Updated ${newCalendarBlock.thingsSchedule.length} things on the list of all things (adding an actual completion date). Total: ${allThings.length}");

      // Ensure the loop is still OK to keep going (things still being added)
      if (thingsScheduledForBlock.isNotEmpty) {
        daysWithoutAddingNewThings = 0;
      } else {
        daysWithoutAddingNewThings++;
      }
      Debug.logDev(messageColor: ColorsConsole.yellow, "Iterations left: $iterationLimit. Total blocks: ${blocks.length}. Total number of things in blocks: ${blocks.fold<int>(0, (previousValue, element) => previousValue + element.thingsSchedule.length)}/${allThings.length}");
      iterationLimit--;
    }

    Debug.logWarningIf(iterationLimit == 0, "CalendarSchedule: Iteration limit reached.");
    Debug.log(
        signature: "📅 ",
        messageColor: ColorsConsole.green,
        "Calendar schedule generated. Total blocks: ${blocks.length}. Total number of things in blocks: ${blocks.fold<int>(0, (previousValue, element) => previousValue + element.thingsSchedule.length)}/${allThings.length}. Iterations left: $iterationLimit.");

    return blocks;
  }
}
