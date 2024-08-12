import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:rxdart/rxdart.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_repository.dart";

class DependencyRepository extends iRepository<DependencyFS> {
  // Static private reference to the instance
  static DependencyRepository? _instance;

  // Singleton pattern
  factory DependencyRepository() => _instance ??= DependencyRepository._();

  // Private constructor
  DependencyRepository._();

  @override
  @protected
  List<FirestoreLocation> collectionPath([List<String>? documents]) {
    if (documents != null && documents.isNotEmpty) {
      // TODO: Update after the import of the Utils: `if (!documents.isNullOrEmpty) {`
      Debug.logError("The path for the dependencies collection must be empty.");
      // TODO: Turn into assertion with new Debug class
    }

    return [FirestoreLocation("dependencies")];
  }

  CollectionReference<DependencyFS>? _collection;

  @override
  @protected
  CollectionReference<DependencyFS> collectionReference([List<String>? documents]) {
    _collection ??= collectionPointer(collectionPath(documents)).withConverter<DependencyFS>(
      fromFirestore: (snapshot, _) => DependencyFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toJson();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return _collection!;
  }

  // ignore: unused_element
  @override
  @protected
  DocumentReference<DependencyFS> documentReference(List<String> documentsPath) {
    if (documentsPath.length != 1) {
      Debug.logError("The path for the dependency document must contain exactly 1 document: dependencyId.");
      // TODO: Turn into assertion with new Debug class
    }

    return collectionReference().doc(documentsPath[0]);
  }

  //#region Update

  void _batchEdit(EditMode editMode, {required Set<DependencyFS> dependencies}) {
    if (dependencies.isEmpty) return;

    WriteBatch batch = FirebaseFirestore.instance.batch();

    for (DependencyFS dependency in dependencies) {
      late DocumentReference<DependencyFS> docRef;
      if (dependency.id == null) {
        docRef = collectionReference().doc();
      } else {
        docRef = collectionReference().doc(dependency.id);
      }
      switch (editMode) {
        case EditMode.update:
          throw UnimplementedError();
          // batch.update(docRef, dependency.toJson()); ??
          // ignore: dead_code
          break;
        case EditMode.set:
          batch.set(docRef, dependency);
          break;
        case EditMode.delete:
          batch.delete(docRef);
          break;
      }
    }

    batch.commit().onError((error, stackTrace) => Debug.logError("Failed to commit batch edit (type: $editMode) of dependencies '${dependencies.map((e) => e.id).toString()}': $error")).then((value) => Debug.logSuccessUpload("Batch edit (type: $editMode) of dependencies done"));
  }

  void overrideMany({required Set<DependencyFS> dependencies}) {
    _batchEdit(EditMode.set, dependencies: dependencies);
  }

  void deleteMany({required Set<DependencyFS> dependencies}) {
    _batchEdit(EditMode.delete, dependencies: dependencies.toSet());
  }

  void overrideData({required DependencyFS dependency}) {
    if (dependency.id == null) {
      // If it is a new dependency
      collectionReference().add(dependency);
      Debug.logSuccessUpload("Dependency Added: ${dependency.toJson()}");
    } else {
      // If it is an already existing dependency
      collectionReference().doc(dependency.id).set(dependency).then((_) => Debug.logSuccessUpload("Dependency updated (set): ${dependency.toJson()}")).catchError((error) => Debug.logError("Failed to update (set) dependency '${dependency.id}': $error"));
    }
  }

  void delete({required String dependencyId}) {
    collectionReference().doc(dependencyId).delete().then((_) => Debug.logSuccessUpload("Dependency Deleted: $dependencyId")).catchError((error) => Debug.logError("Failed to delete dependency '$dependencyId': $error"));
  }

  void deleteAllFromThing({required ThingRef? thingRef}) {
    dependenciesOfThingFuture(thingRef: thingRef).then((dependencies) => deleteMany(dependencies: dependencies));
  }

  //#endregion

  //#region Fetching

  /// Get the DependencyFSs where the given thing depends on other things
  Query<DependencyFS> _dependenciesWhereThingIsDependentQuery({required ThingRef? thingRef}) => collectionReference().where("dependent.thingId", isEqualTo: thingRef?.thingId).where("dependent.groupId", isEqualTo: thingRef?.groupId);

  Stream<Set<DependencyFS>> _dependenciesWhereThingIsDependentStream({required ThingRef? thingRef}) => _dependenciesWhereThingIsDependentQuery(thingRef: thingRef).stream();

  /// Get the DependencyFSs where the given thing is the required for another one
  Query<DependencyFS> _dependenciesWhereThingIsRequiredQuery({required ThingRef? thingRef}) => collectionReference().where("required.thingId", isEqualTo: thingRef?.thingId).where("required.groupId", isEqualTo: thingRef?.groupId);

  Stream<Set<DependencyFS>> _dependenciesWhereThingIsRequiredStream({required ThingRef? thingRef}) => _dependenciesWhereThingIsRequiredQuery(thingRef: thingRef).stream();

  Stream<Set<DependencyFS>> dependenciesOfThingStream({required ThingRef? thingRef}) {
    if (thingRef == null) return Stream.value({});

    return CombineLatestStream(
      [
        _dependenciesWhereThingIsDependentStream(thingRef: thingRef),
        _dependenciesWhereThingIsRequiredStream(thingRef: thingRef),
      ],
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((dependencies) => dependencies).toSet(),
    );
  }

  Future<Set<DependencyFS>> dependenciesOfThingFuture({required ThingRef? thingRef}) async {
    return {...(await _dependenciesWhereThingIsDependentQuery(thingRef: thingRef).future()), ...(await _dependenciesWhereThingIsRequiredQuery(thingRef: thingRef).future())};
  }

  /// Get the DependencyFSs where things of the given group depend on other things
  Query<DependencyFS> _dependenciesWhereGroupIsDependentQuery({required String? groupId}) => collectionReference().where("dependent.groupId", isEqualTo: groupId);

  Stream<Set<DependencyFS>> _dependenciesWhereGroupIsDependentStream({required String? groupId}) => _dependenciesWhereGroupIsDependentQuery(groupId: groupId).stream();

  /// Get the DependencyFSs where things of the the given group are required by another things
  Query<DependencyFS> _dependenciesWhereGroupIsRequiredQuery({required String? groupId}) => collectionReference().where("required.groupId", isEqualTo: groupId);

  Stream<Set<DependencyFS>> _dependenciesWhereGroupIsRequiredStream({required String? groupId}) => _dependenciesWhereGroupIsRequiredQuery(groupId: groupId).stream();

  // There is no support for "or" queries, so merging two is required:
  // https://firebase.flutter.dev/docs/firestore/usage/#:~:text=the%20previous%20section.-,Logical%20OR%20queries,-.%20In%20this%20case
  // https://stackoverflow.com/a/58192843/7927429
  Stream<Set<DependencyFS>> dependenciesOfGroupStream({required String? groupId}) {
    if (groupId.isNullOrEmpty) return Stream.value({});

    return CombineLatestStream(
      [
        _dependenciesWhereGroupIsDependentStream(groupId: groupId),
        _dependenciesWhereGroupIsRequiredStream(groupId: groupId),
      ],
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((dependencies) => dependencies).toSet(),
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

  Stream<Set<DependencyFS>> dependenciesOfGroupsStream({required Set<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value({});

    return CombineLatestStream(
      List.generate(groups.length, (index) => dependenciesOfGroupStream(groupId: groups.elementAt(index).id!)),
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((groupDependencies) => groupDependencies).toSet(),
    );
  }

//#endregion
}

enum EditMode {
  update,
  set,
  delete,
}
