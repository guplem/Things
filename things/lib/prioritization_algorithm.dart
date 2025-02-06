import "dart:math";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";

class PrioritizationAlgorithm {
  /// The algorithm REQUIRES to have ALL things and ALL dependencies related to the user. They can be obtained from LoggedUserProvider()
  static ThingFS? getBest({
    Set<ThingFS>? allThings,
    Set<DependencyFS>? allDependencies,
    DateTime? date,
    Duration? availableTime,
    Set<String>? avoidedGroups,
  }) {
    allThings ??= LoggedUserService().thingsNotifier.value;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    date ??= DateTime.now();
    availableTime ??= LoggedUserService().userNotifier.value!.remainingAvailableTime(date: date);
    avoidedGroups ??= {};

    // For each Thing, calculate the importance of the Thing, considering the importance of the Things that are dependent on it
    Map<ThingFS, double> importanceMap = {};
    for (ThingFS thing in allThings) {
      importanceMap[thing] = thing.importanceComputed(avoidedGroups);
    }
    for (DependencyFS dependency in allDependencies) {
      ThingFS? requiredThing = allThings.firstWhereOrNull((thing) => thing.id == dependency.required.thingId);
      ThingFS? dependentThing = allThings.firstWhereOrNull((thing) => thing.id == dependency.dependent.thingId);
      if (requiredThing != null && dependentThing != null && !dependentThing.temporallyOrFullyFinished(date: date) && importanceMap[requiredThing]! < dependentThing.importanceComputed(avoidedGroups)) {
        importanceMap[requiredThing] = dependentThing.importanceComputed(avoidedGroups);
      }
    }

    // Filter the Things that can be done at the given date
    List<ThingFS> filteredThings = getThingsToDo(
      endAvailableTime: date.add(availableTime),
      thingsToFilter: allThings.toSet(),
      date: date,
      includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      allDependencies: allDependencies,
      allThings: allThings,
    ).toList();

    // Further filter the Things keeping only those that have the highest importance.
    // The "where" method is used to filter the elements of allThings based on whether their importance is equal to the maximum importance of all elements in allThings.
    // The reduce method is used to find the maximum importance of all elements in allThings, and this value is used as the filter criterion.
    filteredThings = filteredThings.where((thing) {
      Map<ThingFS, double> importanceMapOfFilteredThings = {};
      for (ThingFS thing in filteredThings) {
        importanceMapOfFilteredThings[thing] = importanceMap[thing]!;
      }
      double maxImportanceAmongThings = importanceMapOfFilteredThings.values.reduce(max);

      return importanceMapOfFilteredThings[thing] == maxImportanceAmongThings;
    }).toList();

    //*************// Key comparisons - properties of the Thing that are essential //*************//

    // DEADLINE
    Set<ThingFS> urgentThings = {};
    int? maxUrgency;
    for (ThingFS thing in filteredThings) {
      int? urgency = thing.urgency(date);
      if (urgency == null) continue;
      if (maxUrgency == null || urgency > maxUrgency) {
        maxUrgency = urgency;
        urgentThings = {thing};
      } else if (maxUrgency == urgency) {
        urgentThings.add(thing);
      }
    }
    if (urgentThings.length == 1) return urgentThings.first;

    // DURATION
    Set<ThingFS> toSortByDuration = urgentThings.isEmpty ? {...filteredThings} : {...urgentThings};
    Set<ThingFS> longThings = {};
    int maxDuration = -1;
    for (ThingFS thing in toSortByDuration) {
      int duration = thing.expectedDuration.inSeconds;
      if (duration > maxDuration) {
        maxDuration = duration;
        longThings = {thing};
      } else if (maxDuration == duration) {
        longThings.add(thing);
      }
    }
    if (longThings.length == 1) return longThings.first;

    List<ThingFS> remainingThings = [...longThings];

    //*************// Averaged comparisons - properties of the Thing that are not critical but might help with the sort //*************//
    remainingThings.sort((a, b) {
      int sortingValue = 0;
      int sortingElements = 0;

      // DATE REJECTION
      sortingValue += (a.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(b.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0));
      sortingElements++;

      // Add here other things to sort by
      // ...

      return (sortingValue / sortingElements).round();
    });

    return filteredThings.firstOrNull;
  }

