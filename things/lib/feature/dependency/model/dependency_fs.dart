import "package:cloud_firestore/cloud_firestore.dart";
import "package:rxdart/rxdart.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "dependency_fs.freezed.dart";

part "dependency_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

enum DependencyManagement {
  // To add/remove things that this thing *depends* upon (this thing needs other things to be completed before)
  required,
  // To add/remove things that *require* this thing (need this thing to be completed before)
  dependents,
}

@freezed
class DependencyFS with _$DependencyFS {
  //#region Definition

  /// The [required] field points to things that should be completed
  /// before the [dependent] thing can be completed.
  const factory DependencyFS({
    // ignore: invalid_annotation_target
    @JsonKey(fromJson: DependencyFS._thingReferenceFromJson, toJson: DependencyFS._thingReferenceToJson) required ThingRef dependent,
    // ignore: invalid_annotation_target
    @JsonKey(fromJson: DependencyFS._thingReferenceFromJson, toJson: DependencyFS._thingReferenceToJson) required ThingRef required,
    String? id,
  }) = _DependencyFS;

  factory DependencyFS.fromJson(Map<String, Object?> json) => _$DependencyFSFromJson(json);

  static ThingRef _thingReferenceFromJson(dynamic item) => ThingRef.fromJson(item);

  static Map<String, dynamic> _thingReferenceToJson(ThingRef item) => item.toJson();

