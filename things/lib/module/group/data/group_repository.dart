import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things_core/things_core.dart" show GroupDeletion, GroupDeletionPlan, GroupMembership, GroupMutations, thingFromStored;
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/data/i_streamed_repository.dart";

class GroupRepository extends iStreamedRepository<GroupFS> {
  // Static private reference to the instance
  static GroupRepository? _instance;

  // Singleton pattern
  factory GroupRepository() => _instance ??= GroupRepository._initialize();

  // Private constructor
  GroupRepository._initialize() : super(repositoryName: "GroupRepository", collectionPath: ["groups"]);

  @override
  @protected
  CollectionReference<GroupFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<GroupFS>(
      fromFirestore: (snapshot, _) => GroupFSMapper.fromMap({
        ...snapshot.data()!,
        "id": snapshot.id,
      }), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (GroupFS dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
        // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

  /// Whether the logged user is a member of the Group [groupId].
  Future<bool> loggedUserHasAccessTo(String groupId) async {
    bool hasAccess = rawData.map((group) => group.id).contains(groupId);
    if (hasAccess) return true;

    // But maybe it was not downloaded yet...

    GroupFS? group;
    try {
      // ignore: deprecated_member_use_from_same_package
      group = await fetchSingle([groupId]).future<GroupFS>();
    } catch (_) {
      // The security rules deny reads of groups the user is not a member of (and of
      // nonexistent ones), so the fetch throwing means "no access", not a failure.
      return false;
    }

    final String? loggedUserId = LoggedUserService().userNotifier.value?.id;
    return group != null && loggedUserId != null && group.members.contains(loggedUserId);
  }

  //#region data STREAM

  void updateDependantStreams({required bool clearAndIgnoreNewStream}) {
    // The things of the groups must be fetched to update the things of the user
    final Set<List<String>> allRoutes = GroupRepository().rawData.map((group) => [group.id!]).toSet();
    ThingRepository().setupStream(
      clearAndIgnoreNewStream: clearAndIgnoreNewStream,
      // ignore: deprecated_member_use_from_same_package
      newStream: ThingRepository().fetchAllFromManyStream(parentDocumentIds: allRoutes),
      afterChanges: (Set<String> added, _, _) async {
        await ThingRepository().processMigrations(added);
      },
    );
  }

  //#endregion

  //#region Fetching

  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  Query<GroupFS> groupsOfUser({String? userId}) {
    Debug.logWarningIf((userId ?? LoggedUserService().userNotifier.value?.id) == null, "User ID is null while fetching groups of user");
    return collectionReference().where("members", arrayContains: userId ?? LoggedUserService().userNotifier.value?.id ?? "userNotSignedIn");
  }

  //#endregion

  //#region Update

  /// Deletes the group and every one of its Things, following [GroupDeletion.plan]: first the dependencies on the group
  /// in other groups, then the Things in commits of [GroupDeletion.maxThingWritesPerCommit], and last the user's
  /// references and the group document. firestore.rules read the group for every Thing write, so the group goes last.
  /// A failure in the middle leaves the group and the rest reachable: calling this again finishes the job. Rethrows.
  Future<void> deleteWithThings({required String groupId}) async {
    final UserFS user = LoggedUserService().userNotifier.value!;
    final FirebaseFirestore db = FirebaseFirestore.instance;
    // The Things of the group come from the server, never from the cache: the cache is empty until every group's
    // stream has loaded, and a plan without Things would delete the group and leave its Things unreachable.
    final QuerySnapshot<Map<String, dynamic>> stored = await _thingsOfGroup(groupId).get(const GetOptions(source: Source.server));
    final GroupDeletionPlan plan = GroupDeletion.plan(
      groupId: groupId,
      allThings: <ThingFS>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> document in stored.docs)
          thingFromStored(document.data(), id: document.id, groupId: groupId),
        // The dependants in other groups: the person can only update the groups that the app has loaded anyway.
        ...ThingRepository().rawData.where((ThingFS thing) => thing.groupId != groupId),
      ],
      user: user,
      now: DateTime.now(),
    );
    DocumentReference<Map<String, dynamic>> thingDoc(ThingFS thing) => db.doc("groups/${thing.groupId}/things/${thing.id}");

    final List<MapEntry<ThingFS, Map<String, dynamic>>> dependants = plan.dependantUpdates.entries.toList();
    for (int start = 0; start < dependants.length; start += GroupDeletion.maxThingWritesPerCommit) {
      final WriteBatch batch = db.batch();
      for (final MapEntry<ThingFS, Map<String, dynamic>> update in dependants.skip(start).take(GroupDeletion.maxThingWritesPerCommit)) {
        batch.update(thingDoc(update.key), update.value);
      }
      await batch.commit();
    }
    for (final List<ThingFS> things in plan.thingDeleteBatches) {
      final WriteBatch batch = db.batch();
      for (final ThingFS thing in things) {
        batch.delete(thingDoc(thing));
      }
      await batch.commit();
    }
    final WriteBatch last = db.batch();
    if (plan.userFields.isNotEmpty) last.update(db.doc("users/${user.id}"), plan.userFields);
    last.delete(db.doc("groups/$groupId"));
    await last.commit();
    Debug.logUploaded("Group $groupId deleted with ${plan.thingsToDelete.length} Things; ${dependants.length} dependants updated");
  }

