import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/thing/model/thing_fs.dart';

// TODO and FIXME: Figure out a better name, I do no understand what this stands for nor why this is a completely separated class
// REMOVE THIS LINE AFTER RENAMING
// ignore_for_file: file_names
class RFPS {
  static Future<List<ThingFS>> getSortedThings() async {
    List<ThingFS> things = await ThingFS.thingsOfAllGroupsOfLoggedUserFuture(); // TODO: Cache this data (?)
    List<DependencyFS> dependencies = []; // TODO: DependencyFS.getAllDependenciesOfUserGroups();
    List<String> dependentThings = dependencies.map((e) => e.dependentId).toList(); // Things that are dependent on other things
    List<ThingFS> filteredThings = things;
    filteredThings = filteredThings.where((thing) => thing.completionDate == null).toList();
    filteredThings = filteredThings.where((thing) => !dependentThings.contains(thing.id)).toList();
    // TODO: Use score system (each thing does have a score that is set depending on its priority, its dependencies, etc.)
    // TODO: take into account the current session's limitations
    filteredThings.sort((a, b) => a.priority.compareTo(b.priority));
    return filteredThings;
  }
}
