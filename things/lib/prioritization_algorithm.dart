import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/l10n/wrapper.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class PrioritizationAlgorithm {
  /// The algorithm REQUIRES to have ALL things and ALL dependencies related to the user. They can be obtained from LoggedUserProvider.instance
  /// If [removeLimited] the filtering will take into account the dependencies, session duration, recent rejections, ... If false, all Things that "require work" will be returned
  static List<ThingFS> filter({required Set<ThingFS> allThings, required Set<DependencyFS> allDependencies, required UserFS user, DateTime? date, bool sort = true, bool removeRestricted = true}) {
    date ??= DateTime.now();
    List<ThingRef> referenceToThingsThatAreRequiredByOtherThings =
        allDependencies.map((e) => ThingRef(thingId: e.required.thingId, groupId: e.required.groupId)).toList(); // Things that are dependent on other things
    List<ThingFS> requiredThings = allThings.where((element) => referenceToThingsThatAreRequiredByOtherThings.contains(element.asRef())).toList(); // Things that are dependent on other things

    List<ThingFS> filteredThings = allThings.toList();
    filteredThings.removeWhere((thing) {
      return (thing.isCompleted(date: date)) ||
          (removeRestricted && (_hasRequirement(date: date!, thingsThatAreRequiredByAny: requiredThings, allDependencies: allDependencies, thing: thing))) ||
          (thing.deletionDate != null) ||
          (removeRestricted && (!_isThereEnoughTime(remainingSessionDuration: user.sessionDuration == null ? null : UserFS.getRemainingSessionTime(user: user), thing: thing))) ||
          (removeRestricted && _hasBeenRejectedRecently(user: user, thing: thing)) ||
          thing.startDate != null && thing.startDate!.isAfter(date!) || //thing.startDate!.isAfter((user.sessionStart?.isAfter(date!) ?? false) ? user.sessionStart! : date!) ||
          thing.endDate != null && thing.endDate!.isBefore(date!) || //thing.endDate!.isBefore((user.sessionStart?.isAfter(date!) ?? false) ? user.sessionStart! : date!) ||
          (removeRestricted && (thing.weeklySchedule?.isDateExcluded(date!) ?? false)) ||
          // Next line is there just for code aesthetics
          false;
    });

    if (sort) {
      filteredThings.sort((a, b) {
        // PRIORITY
        int prioritySort = -a.priority.compareTo(b.priority);
        if (prioritySort != 0) return prioritySort;

        // DURATION
        if (a.durationMin == null && a.durationMax == null && a.durationMin != b.durationMin && a.durationMax != b.durationMax) return -1;
        int durationSort = -a.expectedDuration.compareTo(b.expectedDuration);
        if (durationSort != 0) return durationSort;

        // DATE REJECTION
        final int dateRejectionSort = (a.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(b.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0));
        if (dateRejectionSort != 0) return dateRejectionSort;

        // They are equally important, wow!
        return 0;
      });
    }

    return filteredThings;
  }

  static List<ThingFS> getScheduled({Set<ThingFS>? things, Set<DependencyFS>? dependencies, UserFS? user}) {
    things ??= LoggedUserProvider.instance.thingsToDo;
    user ??= LoggedUserProvider.instance.user;
    dependencies ??= LoggedUserProvider.instance.dependencies;
    Duration remainingTime = UserFS.getRemainingSessionTime(user: user);
    List<ThingFS> scheduledThings = [];
    DateTime thingStart = DateTime.now();
    while (remainingTime.inSeconds > 0 && things.isNotEmpty) {
      List<ThingFS> sortedThings = filter(allThings: things, allDependencies: dependencies, user: user.copyWith(sessionStart: thingStart, sessionDuration: remainingTime), date: thingStart);
      if (sortedThings.isEmpty) {
        DateTime? newlyAvailableThingAt = _momentAtWhichTheNextThingBecomesAvailable(things: things, after: thingStart);
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt;
          remainingTime = UserFS.getRemainingSessionTime(user: user, at: thingStart);
        } else {
          // Nothing else can be added to the schedule
          break;
        }
      } else {
        ThingFS first = sortedThings.first;
        if (first.expectedDuration <= remainingTime) {
          remainingTime -= first.expectedDuration;
          thingStart = thingStart.add(first.expectedDuration);
          scheduledThings.add(first);
        }
        things.remove(first);
      }
    }
    return scheduledThings;
  }

  static bool _isThereEnoughTime({required ThingFS thing, required Duration? remainingSessionDuration}) {
    if (remainingSessionDuration == null || remainingSessionDuration.inSeconds < 1) return true;
    bool? enough = thing.durationMin == null ? null : thing.durationMin!.compareTo(remainingSessionDuration) <= 0;
    enough ??= thing.durationMax == null ? true : thing.durationMinSpeculated!.compareTo(remainingSessionDuration) <= 0;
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

  static bool _hasRequirement({required List<ThingFS> thingsThatAreRequiredByAny, required Set<DependencyFS> allDependencies, required ThingFS thing, required DateTime date}) {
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

  static void updateActiveThing(BuildContext context) {
    int sessionInSeconds = UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user).inSeconds;
    if (sessionInSeconds <= 0) {
      showSessionDurationPicker(context);
    } else {
      List<ThingFS> prioritizedThings = LoggedUserProvider.instance.thingsPrioritized;
      if (prioritizedThings.isNotEmpty) {
        ThingFS selectedThing = (LoggedUserProvider.instance.thingsPrioritized).first;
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
}