  /// The number of Things of the group on the server, for the delete dialog.
  Future<int> countThings({required String groupId}) async {
    final AggregateQuerySnapshot count = await _thingsOfGroup(groupId).count().get(source: AggregateSource.server);
    return count.count ?? 0;
  }

  CollectionReference<Map<String, dynamic>> _thingsOfGroup(String groupId) => FirebaseFirestore.instance.collection("groups/$groupId/things");

  // A group write sends only what the person changed, never a copy of the whole group: another member may have
  // changed the group since this client read it, and firestore.rules refuse a stale `members` list that re-adds a
  // removed person who did not allow the writer. Every method rethrows, so the caller can show the refusal.

  /// Writes the changes from [before] to [after]: the changed fields, then the removed and the added members.
  Future<void> saveChanges({required GroupFS before, required GroupFS after}) async {
    final Map<String, dynamic> fields = GroupMutations.changedFields(before: before, after: after);
    if (fields.isNotEmpty) await _update(before.id!, fields, "fields ${fields.keys}");
    await changeMembers(groupId: before.id!, before: before.members, after: after.members);
  }

  /// Removes the people who left the list and adds the new ones, each with an array transform.
  /// Firestore cannot remove and add in the same field with one update, so these are two writes.
  Future<void> changeMembers({required String groupId, required Iterable<String> before, required Iterable<String> after}) async {
    final Set<String> removed = GroupMembership.removedMembers(before: before, after: after);
    final Set<String> added = after.toSet().difference(before.toSet());
    if (removed.isNotEmpty) await _update(groupId, <String, dynamic>{"members": FieldValue.arrayRemove(removed.toList())}, "members removed");
    if (added.isNotEmpty) await _update(groupId, <String, dynamic>{"members": FieldValue.arrayUnion(added.toList())}, "members added");
  }

  /// Adds [needs] to the group's needs without rewriting the needs that other people added meanwhile.
  Future<void> addNeeds({required String groupId, required Iterable<NeedDefinition> needs}) {
    return _update(groupId, <String, dynamic>{"needs": FieldValue.arrayUnion(needs.map(GroupMutations.need).toList())}, "needs added");
  }

  Future<void> _update(String groupId, Map<String, dynamic> fields, String what) {
    return documentReference([groupId]).update(fields).then((_) => Debug.logUploaded("Group $groupId updated: $what")).catchError((Object error) {
      Debug.logError("Failed to update group $groupId ($what): $error");
      throw error;
    });
  }

  //#endregion
}
