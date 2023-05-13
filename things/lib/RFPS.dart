import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System

class RFPS {
  static List<ThingFS> getPrioritizedThings({required Set<ThingFS> things, required Set<DependencyFS> dependencies}) {
    List<String> dependentThings = dependencies.map((e) => e.dependent.thingId).toList(); // Things that are dependent on other things
    List<ThingFS> filteredThings = things.toList();
    UserFS loggedUser = LoggedUserProvider.instance.user;

    filteredThings.removeWhere((thing) {
      return (thing.completionDate != null) ||
          (dependentThings.contains(thing.id)) ||
          (thing.deletionDate != null) ||
          (!_isThereEnoughTime(thing: thing, remainingSessionDuration: loggedUser.sessionDuration == null ? null : UserFS.getRemainingSessionTime(user: loggedUser)));
    });
    filteredThings.sort((a, b) => a.priority.compareTo(b.priority));
    return filteredThings;
  }

  static bool _isThereEnoughTime({required ThingFS thing, required Duration? remainingSessionDuration}) {
    if (remainingSessionDuration == null) return true;
    bool? enough = thing.durationMin == null ? null : thing.durationMin!.compareTo(remainingSessionDuration) <= 0;
    enough ??= (thing.durationMax?.compareTo(remainingSessionDuration) ?? -1) <= 0;
    return enough;
  }
}
