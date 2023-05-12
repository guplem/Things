import "dart:async";

import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";

// ignore_for_file: file_names
// Stands for Rejection Feed Prioritization System
class RFPS {


  static Future<List<ThingFS>> getSortedThings() async {
    List<ThingFS> things = await ThingFS.thingsOfAllGroupsOfLoggedUserFuture(); // TODO: Cache this data (?)
    List<DependencyFS> dependencies = []; // TODO: DependencyFS.getAllDependenciesOfUserGroups();
    List<String> dependentThings = dependencies.map((e) => e.dependent.thingId).toList(); // Things that are dependent on other things
    List<ThingFS> filteredThings = things;
    filteredThings.removeWhere((thing) {
      return (thing.completionDate != null) || (dependentThings.contains(thing.id)) || (thing.deletionDate != null);
    });
    // TODO: Use score system (each thing does have a score that is set depending on its priority, its dependencies, etc.)
    // TODO: take into account the current session's limitations
    filteredThings.sort((a, b) => a.priority.compareTo(b.priority));
    return filteredThings;
  }


}
