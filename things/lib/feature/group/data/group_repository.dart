import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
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

  // @override
  // void setupStream() {
  //   streamSubscription?.cancel();
  //
  //   if (!LoggedUserService().userIsLogged) {
  //     dataNotifiersMap.forEach((String id, ValueNotifier<GroupFS?> notifier) => notifier.value = null);
  //     dataNotifiersMap.clear();
  //     stream = Stream.value({});
  //     _updateDependantStreams();
  //     return;
  //   }
  //
  //   stream = groupsOfUser().stream();
  //   streamSubscription = stream.listen((Set<GroupFS> groups) {
  //     Debug.logDev("Groups have been updated.");
  //
  //     final Set<String> added = {};
  //     final Set<String> kept = {};
  //     final Set<String> removed = dataNotifiersMap.keys.toSet(); // We start with all the keys, and we will remove the ones that are still in use
  //
  //     // Check if anything has changed
  //
  //     for (GroupFS group in groups) {
  //       bool isNew = dataNotifiersMap[group.id] == null;
  //       if (!isNew) {
  //         // We add it from the list of groups to maintain, since it is still in use
  //         kept.add(group.id!); // Everything coming from the database must have an ID
  //         removed.remove(group.id); // It is still in use
  //         final ValueNotifier<GroupFS?> existing = dataNotifiersMap[group.id]!;
  //         if (existing.value != group) {
  //           // The group has changed, so we update it
  //           existing.value = group;
  //         }
  //       } else {
  //         // The group is new
  //         added.add(group.id!); // Everything coming from the database must have an ID
  //         dataNotifiersMap[group.id!] = ValueNotifier<GroupFS>(group);
  //       }
  //     }
  //
  //     if (added.isNotEmpty || removed.isNotEmpty) {
  //       // The list of groups has changed
  //       for (String id in removed) {
  //         // We remove the groups that are no longer in use
  //         Debug.logWarning("Group $id has not been found in the latest update of the groups' stream.\nThis is only expected if the group has been deleted or if the user has tried to access a group that he is not a member of.");
  //         dataNotifiersMap.remove(id);
  //       }
  //       dataNotifiers.value = dataNotifiersMap.values.where((e) => e.value != null).map((e) => e as ValueNotifier<GroupFS>).toSet();
  //       _updateDependantStreams();
  //     }
  //   });
  // }

  void updateDependantStreams() {
    // Things
    final Set<List<String>> allRoutes = GroupRepository().data.map((group) => [group.id!]).toSet();
    ThingRepository().setupStream(
      shouldBeCleared: GroupRepository().data.isEmpty,
      newStream: ThingRepository().fetchAllFromManyStream(parentDocumentIds: allRoutes),
      afterChanges: (Set<String> added, _, __) => ThingRepository().process(added),
    );
    // Dependencies
    DependencyRepository().setupStream(
      shouldBeCleared: GroupRepository().data.isEmpty,
      newStream: DependencyRepository().dependenciesOfGroupsStream(groups: GroupRepository().data),
    );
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
