import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/utils/debug.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class PrioritizationAlgorithm {
  /// The algorithm REQUIRES to have ALL things and ALL dependencies related to the user. They can be obtained from LoggedUserProvider.instance
  static List<ThingFS> getSorted({required Set<ThingFS> allThings, required Set<DependencyFS> allDependencies, required UserFS user}) {
    List<ThingRef> referenceToThingsThatAreRequiredByOtherThings =
        allDependencies.map((e) => ThingRef(thingId: e.required.thingId, groupId: e.required.groupId)).toList(); // Things that are dependent on other things
    List<ThingFS> requiredThings = allThings.where((element) => referenceToThingsThatAreRequiredByOtherThings.contains(element.asRef())).toList(); // Things that are dependent on other things

    List<ThingFS> filteredThings = allThings.toList();
    filteredThings.removeWhere((thing) {
      return (thing.completionDate != null) ||
          (_hasRequirement(thingsThatAreRequiredByAny: requiredThings, allDependencies: allDependencies, thing: thing)) ||
          (thing.deletionDate != null) ||
          (!_isThereEnoughTime(
            remainingSessionDuration: user.sessionDuration == null ? null : UserFS.getRemainingSessionTime(user: user),
            thing: thing,
          )) ||
          _hasBeenRejectedRecently(
            user: user,
            thing: thing,
          ) ||
          thing.startDate != null && thing.startDate!.isAfter((user.sessionStart?.isAfter(DateTime.now()) ?? false) ? user.sessionStart! : DateTime.now());
    });

    filteredThings.sort((a, b) {
      // PRIORITY
      int prioritySort = -a.priority.compareTo(b.priority);
      if (prioritySort != 0) return prioritySort;

      // DURATION
      if (a.durationMin == null && a.durationMax == null && a.durationMin != b.durationMin && a.durationMax != b.durationMax) return -1;
      // double averageA = ((a.durationMin?.inMinutes ?? 0) + (a.durationMax?.inMinutes ?? (a.durationMin?.inMinutes ?? 0))) / 2;
      // double averageB = ((b.durationMin?.inMinutes ?? 0) + (b.durationMax?.inMinutes ?? (b.durationMin?.inMinutes ?? 0))) / 2;
      int durationSort = -a.durationAverage.compareTo(b.durationAverage);
      if (durationSort != 0) return durationSort;

      // DATE REJECTION
      final int dateRejectionSort = (a.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(b.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0));
      if (dateRejectionSort != 0) return dateRejectionSort;

      // They are equally important, wow!
      return 0;
    });

    return filteredThings;
  }

  static bool _isThereEnoughTime({required ThingFS thing, required Duration? remainingSessionDuration}) {
    if (remainingSessionDuration == null || remainingSessionDuration.inSeconds < 1) return true;
    bool? enough = thing.durationMin == null ? null : thing.durationMin!.compareTo(remainingSessionDuration) <= 0;
    enough ??= thing.durationMax == null ? true : thing.durationMinSpeculated!.compareTo(remainingSessionDuration) <= 0;
    // Debug.logDev("Enough=$enough\nDuration min: ${thing.durationMin.toString()}\nDuration max: ${thing.durationMax.toString()}\nDuration min speculated:${thing.durationMinSpeculated.toString()}\nRemaining session duration: ${remainingSessionDuration.toString()}");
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

  static List<ThingFS> getScheduled({required Set<ThingFS> things, required Set<DependencyFS> dependencies, required UserFS user}) {
    Duration remainingTime = UserFS.getRemainingSessionTime(user: user);
    List<ThingFS> scheduledThings = [];
    DateTime thingStart = DateTime.now();
    while (remainingTime.inSeconds > 0 && things.isNotEmpty) {
      List<ThingFS> sortedThings = getSorted(allThings: things, allDependencies: dependencies, user: user.copyWith(sessionStart: thingStart, sessionDuration: remainingTime));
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
        if (first.durationAverage <= remainingTime) {
          remainingTime -= first.durationAverage;
          thingStart = thingStart.add(first.durationAverage);
          scheduledThings.add(first);
        }
        things.remove(first);
      }
    }
    return scheduledThings;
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

  static bool _hasRequirement({required List<ThingFS> thingsThatAreRequiredByAny, required Set<DependencyFS> allDependencies, required ThingFS thing}) {
    thingsThatAreRequiredByAny.removeWhere((thingDependency) => thingDependency.completionDate != null || thingDependency.deletionDate != null);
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
