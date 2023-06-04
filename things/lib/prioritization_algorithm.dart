import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class PrioritizationAlgorithm {
  static List<ThingFS> getSorted({required Set<ThingFS> things, required Set<DependencyFS> dependencies, required UserFS user}) {
    List<ThingRef> dependentThings = dependencies.map((e) => ThingRef(thingId: e.dependent.thingId, groupId: e.dependent.groupId)).toList(); // Things that are dependent on other things
    List<ThingFS> filteredThings = things.toList();
    // UserFS loggedUser = LoggedUserProvider.instance.user;

    filteredThings.removeWhere((thing) {
      return (thing.completionDate != null) ||
          (dependentThings.contains(thing.asRef())) ||
          (thing.deletionDate != null) ||
          (!_isThereEnoughTime(
            remainingSessionDuration: user.sessionDuration == null ? null : UserFS.getRemainingSessionTime(user: user),
            thing: thing,
          )) ||
          _hasBeenRejectedRecently(
            user: user,
            thing: thing,
          ) ||
          thing.startDate != null && thing.startDate!.isAfter(DateTime.now());
    });

    filteredThings.sort((a, b) {
      // PRIORITY
      int prioritySort = -a.priority.compareTo(b.priority);
      if (prioritySort != 0) return prioritySort;

      // DURATION
      if (a.durationMin == null && a.durationMax == null && a.durationMin != b.durationMin && a.durationMax != b.durationMax) return -1;
      double averageA = ((a.durationMin?.inMinutes ?? 0) + (a.durationMax?.inMinutes ?? (a.durationMin?.inMinutes ?? 0))) / 2;
      double averageB = ((b.durationMin?.inMinutes ?? 0) + (b.durationMax?.inMinutes ?? (b.durationMin?.inMinutes ?? 0))) / 2;
      int durationSort = -averageA.compareTo(averageB);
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
}
