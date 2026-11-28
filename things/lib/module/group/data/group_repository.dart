import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things_core/things_core.dart" show GroupDeletion, GroupDeletionUserChanges, GroupMembership, GroupMutations, thingFromStored;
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

  /// Deletes the group and every one of its Things with [GroupDeletion.run]: first the dependencies on the group in
  /// other groups, then the Things in commits of [GroupDeletion.maxThingWritesPerCommit] until the server has none
  /// left, and last the user's references and the group document. firestore.rules read the group for every Thing
  /// write, so the group goes last. A failure in the middle leaves the group and the rest reachable: calling this
  /// again finishes the job. Throws [GroupHasOtherMembersException] when the person is not the last member on the
  /// server, and rethrows every other failure.
  Future<int> deleteWithThings({required String groupId}) async {
    final String me = LoggedUserService().userNotifier.value!.id!;
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final DocumentReference<Map<String, dynamic>> groupDoc = db.doc("groups/$groupId");
    // The cache can be stale: the server must say that the person is the last member before anything is written.
    _requireOnlyMember((await groupDoc.get(const GetOptions(source: Source.server))).data(), me);
    final DateTime now = DateTime.now();
    final int deleted = await GroupDeletion.run(
      // Only a hint: each candidate is read again from the server before its write (see _dropDependenciesOn).
      dependants: GroupDeletion.dependantsOf(
        groupId: groupId,
        things: ThingRepository().rawData,
        memberGroupIds: <String>{
          for (final GroupFS group in rawData)
            if (group.members.contains(me)) group.id!,
        },
      ),
      updateDependants: (List<ThingFS> commit) async {
        for (final ThingFS dependant in commit) {
          await _dropDependenciesOn(db, dependant, groupId, now);
        }
      },
      // From the server, never from the cache: the cache is empty until every group's stream has loaded, and a Thing
      // left out would stay in the database without its group, where nobody can reach it.
      listThingIds: () async => (await _thingsOfGroup(
        groupId,
      ).get(const GetOptions(source: Source.server))).docs.map((QueryDocumentSnapshot<Map<String, dynamic>> document) => document.id).toList(),
      deleteThings: (List<String> ids) async {
        final WriteBatch batch = db.batch();
        for (final String id in ids) {
          batch.delete(db.doc("groups/$groupId/things/$id"));
        }
        await batch.commit();
      },
      // A transaction reads the group and the user again, and Firestore runs it again if either changes before the commit.
      finish: () => db.runTransaction<void>((Transaction transaction) async {
        _requireOnlyMember((await transaction.get(groupDoc)).data(), me);
        final DocumentReference<Map<String, dynamic>> userDoc = db.doc("users/$me");
        final Map<String, dynamic>? stored = (await transaction.get(userDoc)).data();
        final GroupDeletionUserChanges changes = GroupDeletion.userChanges(
          user: stored == null ? UserFS(id: me) : UserFSMapper.fromMap(<String, dynamic>{...stored, "id": me}),
          groupId: groupId,
          now: now,
        );
        if (stored != null && !changes.isEmpty) {
          transaction.update(userDoc, <String, dynamic>{
            ...changes.activeThingFields,
            // Field-level operations: they never rewrite the other groups' entries. Group ids are Firestore auto ids
            // (letters and digits), so the dotted path names exactly one key.
            if (changes.removeFromAvoidedGroups) GroupDeletion.avoidedGroupsKey: FieldValue.arrayRemove(<String>[groupId]),
            if (changes.removeUnmetNeeds) "${GroupDeletion.unmetNeedsKey}.$groupId": FieldValue.delete(),
          });
        }
        transaction.delete(groupDoc);
      }),
    );
    Debug.logUploaded("Group $groupId deleted with $deleted Things");
    return deleted;
  }

  /// Removes the dependencies on [groupId] from [cached], computed from a fresh copy inside a transaction, so a change
  /// that another member made meanwhile is kept. Skips a dependant that is gone, or whose group the person left.
  Future<void> _dropDependenciesOn(FirebaseFirestore db, ThingFS cached, String groupId, DateTime now) {
    final DocumentReference<Map<String, dynamic>> reference = db.doc("groups/${cached.groupId}/things/${cached.id}");
    return db.runTransaction<void>((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> fresh;
      try {
        fresh = await transaction.get(reference);
      } on FirebaseException catch (error) {
        // The person left that group since the cache loaded it: nobody here can fix that dependant.
        if (error.code == "permission-denied") return;
        rethrow;
      }
      if (!fresh.exists) return;
      final Map<String, dynamic>? fields = GroupDeletion.dependantFields(
        dependant: thingFromStored(fresh.data()!, id: fresh.id, groupId: cached.groupId),
        groupId: groupId,
        now: now,
      );
      if (fields != null) transaction.update(reference, fields);
    });
  }

  static void _requireOnlyMember(Map<String, dynamic>? group, String me) {
    final List<dynamic> members = (group?["members"] as List<dynamic>?) ?? <dynamic>[];
    if (members.length != 1 || members.single != me) throw const GroupHasOtherMembersException();
  }

  /// What the delete dialog shows: the number of Things of the group, and whether the person is its last member,
  /// both from the server (the cache can be stale or still empty).
  Future<({int things, bool onlyMember})> deletionPreview({required String groupId}) async {
    final String me = LoggedUserService().userNotifier.value!.id!;
    final DocumentSnapshot<Map<String, dynamic>> group = await FirebaseFirestore.instance
        .doc("groups/$groupId")
        .get(const GetOptions(source: Source.server));
    final AggregateQuerySnapshot count = await _thingsOfGroup(groupId).count().get(source: AggregateSource.server);
    bool onlyMember = true;
    try {
      _requireOnlyMember(group.data(), me);
    } on GroupHasOtherMembersException {
      onlyMember = false;
    }
    return (things: count.count ?? 0, onlyMember: onlyMember);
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

/// The server says that the person is not the last member of the group, so the app does not delete it.
class GroupHasOtherMembersException implements Exception {
  const GroupHasOtherMembersException();
}
