import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class RFPS {
  static List<ThingFS> getPrioritizedThings({required Set<ThingFS> things, required Set<DependencyFS> dependencies, required UserFS user}) {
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
          ));
    });
    // filteredThings.sort((a, b) => -a.priority.compareTo(b.priority));

    filteredThings.sort((a, b) {
      int prioritySort = -a.priority.compareTo(b.priority);
      if (prioritySort == 0) {
        final int dateRejectionSort = (a.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo((b.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)));
        if (dateRejectionSort == 0) {
          return (a.durationMin ?? const Duration(minutes: 0)).compareTo((b.durationMin ?? const Duration(minutes: 0)));
        }
        return dateRejectionSort;
      }
      return prioritySort;
    });

    return filteredThings;
  }

  static bool _isThereEnoughTime({required ThingFS thing, required Duration? remainingSessionDuration}) {
    if (remainingSessionDuration == null) return true;
    bool? enough = thing.durationMin == null ? null : thing.durationMin!.compareTo(remainingSessionDuration) <= 0;
    enough ??= thing.durationMax == null ? true : thing.durationMinSpeculated!.compareTo(remainingSessionDuration) <= 0;
    Debug.logDev(
        "Enough=$enough\nDuration min: ${thing.durationMin.toString()}\nDuration max: ${thing.durationMax.toString()}\nDuration min speculated:${thing.durationMinSpeculated.toString()}\nRemaining session duration: ${remainingSessionDuration.toString()}");
    return enough;
  }
}
