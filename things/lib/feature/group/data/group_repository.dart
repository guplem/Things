import "dart:async";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_repository.dart";

class GroupRepository extends iRepository<GroupFS> {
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

  @override
  void setupStream([dynamic data]) {
    super._streamSubscription?.cancel();

    if (!LoggedUserService().userIsLogged) {
      super._stream = Stream.value({});
      return;
    }

    super._stream = groupsOfUser().stream();
    super._streamSubscription = super._stream.listen((groups) {
      Debug.logDev("Groups have been updated.");

      LoggedUserService().setupThingsStream(groups);
      LoggedUserService().setupDependenciesStream(groups);

      final Set<ValueNotifier<GroupFS>> newGroups = {};
      final Set<ValueNotifier<GroupFS>> groupsToMaintain = {};

      for (GroupFS group in groups) {
        final ValueNotifier<GroupFS>? existingGroup = super.dataNotifiers.value.firstWhereOrNull((element) => element.value.id == group.id);
        if (existingGroup != null) {
          // The group already exists in the list
          // We add it from the list of groups to maintain since it is still in use
          groupsToMaintain.add(existingGroup);
          if (existingGroup.value != group) {
            // The group has changed, so we update it
            existingGroup.value = group;
          }
        } else {
          // The group is new
          newGroups.add(ValueNotifier(group));
        }
      }

      // We remove the groups that are not in the new list and add the new ones
      if (newGroups.isNotEmpty || groupsToMaintain.length != super.dataNotifiers.value.length) {
        super._dataNotifiers.value = {...newGroups, ...groupsToMaintain};
      }
    });
  }

//#endregion

//#region Fetching

  Query<GroupFS> groupsOfUser({String? userId}) {
    return collectionReference().where("members", arrayContains: userId ?? FirebaseAuth.instance.currentUser?.uid ?? "userNotSignedIn");
  }

//#endregion

//#region Update

  void updateMembers({required String groupId, required Iterable<String> newMembers}) {
    Map<String, dynamic> groupJson = GroupFS(id: groupId, members: newMembers.toSet()).toMap();
    documentReference([groupId]).update({"members": groupJson["members"]}).then((_) {
      Debug.logUploaded("Members of group $groupId updated to '${newMembers.toString()}'");
    }).catchError((error) {
      Debug.logError("Failed to update members of group $groupId to '${newMembers.toString()}': $error");
    });
  }

//#endregion
}
