import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:things/flutter_essentials/library.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";
import "package:uuid/uuid.dart";

// MANDATORY PARTS (rename each line for each model)
part "group_fs.freezed.dart";

part "group_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class GroupFS with _$GroupFS {

  const factory GroupFS({
    String? id,
    @Default("") String creationId,
    String? name,
    String? description,
    required Set<String> members,
  }) = _GroupFS;
  //#region Definition

  // Empty constructor constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const GroupFS._();

  factory GroupFS.fromJson(Map<String, Object?> json) => _$GroupFSFromJson(json);

  static final CollectionReference<GroupFS> _collection = FirebaseFirestore.instance.collection("groups").withConverter<GroupFS>(
        fromFirestore: (snapshot, _) => GroupFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
          json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
          return json;
        },
      );

  static DocumentReference<GroupFS> _groupDocReference({required String groupId}) => _collection.doc(groupId);

  String get nameFormatted {
    String? retName = name?.trimAndSetNullIfEmpty().capitalizeFirstLetter();
    retName ??= description?.trimAndSetNullIfEmpty().capitalizeFirstLetter();

    const maxLength = 40;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }


  //#endregion

  //#region Update

  static Future<GroupFS> create({required GroupFS group}) async {
    if (group.id != null) {
      Debug.logWarning(true, "The group already exists: ${group.toJson()}");
      return group;
    }

    Uuid uuid = const Uuid();
    String creationId = uuid.v1(); // Generate a v1 (time-based) id

    GroupFS groupWithCreationId = group.copyWith(creationId: creationId);
    _collection.add(groupWithCreationId);
    Debug.logSuccessUpload("Group created (added): ${group.toJson()}");

    // Get the reference to the created group
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    Set<GroupFS> fetchedCreatedGroups = await _groupsOfUserQuery(userId: group.members.first).where("creationId", isEqualTo: creationId).limit(1).future();
    return fetchedCreatedGroups.first;
  }

  static void overrideData({required GroupFS group}) async {
    if (group.id == null) {
      // If it is a new group
      Debug.logError("Group creation must be handled by the [create] method");
    } else {
      // If it is an already existing group
      _collection
          .doc(group.id)
          .set(group)
          .then((_) => Debug.logSuccessUpload("Group updated (set): ${group.toJson()}"))
          .catchError((error) => Debug.logError("Failed to update (set) group '${group.id}': $error"));
    }
  }

  static void delete({required String groupId}) {
    _collection.doc(groupId)
        .delete()
        .then((_) => Debug.logSuccessUpload("Group Deleted: $groupId"))
        .catchError((error) => Debug.logError("Failed to delete group '$groupId': $error"));
  }

  static void updateMembers({required String groupId, required Iterable<String> newMembers}) {
    Map<String, dynamic> groupJson = GroupFS(id: groupId, members: newMembers.toSet()).toJson();
    _groupDocReference(groupId: groupId)
        .update({"members": groupJson["members"]})
        .then((_) => Debug.logSuccessUpload("Members of group $groupId updated to '${newMembers.toString()}'"))
        .catchError((error) => Debug.logError("Failed to update members of group $groupId to '${newMembers.toString()}': $error"));
  }

  //#endregion

  //#region Fetching

  static Query<GroupFS> _groupsOfUserQuery({String? userId}) => _collection.where("members", arrayContains: userId ?? FirebaseAuth.instance.currentUser?.uid ?? "userNotSignedIn");

  static Stream<Set<GroupFS>> groupsOfUserStream({String? userId}) => _groupsOfUserQuery(userId: userId).stream();

  static Future<Set<GroupFS>> groupsOfUserFuture({String? userId}) async => await _groupsOfUserQuery(userId: userId).future();

  static Stream<GroupFS?> groupStream({required String groupId}) => _groupDocReference(groupId: groupId).stream();

  static Future<GroupFS?> groupFuture({required String groupId}) async {
    GroupFS? fetched = await _groupDocReference(groupId: groupId).future();
    return fetched;
  }

//#endregion
}