  /// Returns a list of the things, in order, predicted to be done by the user during the session
  static List<ThingFS> getSchedule({
    Set<String>? avoidedGroups,
    Set<ThingFS>? thingsToSchedule,
    Set<DependencyFS>? allDependencies,
    DateTime? start,
    required DateTime endOfAvailableTime,
  }) {
    // Debug.logDev(signature: "🔍 ", messageColor: ColorsConsole.blue, "Things IDs to schedule: ${thingsToSchedule?.map((e) => e.id).toList().join(", ")}");
    thingsToSchedule ??= LoggedUserService().thingsNotCompleted;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    start ??= DateTime.now();

    // Ensure that thingsToSchedule does not contain duplicated data
    Debug.logWarningIf(thingsToSchedule.map((e) => e.id).toSet().length != thingsToSchedule.length, "Duplicated elements in thingsToSchedule.");

    Duration remainingTime = endOfAvailableTime.difference(start);

    List<ThingFS> scheduledThings = [];
    Set<ThingFS> completedThings = {};
    DateTime thingStart = start;
    int iterations = 0;
    const int maxIterations = 2500;

    while (remainingTime.inMinutes > 0 && thingsToSchedule.isNotEmpty && iterations <= maxIterations) {
      iterations++;
      ThingFS? bestThing = getBest(
        allThings: {...thingsToSchedule, ...completedThings},
        allDependencies: allDependencies,
        availableTime: remainingTime,
        date: thingStart,
        avoidedGroups: avoidedGroups,
      );
      if (bestThing == null) {
        DateTime? newNewlyAvailableThingAt = _momentAtWhichTheNextThingBecomesAvailable(things: thingsToSchedule, after: thingStart);
        DateTime? newlyAvailableThingAt;
        newlyAvailableThingAt = newNewlyAvailableThingAt;
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt.add(const Duration(minutes: 1));
          remainingTime = endOfAvailableTime.difference(thingStart);
        } else {
          // Nothing else can be added to the schedule
          break;
        }
      } else {
        if (bestThing.isThereEnoughTime(remainingAvailableDuration: remainingTime)) {
          scheduledThings.add(bestThing);
          completedThings.add(bestThing.copyWith(completionDates: [...bestThing.completionDates, thingStart.add(bestThing.expectedDuration)]));
          remainingTime -= bestThing.expectedDuration;
          thingStart = thingStart.add(bestThing.expectedDuration);
        }
        thingsToSchedule.remove(bestThing);
      }
    }
    Debug.logWarningIf(iterations >= maxIterations, "Exited schedule loop after $iterations iterations to avoid infinite loop. Something did probably go wrong.");
    return scheduledThings;
  }

  /// Sets up a new active Thing for the logged user
  static void updateActiveThing(BuildContext context, {Duration? remainingTime}) {
    remainingTime ??= LoggedUserService().userNotifier.value!.remainingAvailableTime();
    int availableTimeInSeconds = remainingTime.inSeconds;
    if (availableTimeInSeconds <= 0) {
      showSessionDurationPicker(context);
    } else {
      ThingFS? selectedThing = PrioritizationAlgorithm.getBest(availableTime: Duration(seconds: availableTimeInSeconds));
      if (selectedThing != null) {
        UserRepository().updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
      } else {
        showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(localizedText(context).noThingToActivateFound),
                content: Text(localizedText(context).noThingToActivateFoundExplanation),
                actions: [
                  TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).okay)),
                ],
              );
            });
      }
    }
  }

  /// If [includeOnlyThoseThatCanBeDoneAtGivenDate] the filtering will remove all blocked things. If false, all Things that "require work" will be returned, no matter the dependencies, startDate, ...
  static Set<ThingFS> getThingsToDo({
    Set<ThingFS>? allThings,
    Set<DependencyFS>? allDependencies,
    Set<ThingFS>? thingsToFilter,
    DateTime? date,
    DateTime? endAvailableTime,
    Set<String>? unmetNeeds,
    bool includeOnlyThoseThatCanBeDoneAtGivenDate = false,
  }) {
    allThings ??= LoggedUserService().thingsNotifier.value;
    thingsToFilter ??= LoggedUserService().thingsNotifier.value;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.remainingAvailableTime(date: date));

    Set<ThingFS> thingsThatAreRequiredByAnyOtherThing = ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    Set<ThingFS> notBlockedThings = thingsToFilter.where((ThingFS thing) {
      if (includeOnlyThoseThatCanBeDoneAtGivenDate &&
          !thing.readyToDo(
            date: date,
            endAvailableTime: endAvailableTime,
            allThings: allThings,
            allDependencies: allDependencies,
            unmetNeeds: unmetNeeds,
            thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing,
          )) {
        return false;
      }
      return !thing.temporallyOrFullyFinished(date: date);
    }).toSet();

    return notBlockedThings;
  }

  static DateTime? _momentAtWhichTheNextThingBecomesAvailable({required Set<ThingFS> things, required DateTime after}) {
    DateTime? earliest;

    for (ThingFS thing in things) {
      DateTime? thingExecutionDate = thing.nextExecutionDate(date: after);
      if (thingExecutionDate != null) {
        if (earliest == null || thingExecutionDate.isBefore(earliest)) {
          if (thingExecutionDate.isAfter(after)) {
            earliest = thingExecutionDate;
          }
        }
      }
    }

    return earliest;
  }

  /// Should never be used unless for debugging purposes, it can be very resource-intensive process
  static List<ThingFS> getSorted({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, DateTime? date, DateTime? endAvailableTime}) {
    allThings ??= LoggedUserService().thingsNotifier.value;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.remainingAvailableTime(date: date));
    List<ThingFS> sorted = [];

    while (allThings.isNotEmpty) {
      ThingFS? bestThing = getBest(allThings: allThings, allDependencies: allDependencies, date: date, availableTime: endAvailableTime.difference(date));

      if (bestThing == null) {
        break;
      }

      sorted.add(bestThing);
      allThings.remove(bestThing);
    }

    return sorted;
  }
}
