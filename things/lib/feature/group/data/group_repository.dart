import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_repository.dart";
import "package:uuid/uuid.dart";

class GroupRepository extends iRepository<GroupFS> {
  // Static private reference to the instance
  static GroupRepository? _instance;

  // Singleton pattern
  factory GroupRepository() => _instance ??= GroupRepository._();

  // Private constructor
  GroupRepository._();

  @override
  @protected
  List<FirestoreLocation> collectionPath([List<String>? documents]) {
    if (documents != null && documents.isNotEmpty) {
      // TODO: Update after the import of the Utils: `if (!documents.isNullOrEmpty) {`
      Debug.logError("The path for the groups collection must be empty.");
      // TODO: Turn into assertion with new Debug class
    }

    return [FirestoreLocation("groups")];
  }

  CollectionReference<GroupFS>? _collection;

  @override
  @protected
  CollectionReference<GroupFS> collectionReference([List<String>? documents]) {
    _collection ??= collectionPointer(collectionPath(documents)).withConverter<GroupFS>(
      fromFirestore: (snapshot, _) => GroupFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toJson();
        // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return _collection!;
  }

  @override
  @protected
  DocumentReference<GroupFS> documentReference(List<String> documentsPath) {
    if (documentsPath.length != 1) {
      Debug.logError("The path for the group document must contain exactly 1 document: groupId.");
      // TODO: Turn into assertion with new Debug class
    }

    return collectionReference().doc(documentsPath[0]);
  }

  //#region Update

  Future<GroupFS> create({required GroupFS group}) async {
    if (group.id != null) {
      Debug.logWarning(true, "The group already exists: ${group.toJson()}");
      return group;
    }

    Uuid uuid = const Uuid();
    String creationId = uuid.v1(); // Generate a v1 (time-based) id

    GroupFS groupWithCreationId = group.copyWith(creationId: creationId);
    collectionReference().add(groupWithCreationId);
    Debug.logSuccessUpload("Group created (added): ${group.toJson()}");

    // Get the reference to the created group
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    Set<GroupFS> fetchedCreatedGroups = await _groupsOfUserQuery(userId: group.members.first).where("creationId", isEqualTo: creationId).limit(1).future();
    return fetchedCreatedGroups.first;
  }

  void overrideData({required GroupFS group}) async {
    if (group.id == null) {
      // If it is a new group
      Debug.logError("Group creation must be handled by the [create] method");
    } else {
      // If it is an already existing group
      collectionReference().doc(group.id).set(group).then((_) => Debug.logSuccessUpload("Group updated (set): ${group.toJson()}")).catchError((error) => Debug.logError("Failed to update (set) group '${group.id}': $error"));
    }
  }

  void delete({required String groupId}) {
    collectionReference().doc(groupId).delete().then((_) => Debug.logSuccessUpload("Group Deleted: $groupId")).catchError((error) => Debug.logError("Failed to delete group '$groupId': $error"));
  }

  void updateMembers({required String groupId, required Iterable<String> newMembers}) {
    Map<String, dynamic> groupJson = GroupFS(id: groupId, members: newMembers.toSet()).toJson();
    documentReference([groupId]).update({"members": groupJson["members"]}).then((_) => Debug.logSuccessUpload("Members of group $groupId updated to '${newMembers.toString()}'")).catchError((error) => Debug.logError("Failed to update members of group $groupId to '${newMembers.toString()}': $error"));
  }

  //#endregion

  //#region Fetching

  Query<GroupFS> _groupsOfUserQuery({String? userId}) => collectionReference().where("members", arrayContains: userId ?? FirebaseAuth.instance.currentUser?.uid ?? "userNotSignedIn");

  Stream<Set<GroupFS>> groupsOfUserStream({String? userId}) => _groupsOfUserQuery(userId: userId).stream();

  Future<Set<GroupFS>> groupsOfUserFuture({String? userId}) async => await _groupsOfUserQuery(userId: userId).future();

  Stream<GroupFS?> groupStream({required String groupId}) => documentReference([groupId]).stream();

  Future<GroupFS?> groupFuture({required String groupId}) async {
    GroupFS? fetched = await documentReference([groupId]).future();
    return fetched;
  }

//#endregion
}
