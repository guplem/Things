import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/mutation/user_mutations.dart";
import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/user/user_fs.dart";

/// What the deletion of a group changes in the user document of the person who deletes it. See [GroupDeletion.userChanges].
///
/// Clients write [removeFromAvoidedGroups] and [removeUnmetNeeds] as field-level operations (an array remove and the
/// delete of one nested key), never as whole fields from a loaded copy, so a change made elsewhere is never lost.
class GroupDeletionUserChanges {
  /// The stored fields that clear the active Thing; empty when the active Thing is not of the group.
  final Map<String, dynamic> activeThingFields;

  /// Whether the group must leave `avoidedGroups` ([GroupDeletion.avoidedGroupsKey]).
  final bool removeFromAvoidedGroups;

  /// Whether the key of the group must leave `unmetGroupNeeds` ([GroupDeletion.unmetNeedsKey]).
  final bool removeUnmetNeeds;

  const GroupDeletionUserChanges({required this.activeThingFields, required this.removeFromAvoidedGroups, required this.removeUnmetNeeds});

  bool get isEmpty => activeThingFields.isEmpty && !removeFromAvoidedGroups && !removeUnmetNeeds;
}

/// The deletion of a group stopped because new Things kept appearing in the group. The group still exists.
class GroupDeletionException implements Exception {
  final String message;

  const GroupDeletionException(this.message);

  @override
  String toString() => "GroupDeletionException: $message";
}

/// The pure part of the deletion of a group together with its Things. The app and the CLI drive it with [run].
///
/// `firestore.rules` allow a Thing write only after a `get()` of its group, so the group goes last. A failure in the
/// middle leaves the group and its remaining Things reachable, so running the deletion again finishes it.
abstract final class GroupDeletion {
  /// Each Thing write makes `firestore.rules` call `get()` of its group. Firestore allows 20 such calls per commit
  /// and does not say whether repeated calls of one document count once (issue #84), so a commit holds at most
  /// this many Thing writes.
  static const int maxThingWritesPerCommit = 10;

  /// [run] reads the Things of the group again after each round of deletes. Someone who keeps adding Things could
  /// keep the loop going, so it stops after this many rounds and throws [GroupDeletionException].
  static const int maxDeleteRounds = 5;

  /// The stored keys that [userChanges] refers to.
  static const String avoidedGroupsKey = "avoidedGroups";
  static const String unmetNeedsKey = "unmetGroupNeeds";

  /// Splits [items] into the commits of at most [maxThingWritesPerCommit] writes.
  static List<List<T>> commits<T>(List<T> items) => <List<T>>[
    for (int start = 0; start < items.length; start += maxThingWritesPerCommit)
      items.sublist(start, start + maxThingWritesPerCommit > items.length ? items.length : start + maxThingWritesPerCommit),
  ];

  /// The Things that may depend on the group [groupId]: the Things of [things] in the other groups of [memberGroupIds]
  /// (the groups that the person is a member of now) with a dependency on the group.
  ///
  /// A client's copy of [things] can be stale (the app's cache), so the client reads each candidate again before it
  /// writes, and computes the write from that fresh copy with [dependantFields].
  static List<ThingFS> dependantsOf({required String groupId, required Iterable<ThingFS> things, required Set<String> memberGroupIds}) => <ThingFS>[
    for (final ThingFS thing in things)
      if (thing.groupId != groupId &&
          memberGroupIds.contains(thing.groupId) &&
          thing.dependencies.any((Dependency dependency) => dependency.groupId == groupId))
        thing,
  ];

  /// The fields of the partial update of [dependant] (`dependencies` without the dependencies on the group, and
  /// `updateDate`), or null when [dependant] has no dependency on the group.
  ///
  /// Dependencies are matched by group, not by Thing, so this also drops the dependencies on Things that an earlier,
  /// interrupted run already deleted. Pass a fresh copy of the dependant and write under a guard (a transaction or an
  /// `updateTime` precondition): the field holds the whole list.
  static Map<String, dynamic>? dependantFields({required ThingFS dependant, required String groupId, required DateTime now}) {
    if (!dependant.dependencies.any((Dependency dependency) => dependency.groupId == groupId)) return null;
    final Map<String, dynamic> all = dependant
        .copyWith(dependencies: dependant.dependencies.where((Dependency dependency) => dependency.groupId != groupId).toSet(), updateDate: now)
        .toMap();
    return <String, dynamic>{"dependencies": all["dependencies"], "updateDate": all["updateDate"]};
  }

  /// What the deletion changes in [user]: the active Thing when it belongs to the group, and the references to the group.
  static GroupDeletionUserChanges userChanges({required UserFS user, required String groupId, required DateTime now}) => GroupDeletionUserChanges(
    activeThingFields: user.activeThingGroup == groupId
        ? UserMutations.setActiveThing(user: user, newThing: null, removeActiveThingIfEqualsGivenThing: false, now: now)
        : const <String, dynamic>{},
    removeFromAvoidedGroups: user.avoidedGroups.contains(groupId),
    removeUnmetNeeds: user.unmetNeeds.containsKey(groupId),
  );

  /// Deletes a group with its Things, in this order:
  ///
  /// 1. [updateDependants] for each commit of [dependants] (from [dependantsOf]); it reads each one again, writes it
  ///    under a guard, and skips one that is gone or no longer depends on the group;
  /// 2. rounds of [listThingIds] (from the server) and [deleteThings] for each commit of those ids, until a round
  ///    finds no Thing: a Thing added during the run is deleted too;
  /// 3. [finish]: the user document and the group document, in the last commit.
  ///
  /// Returns the number of Things deleted. Throws [GroupDeletionException], before [finish], when Things are still
  /// there after [maxDeleteRounds] rounds.
  static Future<int> run({
    required List<ThingFS> dependants,
    required Future<void> Function(List<ThingFS> commit) updateDependants,
    required Future<List<String>> Function() listThingIds,
    required Future<void> Function(List<String> commit) deleteThings,
    required Future<void> Function() finish,
  }) async {
    for (final List<ThingFS> commit in commits(dependants)) {
      await updateDependants(commit);
    }
    int deleted = 0;
    for (int round = 0; ; round++) {
      final List<String> ids = await listThingIds();
      if (ids.isEmpty) break;
      if (round == maxDeleteRounds) {
        throw const GroupDeletionException(
          "New Things kept appearing in the group while it was being deleted, so the group was not deleted. Try again later.",
        );
      }
      for (final List<String> commit in commits(ids)) {
        await deleteThings(commit);
      }
      deleted += ids.length;
    }
    await finish();
    return deleted;
  }
}
