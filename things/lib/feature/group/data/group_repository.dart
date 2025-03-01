import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/auth/logged_user_service.dart";

import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_many_streamed_repository.dart";

class GroupRepository extends iManyStreamedRepository<GroupFS> {
  // Static private reference to the instance
  static GroupRepository? _instance;

  // Singleton pattern
  factory GroupRepository() => _instance ??= GroupRepository._();

  // Private constructor
  GroupRepository._()
      : super(
          repositoryName: "GroupRepository",
          collectionPath: ["groups"],
        );

  @override
  @protected
  CollectionReference<GroupFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<GroupFS>(
      fromFirestore: (snapshot, _) => GroupFSMapper.fromMap({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (GroupFS dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
        // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

//#region data STREAM

  void updateDependantStreams() {
    // Things
    final Set<List<String>> allRoutes = GroupRepository().data.map((group) => [group.id!]).toSet();
    ThingRepository().setupStream(
      shouldBeCleared: GroupRepository().data.isEmpty,
      newStream: ThingRepository().fetchAllFromManyStream(parentDocumentIds: allRoutes),
      afterChanges: (Set<String> added, _, __) => ThingRepository().process(added),
    );
    // Dependencies
    // DependencyRepository().setupStream(
    //   shouldBeCleared: GroupRepository().data.isEmpty,
    //   newStream: DependencyRepository().dependenciesOfGroupsStream(groups: GroupRepository().data),
    // TODO: Enable and setup some sort of migration?
    // );
  }

//#endregion

//#region Fetching

  @Deprecated("Use 'dataNotifiers' instead")
  Query<GroupFS> groupsOfUser({String? userId}) {
    Debug.logWarningIf(!LoggedUserService().userIsLogged, "User is not logged while fetching groups of user");
    Debug.logWarningIf((userId ?? LoggedUserService().userNotifier.value?.id) == null, "User ID is null while fetching groups of user");
    return collectionReference().where("members", arrayContains: userId ?? LoggedUserService().userNotifier.value?.id ?? "userNotSignedIn");
  }

//#endregion

//#region Update

  Future<void> updateMembers({required String groupId, required Iterable<String> newMembers}) {
    Map<String, dynamic> groupJson = GroupFS(id: groupId, members: newMembers.toSet()).toMap();
    return documentReference([groupId]).update({"members": groupJson["members"]}).then((_) {
      Debug.logUploaded("Members of group $groupId updated to '${newMembers.toString()}'");
    }).catchError((error) {
      Debug.logError("Failed to update members of group $groupId to '${newMembers.toString()}': $error");
    });
  }

//#endregion
}
