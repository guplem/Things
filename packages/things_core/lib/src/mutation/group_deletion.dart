import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/mutation/user_mutations.dart";
import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/user/user_fs.dart";

/// The writes that delete a group together with its Things. See [GroupDeletion.plan].
class GroupDeletionPlan {
  /// The Things of the group, split into the commits that delete them.
  final List<List<ThingFS>> thingDeleteBatches;

  /// The Things in other groups that depend on the group, each with the fields of its partial update
  /// (`dependencies` without the dependencies on the group, and `updateDate`).
  final Map<ThingFS, Map<String, dynamic>> dependantUpdates;

  /// The fields of the partial update of the user document; empty when the user does not refer to the group.
  final Map<String, dynamic> userFields;

  const GroupDeletionPlan({required this.thingDeleteBatches, required this.dependantUpdates, required this.userFields});

  List<ThingFS> get thingsToDelete => <ThingFS>[for (final List<ThingFS> batch in thingDeleteBatches) ...batch];
}

/// The pure part of the deletion of a group. Clients (the app and the CLI) write the plan in this order:
///
/// 1. the [GroupDeletionPlan.dependantUpdates], so no Thing in another group keeps a dependency on the group;
/// 2. the [GroupDeletionPlan.thingDeleteBatches], one commit each, while the group still exists:
///    `firestore.rules` allow a Thing write only after a `get()` of its group;
/// 3. the [GroupDeletionPlan.userFields] and the delete of the group document, in the last commit.
///
/// A failure in the middle leaves the group and its remaining Things reachable, so running the deletion again
/// finishes it. Step 1 matches dependencies by group, not by Thing, so it also finds the dependencies on Things
/// that an earlier, interrupted run already deleted.
abstract final class GroupDeletion {
  /// Each Thing write makes `firestore.rules` call `get()` of its group. Firestore allows 20 such calls per commit
  /// and does not say whether repeated calls of one document count once (issue #84), so a commit holds at most
  /// this many Thing writes.
  static const int maxThingWritesPerCommit = 10;

  static GroupDeletionPlan plan({required String groupId, required Iterable<ThingFS> allThings, required UserFS user, required DateTime now}) {
    final List<ThingFS> things = allThings.where((ThingFS thing) => thing.groupId == groupId).toList();
    return GroupDeletionPlan(
      thingDeleteBatches: <List<ThingFS>>[
        for (int start = 0; start < things.length; start += maxThingWritesPerCommit)
          things.sublist(start, start + maxThingWritesPerCommit > things.length ? things.length : start + maxThingWritesPerCommit),
      ],
      dependantUpdates: <ThingFS, Map<String, dynamic>>{
        for (final ThingFS other in allThings)
          if (other.groupId != groupId && other.dependencies.any((Dependency dependency) => dependency.groupId == groupId))
            other: _dependantFields(other, groupId, now),
      },
      userFields: _userFields(user, groupId, now),
    );
  }

  static Map<String, dynamic> _dependantFields(ThingFS dependant, String groupId, DateTime now) {
    final Map<String, dynamic> all = dependant
        .copyWith(dependencies: dependant.dependencies.where((Dependency dependency) => dependency.groupId != groupId).toSet(), updateDate: now)
        .toMap();
    return <String, dynamic>{"dependencies": all["dependencies"], "updateDate": all["updateDate"]};
  }

  static Map<String, dynamic> _userFields(UserFS user, String groupId, DateTime now) {
    final Map<String, dynamic> fields = <String, dynamic>{};
    if (user.activeThingGroup == groupId) {
      fields.addAll(UserMutations.setActiveThing(user: user, newThing: null, removeActiveThingIfEqualsGivenThing: false, now: now));
    }
    final UserFS pruned = user.copyWith(
      avoidedGroups: user.avoidedGroups.where((String id) => id != groupId).toSet(),
      unmetNeeds: Map<String, Set<String>>.from(user.unmetNeeds)..remove(groupId),
    );
    final Map<String, dynamic> stored = pruned.toMap();
    if (user.avoidedGroups.contains(groupId)) fields["avoidedGroups"] = stored["avoidedGroups"];
    if (user.unmetNeeds.containsKey(groupId)) fields["unmetGroupNeeds"] = stored["unmetGroupNeeds"];
    return fields;
  }
}
