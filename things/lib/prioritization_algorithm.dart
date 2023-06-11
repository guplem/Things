import "dart:math";

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class PrioritizationAlgorithm {
  /// The algorithm REQUIRES to have ALL things and ALL dependencies related to the user. They can be obtained from LoggedUserProvider.instance
  static ThingFS? getBest({Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    allThings ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    // This code creates a list called priority that contains all the elements in allThings that have the highest priority. The where method is used to filter the elements of allThings based on whether their priority is equal to the maximum priority of all elements in allThings. The reduce method is used to find the maximum priority of all elements in allThings, and this value is used as the filter criterion.
    List<ThingFS> filteredThings = allThings.where((thing) => thing.priority == allThings!.map((e) => e.priority).reduce(max)).toList();

    // Keep only those that are part of a group with the highest priority value
    // TODO: implement code to keep only those that are part of a group with the highest priority value

    filteredThings =
        getThingsToDo(thingsToFilter: filteredThings.toSet(), user: user, date: date, includeOnlyThoseThatCanBeDoneNow: false, allDependencies: allDependencies, allThings: allThings).toList();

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
    Set<ThingFS> toSortByDuration = urgentThings.isEmpty ? Set.of(filteredThings) : Set.of(urgentThings);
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

    List<ThingFS> remainingThings = List.of(longThings);

    //*************// Averaged comparisons - properties of the Thing that are not critical but might help with the sort //*************//
    remainingThings.sort((a, b) {
      double sortingValue = 0;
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
  static List<ThingFS> getScheduled({Set<ThingFS>? thingsToSchedule, Set<DependencyFS>? allDependencies, UserFS? user, DateTime? date}) {
    thingsToSchedule ??= LoggedUserProvider.instance.thingsToDo;
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    date ??= DateTime.now();
    Duration remainingTime = UserFS.getRemainingSessionTime(user: user, at: date);
    List<ThingFS> scheduledThings = [];
    DateTime thingStart = DateTime.now();
    while (remainingTime.inSeconds > 0 && thingsToSchedule.isNotEmpty) {
      ThingFS? bestThing = getBest(allThings: thingsToSchedule, allDependencies: allDependencies, user: user.copyWith(sessionStart: thingStart, sessionDuration: remainingTime), date: thingStart);
      if (bestThing == null) {
        DateTime? newlyAvailableThingAt = _momentAtWhichTheNextThingBecomesAvailable(things: thingsToSchedule, after: thingStart);
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt;
          remainingTime = UserFS.getRemainingSessionTime(user: user, at: thingStart);
        } else {
          // Nothing else can be added to the schedule
          break;
        }
      } else {
        if (bestThing.expectedDuration <= remainingTime) {
          remainingTime -= bestThing.expectedDuration;
          thingStart = thingStart.add(bestThing.expectedDuration);
          scheduledThings.add(bestThing);
        }
        thingsToSchedule.remove(bestThing);
      }
    }
    return scheduledThings;
  }

  /// Sets up a new active thing for the logged user
  static void updateActiveThing(BuildContext context) {
    int sessionInSeconds = UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user).inSeconds;
    if (sessionInSeconds <= 0) {
      showSessionDurationPicker(context);
    } else {
      ThingFS? selectedThing = LoggedUserProvider.instance.topPrioritizedThing;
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

  /// If [includeOnlyThoseThatCanBeDoneNow] the filtering will take into account the dependencies, session duration, recent rejections, ... If false, all Things that "require work" will be returned
  static Set<ThingFS> getThingsToDo(
      {Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsToFilter, UserFS? user, DateTime? date, bool includeOnlyThoseThatCanBeDoneNow = false}) {
    allThings ??= LoggedUserProvider.instance.things;
    thingsToFilter ??= LoggedUserProvider.instance.things;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    user ??= LoggedUserProvider.instance.user;
    date ??= DateTime.now();

    List<ThingRef> referenceToThingsThatAreRequiredByOtherThings =
        allDependencies.map((e) => ThingRef(thingId: e.required.thingId, groupId: e.required.groupId)).toList(); // Things that are dependent on other things
    Set<ThingFS> requiredThings = allThings.where((element) => referenceToThingsThatAreRequiredByOtherThings.contains(element.asRef())).toSet(); // Things that are dependent on other things

    thingsToFilter.removeWhere((thing) {
      return (thing.isCompleted(date: date)) ||
          thing.startDate != null && thing.startDate!.isAfter(date!) || //thing.startDate!.isAfter((user.sessionStart?.isAfter(date!) ?? false) ? user.sessionStart! : date!) ||
          thing.endDate != null && thing.endDate!.isBefore(date!) || //thing.endDate!.isBefore((user.sessionStart?.isAfter(date!) ?? false) ? user.sessionStart! : date!) ||
          thing.deletionDate != null ||
          (!includeOnlyThoseThatCanBeDoneNow && (thing.weeklySchedule?.isDateExcluded(date!) ?? false)) ||
          (!includeOnlyThoseThatCanBeDoneNow && (!_isThereEnoughTime(remainingSessionDuration: user!.sessionDuration == null ? null : UserFS.getRemainingSessionTime(user: user), thing: thing))) ||
          (!includeOnlyThoseThatCanBeDoneNow && _hasBeenRejectedRecently(user: user!, thing: thing)) ||
          (!includeOnlyThoseThatCanBeDoneNow && (_hasRequirement(date: date!, thingsThatAreRequiredByAny: requiredThings, allDependencies: allDependencies!, thing: thing))) ||

          // Next line is there just for code aesthetics
          false;
    });
    return thingsToFilter;
  }

  static bool _isThereEnoughTime({required ThingFS thing, required Duration? remainingSessionDuration}) {
    if (remainingSessionDuration == null || remainingSessionDuration.inSeconds < 1) return true;
    bool? enough = thing.durationMin.compareTo(remainingSessionDuration) <= 0;
    return enough;
  }

  static bool _hasBeenRejectedRecently({required UserFS user, required ThingFS thing}) {
    if (thing.lastRejection == null) {
      return false;
    }

    DateTime limitDateTime = DateTime.now().subtract(const Duration(minutes: 15));

    if (thing.lastRejection!.isAfter(limitDateTime)) {
      return true;
    }

    if (UserFS.getRemainingSessionTime(user: user).inSeconds > 0 && thing.lastRejection!.isAfter(user.sessionStart ?? limitDateTime)) {
      return true;
    }

    return false;
  }

  static DateTime? _momentAtWhichTheNextThingBecomesAvailable({required Set<ThingFS> things, required DateTime after}) {
    ThingFS? thingThatCanStartTheSoonest;

    for (ThingFS thing in things) {
      if (thing.startDate?.isAfter(after) ?? false) {
        if (thingThatCanStartTheSoonest?.startDate!.isAfter(thing.startDate!) ?? true) {
          thingThatCanStartTheSoonest = thing;
        }
      }
    }

    return thingThatCanStartTheSoonest?.startDate;
  }

  static bool _hasRequirement({required Set<ThingFS> thingsThatAreRequiredByAny, required Set<DependencyFS> allDependencies, required ThingFS thing, required DateTime date}) {
    thingsThatAreRequiredByAny.removeWhere((thingDependency) => !thingDependency.needsWork(date: date) || thingDependency.deletionDate != null);
    Iterable<ThingRef> filteredThingsRequiredByAny = thingsThatAreRequiredByAny.map((e) => e.asRef());

    Iterable<DependencyFS> depUponThingDepends = allDependencies.where((dependency) {
      return dependency.dependent.thingId == thing.id && dependency.dependent.groupId == thing.groupId;
    });
    if (depUponThingDepends.isEmpty) return false;

    for (DependencyFS depOfThing in depUponThingDepends) {
      if (filteredThingsRequiredByAny.contains(ThingRef(thingId: depOfThing.required.thingId, groupId: depOfThing.required.groupId))) {
        return true;
      }
    }
    return false;
  }
}
