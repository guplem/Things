import "dart:math";
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class PrioritizationAlgorithm {
  /// The algorithm REQUIRES to have ALL things and ALL dependencies related to the user. They can be obtained from LoggedUserProvider.instance
  static ThingFS? getBest({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    allThings ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    List<ThingFS> filteredThings =
        getThingsToDo(thingsToFilter: allThings.toSet(), user: user, date: date, includeOnlyThoseThatCanBeDoneAtGivenDate: true, allDependencies: allDependencies, allThings: allThings).toList();

    // This code creates a list called priority that contains all the elements in allThings that have the highest priority. The where method is used to filter the elements of allThings based on whether their priority is equal to the maximum priority of all elements in allThings. The reduce method is used to find the maximum priority of all elements in allThings, and this value is used as the filter criterion.
    filteredThings = filteredThings.where((thing) => thing.priority == filteredThings.map((e) => e.priority).reduce(max)).toList();

    // Keep only those that are part of a group with the highest priority value
    // TODO: implement code to keep only those that are part of a group with the highest priority value

    //*************// Key comparisons - properties of the Thing that are critical //*************//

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

    return filteredThings.firstOrNull();
  }

  /// Returns a list of the things, in order, predicted to be done by the user during the session
  static List<ThingFS> getSchedule({Set<ThingFS>? thingsToSchedule, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    thingsToSchedule ??= LoggedUserProvider.instance.thingsNotCompleted;
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    date ??= DateTime.now();
    Duration remainingTime = UserFS.getRemainingSessionTime(user: user, date: date);

    List<ThingFS> scheduledThings = [];
    Set<ThingFS> completedThings = {};
    DateTime thingStart = date;
    int iterations = 0;
    const int maxIterations = 2500;

    while (remainingTime.inMinutes > 0 && thingsToSchedule.isNotEmpty && iterations <= maxIterations) {
      iterations++;
      ThingFS? bestThing = getBest(allThings: {...thingsToSchedule, ...completedThings}, allDependencies: allDependencies, user: user.copyWith(sessionStart: thingStart, sessionDuration: remainingTime), date: thingStart);
      if (bestThing == null) {
        DateTime? newNewlyAvailableThingAt = _momentAtWhichTheNextThingBecomesAvailable(things: thingsToSchedule, after: thingStart);
        DateTime? newlyAvailableThingAt;
        newlyAvailableThingAt = newNewlyAvailableThingAt;
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt.add(const Duration(minutes: 1));
          remainingTime = UserFS.getRemainingSessionTime(user: user, date: thingStart);
        } else {
          // Nothing else can be added to the schedule
          break;
        }
      } else {
        if (bestThing.isThereEnoughTime(remainingSessionDuration: remainingTime)) {
          scheduledThings.add(bestThing);
          completedThings.add(bestThing.copyWith(completionDates: [...bestThing.completionDates, thingStart.add(bestThing.expectedDuration)]));
          remainingTime -= bestThing.expectedDuration;
          thingStart = thingStart.add(bestThing.expectedDuration);
        }
        thingsToSchedule.remove(bestThing);
      }
    }
    Debug.logWarning(iterations >= maxIterations, "Exited schedule loop after $iterations iterations to avoid infinite loop something went wrong.");
    return scheduledThings;
  }

  /// Sets up a new active thing for the logged user
  static void updateActiveThing(BuildContext context, {UserFS? user}) {
    user ??= LoggedUserProvider.instance.user;
    int sessionInSeconds = UserFS.getRemainingSessionTime(user: user).inSeconds;
    if (sessionInSeconds <= 0) {
      showSessionDurationPicker(context);
    } else {
      ThingFS? selectedThing = PrioritizationAlgorithm.getBest(user: user);
      if (selectedThing != null) {
        UserFS.updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
      } else {
        showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: Text(localizedText(context).noThingToActivateFound),
                content: Text(localizedText(context).noThingToActivateFoundExplanation),
                actions: [
                  TextButton(onPressed: () => context.router.pop(), child: Text(localizedText(context).okay)),
                ],
              );
            });
      }
    }
  }

  /// If [includeOnlyThoseThatCanBeDoneAtGivenDate] the filtering will take into account the dependencies, session duration, recent rejections, ... If false, all Things that "require work" will be returned
  static Set<ThingFS> getThingsToDo(
      {Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsToFilter, UserFS? user, DateTime? date, bool includeOnlyThoseThatCanBeDoneAtGivenDate = false}) {
    allThings ??= LoggedUserProvider.instance.things;
    thingsToFilter ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    Set<ThingFS> thingsThatAreRequiredByAnyOtherThing = ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    Set<ThingFS> notBlockedThings = thingsToFilter.where((ThingFS thing) {
      return false == thing.blocked(date: date, user: user, allThings: allThings, allDependencies: allDependencies, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);
      // return thing.canBeDone(
      //     allThings: allThings,
      //     date: date,
      //     includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate,
      //     user: user!,
      //     thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing,
      //     allDependencies: allDependencies);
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

  /// Should never be used unless fer debugging purposes, it can be very resource-intensive process
  static List<ThingFS> getSorted({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    allThings ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();
    List<ThingFS> sorted = [];

    while (allThings.isNotEmpty) {
      ThingFS? bestThing = getBest(allThings: allThings, allDependencies: allDependencies, user: user, date: date);

      if (bestThing == null) {
        break;
      }

      sorted.add(bestThing);
      allThings.remove(bestThing);
    }

    return sorted;
  }
}
