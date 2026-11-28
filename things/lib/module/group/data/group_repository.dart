import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things_core/things_core.dart" show GroupMembership, GroupMutations;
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
