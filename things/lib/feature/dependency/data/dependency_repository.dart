import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:rxdart/rxdart.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_many_streamed_repository.dart";

class DependencyRepository extends iManyStreamedRepository<DependencyFS> {
  // Static private reference to the instance
  static DependencyRepository? _instance;

  // Singleton pattern
  factory DependencyRepository() => _instance ??= DependencyRepository._();

  // Private constructor
  DependencyRepository._()
      : super(
          repositoryName: "DependencyRepository",
          collectionPath: ["dependencies"],
        );

  @override
  @protected
  CollectionReference<DependencyFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<DependencyFS>(
      fromFirestore: (snapshot, _) => DependencyFSMapper.fromMap({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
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
  //   final Set<GroupFS> groups = GroupRepository().data;
  //   if (groups.isEmpty) {
  //     dataNotifiersMap.forEach((String id, ValueNotifier<DependencyFS?> notifier) => notifier.value = null);
  //     dataNotifiersMap.clear();
  //     stream = Stream.value({});
  //     return;
  //   }
  //
  //   stream = dependenciesOfGroupsStream(groups: groups);
  //   streamSubscription = stream.listen((Set<DependencyFS> dependencies) {
  //     Debug.logDev("Groups have been updated.");
  //
  //     final Set<String> added = {};
  //     final Set<String> kept = {};
  //     final Set<String> removed = dataNotifiersMap.keys.toSet(); // We start with all the keys, and we will remove the ones that are still in use
  //
  //     // Check if anything has changed
  //
  //     for (DependencyFS dependency in dependencies) {
  //       bool isNew = dataNotifiersMap[dependency.id] == null;
  //       if (!isNew) {
  //         // We add it from the list of dependencies to maintain, since it is still in use
  //         kept.add(dependency.id!); // Everything coming from the database must have an ID
  //         removed.remove(dependency.id); // It is still in use
  //         final ValueNotifier<DependencyFS?> existing = dataNotifiersMap[dependency.id]!;
  //         if (existing.value != dependency) {
  //           // The dependency has changed, so we update it
  //           existing.value = dependency;
  //         }
  //       } else {
  //         // The dependency is new
  //         added.add(dependency.id!); // Everything coming from the database must have an ID
  //         dataNotifiersMap[dependency.id!] = ValueNotifier<DependencyFS>(dependency);
  //       }
  //     }
  //
  //     if (added.isNotEmpty || removed.isNotEmpty) {
  //       // The list of dependencies has changed
  //       for (String id in removed) {
  //         // We remove the dependencies that are no longer in use
  //         Debug.logWarning("Dependency $id has not been found in the latest update of the groups' stream.\nThis is only expected if the group has been deleted or if the user has tried to access a group that he is not a member of.");
  //         dataNotifiersMap.remove(id);
  //       }
  //       dataNotifiers.value = dataNotifiersMap.values.where((e) => e.value != null).map((e) => e as ValueNotifier<DependencyFS>).toSet();
  //     }
  //   });
  // }

//#endregion

//#region Fetching

  /// Get the DependencyFSs where the given thing depends on other things
  Query<DependencyFS> dependenciesWhereThingIsDependent({required ThingRef? thingRef}) => collectionReference().where("dependent.thingId", isEqualTo: thingRef?.thingId).where("dependent.groupId", isEqualTo: thingRef?.groupId);

  /// Get the DependencyFSs where the given thing is the required for another one
  Query<DependencyFS> dependenciesWhereThingIsRequired({required ThingRef? thingRef}) => collectionReference().where("required.thingId", isEqualTo: thingRef?.thingId).where("required.groupId", isEqualTo: thingRef?.groupId);

  // Stream<Set<DependencyFS>> dependenciesOfThingStream({required ThingRef? thingRef}) {
  //   if (thingRef == null) return Stream.value({});
  //
  //   return CombineLatestStream(
  //     [
  //       dependenciesWhereThingIsDependent(thingRef: thingRef).stream<DependencyFS>(),
  //       dependenciesWhereThingIsRequired(thingRef: thingRef).stream<DependencyFS>(),
  //     ],
  //     (List<Set<DependencyFS>> streamResult) => streamResult.expand((dependencies) => dependencies).toSet(),
  //   );
  // }
  //
  // Future<Set<DependencyFS>> dependenciesOfThingFuture({required ThingRef? thingRef}) async {
  //   return {...(await dependenciesWhereThingIsDependent(thingRef: thingRef).future()), ...(await dependenciesWhereThingIsRequired(thingRef: thingRef).future())};
  // }

  /// Get all the dependencies of the given thing
  /// This is a bidirectional query, so it will return all the dependencies where the thing is dependent and where the thing is required
  Query<DependencyFS> dependenciesOfThing({required ThingRef? thingRef}) {
    return collectionReference().where(
      Filter.or(
        // Dependencies where the thing is dependent
        Filter.and(
          Filter("dependent.thingId", isEqualTo: thingRef?.thingId),
          Filter("dependent.groupId", isEqualTo: thingRef?.groupId),
        ),
        // Dependencies where the thing is required
        Filter.and(
          Filter("required.thingId", isEqualTo: thingRef?.thingId),
          Filter("required.groupId", isEqualTo: thingRef?.groupId),
        ),
      ),
    );
  }

  /// Get the DependencyFSs where things of the given group depend on other things
  Query<DependencyFS> dependenciesWhereGroupIsDependent({required String? groupId}) => collectionReference().where("dependent.groupId", isEqualTo: groupId);

  /// Get the DependencyFSs where things of the the given group are required by another things
  Query<DependencyFS> dependenciesWhereGroupIsRequired({required String? groupId}) => collectionReference().where("required.groupId", isEqualTo: groupId);

  // // There is no support for "or" queries, so merging two is required:
  // // https://firebase.flutter.dev/docs/firestore/usage/#:~:text=the%20previous%20section.-,Logical%20OR%20queries,-.%20In%20this%20case
  // // https://stackoverflow.com/a/58192843/7927429
  // Stream<Set<DependencyFS>> dependenciesOfGroupStream({required String? groupId}) {
  //   if (groupId.isNullOrEmpty) return Stream.value({});
  //
  //   return CombineLatestStream(
  //     [
  //       dependenciesWhereGroupIsDependent(groupId: groupId).stream<DependencyFS>(),
  //       dependenciesWhereGroupIsRequired(groupId: groupId).stream<DependencyFS>(),
  //     ],
  //     (List<Set<DependencyFS>> streamResult) => streamResult.expand((dependencies) => dependencies).toSet(),
  //   );
  // }

  Query<DependencyFS> dependenciesOfGroup({required String? groupId}) {
    return collectionReference().where(
      Filter.or(
        // Dependencies where the group is dependent
        Filter("dependent.groupId", isEqualTo: groupId),
        // Dependencies where the group is required
        Filter("required.groupId", isEqualTo: groupId),
      ),
    );
  }

  Stream<Set<DependencyFS>> dependenciesOfGroupsStream({required Set<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value({});

    return CombineLatestStream(
      List.generate(groups.length, (index) => dependenciesOfGroup(groupId: groups.elementAt(index).id!).stream<DependencyFS>()),
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((groupDependencies) => groupDependencies).toSet(),
    );
  }

  /// Returns the DependencyFSs that mean that another things *depend* upon the given thing to be able to be completed (in other words, the things that require the given thing)
  Set<DependencyFS> getDependentDependenciesOf({required Set<DependencyFS> dependenciesBidirectional, required String? thingId}) {
    return dependenciesBidirectional.where((dependency) => dependency.required.thingId == thingId).toSet();
  }

  /// Returns the DependencyFSs that mean that the given thing *requires* (depends) upon to be able to be completed (in other words, the things that are required)
  Set<DependencyFS> getRequiredDependenciesOf({required Set<DependencyFS> dependenciesBidirectional, required String? thingId}) {
    return dependenciesBidirectional.where((dependency) => dependency.dependent.thingId == thingId).toSet();
  }

//#endregion

//#region Update

  // void _batchEdit(EditMode editMode, {required Set<DependencyFS> dependencies}) {
  //   if (dependencies.isEmpty) return;
  //
  //   WriteBatch batch = FirebaseFirestore.instance.batch();
  //
  //   for (DependencyFS dependency in dependencies) {
  //     late DocumentReference<DependencyFS> docRef;
  //     if (dependency.id == null) {
  //       docRef = collectionReference().doc();
  //     } else {
  //       docRef = /*Use documentReference instead*/ collectionReference().doc(dependency.id);
  //     }
  //     switch (editMode) {
  //       case EditMode.update:
  //         throw UnimplementedError();
  //         // batch.update(docRef, dependency.toJson()); ??
  //         // ignore: dead_code
  //         break;
  //       case EditMode.set:
  //         batch.set(docRef, dependency);
  //         break;
  //       case EditMode.delete:
  //         batch.delete(docRef);
  //         break;
  //     }
  //   }
  //
  //   batch.commit().onError((error, stackTrace) => Debug.logError("Failed to commit batch edit (type: $editMode) of dependencies '${dependencies.map((e) => e.id).toString()}': $error")).then((value) => Debug.logSuccessUpload("Batch edit (type: $editMode) of dependencies done"));
  // }

  Future<void> deleteAllFromThing({required ThingRef? thingRef}) async {
    Set<DependencyFS> dependencies = await dependenciesOfThing(thingRef: thingRef).future<DependencyFS>();
    deleteHard(documentIds: dependencies.map((e) => e.id!).toSet());
  }

//#endregion
}