  static final CollectionReference<DependencyFS> _collection = FirebaseFirestore.instance.collection("dependencies").withConverter<DependencyFS>(
        fromFirestore: (snapshot, _) => DependencyFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
          return json;
        },
      );

  // ignore: unused_element
  static DocumentReference<DependencyFS> _dependencyDocReference({required String dependencyId}) => _collection.doc(dependencyId);

  static bool isThingDependent(DependencyFS dependency, ThingRef thingRef) => dependency.dependent.thingId == thingRef.thingId && dependency.dependent.groupId == thingRef.groupId;

  static bool isThingRequired(DependencyFS dependency, ThingRef thingRef) => dependency.required.thingId == thingRef.thingId && dependency.required.groupId == thingRef.groupId;

  //#endregion

  //#region Update

  static void _batchEdit(EditMode editMode, {required Set<DependencyFS> dependencies}) {
    if (dependencies.isEmpty) return;

    WriteBatch batch = FirebaseFirestore.instance.batch();

    for (DependencyFS dependency in dependencies) {
      late DocumentReference<DependencyFS> docRef;
      if (dependency.id == null) {
        docRef = _collection.doc();
      } else {
        docRef = _collection.doc(dependency.id);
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

    batch
        .commit()
        .onError((error, stackTrace) => Debug.logError("Failed to commit batch edit (type: $editMode) of dependencies '${dependencies.map((e) => e.id).toString()}': $error"))
        .then((value) => Debug.logSuccessUpload("Batch edit (type: $editMode) of dependencies done"));
  }

  static void overrideMany({required Set<DependencyFS> dependencies}) {
    _batchEdit(EditMode.set, dependencies: dependencies);
  }

  static void deleteMany({required Set<DependencyFS> dependencies}) {
    _batchEdit(EditMode.delete, dependencies: dependencies.toSet());
  }

  static void overrideData({required DependencyFS dependency}) {
    if (dependency.id == null) {
      // If it is a new dependency
      _collection.add(dependency);
      Debug.logSuccessUpload("Dependency Added: ${dependency.toJson()}");
    } else {
      // If it is an already existing dependency
      _collection
          .doc(dependency.id)
          .set(dependency)
          .then((_) => Debug.logSuccessUpload("Dependency updated (set): ${dependency.toJson()}"))
          .catchError((error) => Debug.logError("Failed to update (set) dependency '${dependency.id}': $error"));
    }
  }

  static void delete({required String dependencyId}) {
    _collection
        .doc(dependencyId)
        .delete()
        .then((_) => Debug.logSuccessUpload("Dependency Deleted: $dependencyId"))
        .catchError((error) => Debug.logError("Failed to delete dependency '$dependencyId': $error"));
  }

  static void deleteAllFromThing({required ThingRef? thingRef}) {
    dependenciesOfThingFuture(thingRef: thingRef).then((dependencies) => deleteMany(dependencies: dependencies));
  }

  //#endregion

  //#region Fetching

  /// Get the DependencyFSs where the given thing depends on other things
  static Query<DependencyFS> _dependenciesWhereThingIsDependentQuery({required ThingRef? thingRef}) =>
      _collection.where("dependent.thingId", isEqualTo: thingRef?.thingId).where("dependent.groupId", isEqualTo: thingRef?.groupId);

  static Stream<Set<DependencyFS>> _dependenciesWhereThingIsDependentStream({required ThingRef? thingRef}) => _dependenciesWhereThingIsDependentQuery(thingRef: thingRef).stream();

  /// Get the DependencyFSs where the given thing is the required for another one
  static Query<DependencyFS> _dependenciesWhereThingIsRequiredQuery({required ThingRef? thingRef}) =>
      _collection.where("required.thingId", isEqualTo: thingRef?.thingId).where("required.groupId", isEqualTo: thingRef?.groupId);

  static Stream<Set<DependencyFS>> _dependenciesWhereThingIsRequiredStream({required ThingRef? thingRef}) => _dependenciesWhereThingIsRequiredQuery(thingRef: thingRef).stream();

  static Stream<Set<DependencyFS>> dependenciesOfThingStream({required ThingRef? thingRef}) {
    if (thingRef == null) return Stream.value({});

    return CombineLatestStream(
      [
        _dependenciesWhereThingIsDependentStream(thingRef: thingRef),
        _dependenciesWhereThingIsRequiredStream(thingRef: thingRef),
      ],
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((dependencies) => dependencies).toSet(),
    );
  }

  static Future<Set<DependencyFS>> dependenciesOfThingFuture({required ThingRef? thingRef}) async {
    return {...(await _dependenciesWhereThingIsDependentQuery(thingRef: thingRef).future()), ...(await _dependenciesWhereThingIsRequiredQuery(thingRef: thingRef).future())};
  }

  /// Get the DependencyFSs where things of the given group depend on other things
  static Query<DependencyFS> _dependenciesWhereGroupIsDependentQuery({required String? groupId}) => _collection.where("dependent.groupId", isEqualTo: groupId);

  static Stream<Set<DependencyFS>> _dependenciesWhereGroupIsDependentStream({required String? groupId}) => _dependenciesWhereGroupIsDependentQuery(groupId: groupId).stream();

  /// Get the DependencyFSs where things of the the given group are required by another things
  static Query<DependencyFS> _dependenciesWhereGroupIsRequiredQuery({required String? groupId}) => _collection.where("required.groupId", isEqualTo: groupId);

  static Stream<Set<DependencyFS>> _dependenciesWhereGroupIsRequiredStream({required String? groupId}) => _dependenciesWhereGroupIsRequiredQuery(groupId: groupId).stream();

  // There is no support for "or" queries, so merging two is required:
  // https://firebase.flutter.dev/docs/firestore/usage/#:~:text=the%20previous%20section.-,Logical%20OR%20queries,-.%20In%20this%20case
  // https://stackoverflow.com/a/58192843/7927429
  static Stream<Set<DependencyFS>> dependenciesOfGroupStream({required String? groupId}) {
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
  static Set<DependencyFS> getDependentDependenciesOf({required Set<DependencyFS> dependenciesBidirectional, required String? thingId}) {
    return dependenciesBidirectional.where((dependency) => dependency.required.thingId == thingId).toSet();
  }

  /// Returns the DependencyFSs that mean that the given thing *requires* (depends) upon to be able to be completed (in other words, the things that are required)
  static Set<DependencyFS> getRequiredDependenciesOf({required Set<DependencyFS> dependenciesBidirectional, required String? thingId}) {
    return dependenciesBidirectional.where((dependency) => dependency.dependent.thingId == thingId).toSet();
  }

  static Stream<Set<DependencyFS>> dependenciesOfGroupsStream({required Set<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value({});

    return CombineLatestStream(
      List.generate(groups.length, (index) => dependenciesOfGroupStream(groupId: groups.elementAt(index).id!)),
      (List<Set<DependencyFS>> streamResult) => streamResult.expand((groupDependencies) => groupDependencies).toSet(),
    );
  }
}

//#endregion

enum EditMode {
  update,
  set,
  delete,
}
