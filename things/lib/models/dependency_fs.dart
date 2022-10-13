import 'package:async/async.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/models/thing_fs.dart';

// MANDATORY PARTS (rename each line for each model)
part 'dependency_fs.freezed.dart';

part 'dependency_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class DependencyFS with _$DependencyFS {
  const factory DependencyFS({
    String? id,
    required String dependentId, // ThingFS Id
    required String dependentGroupId, // GroupFS Id
    required String requiredId, // ThingFS Id
    required String requiredGroupId, // GroupFS Id
  }) = _DependencyFS;

  factory DependencyFS.fromJson(Map<String, Object?> json) => _$DependencyFSFromJson(json);

  static CollectionReference<DependencyFS> collection = FirebaseFirestore.instance.collection('dependencies').withConverter<DependencyFS>(
        fromFirestore: (snapshot, _) => DependencyFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  static Future<void> batchEdit(EditMode editMode, {required List<DependencyFS> dependencies}) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();

    for (DependencyFS dependency in dependencies) {
      late DocumentReference<DependencyFS> docRef;
      if (dependency.id == null) {
        docRef = collection.doc();
      } else {
        docRef = collection.doc(dependency.id);
      }
      switch (editMode) {
        case EditMode.update:
          // Throw not implemented
          throw UnimplementedError();
          // batch.update(docRef, dependency.toJson()); ??
          break;
        case EditMode.set:
          batch.set(docRef, dependency);
          break;
        case EditMode.delete:
          batch.delete(docRef);
          break;
      }
    }

    await batch
        .commit()
        .onError((error, stackTrace) => print("Failed to commit batch edit (type: ${editMode}) of dependencies: $error"))
        .then((value) => print("Batch edit (type: ${editMode}) of dependencies done"));
  }

  static Future<void> saveMany({required List<DependencyFS> dependencies}) async {
    await batchEdit(EditMode.set, dependencies: dependencies);
  }

  static Future<void> deleteMany({required List<DependencyFS> dependencies}) async {
    await batchEdit(EditMode.delete, dependencies: dependencies);
  }

  static Future<DependencyFS> save({required DependencyFS dependency}) async {
    DependencyFS? retVal;
    if (dependency.id == null) {
      // If it is a new dependency
      await collection.add(dependency).catchError((error) => print("Failed to add dependency: $error")).then((value) async {
        await value.get().then((value) => retVal = value.data());
        print("Dependency Added: ${retVal?.toJson()}");
      });
    } else {
      // If it is an already existing dependency
      await collection.doc(dependency.id).set(dependency).catchError((error) => print("Failed to set dependency: $error")).then((_) {
        retVal = dependency;
        print("Dependency Set: ${retVal?.toJson()}");
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save dependency");
    }
    return retVal!;
  }

  static Future<void> delete({required DependencyFS dependency}) async {
    await collection.doc(dependency.id).delete().catchError((error) => print("Failed to delete dependency: $error"));
    print("Dependency deleted: ${dependency.toJson()}");
  }

  static Stream<List<QuerySnapshot<DependencyFS>>> getStreamOfDependenciesOfThing({required String? thingId}) {
    if (thingId == null) return StreamZip([const Stream<QuerySnapshot<DependencyFS>>.empty()]);
    var dependent = collection.where('dependentId', isEqualTo: thingId).snapshots();
    var required = collection.where('requiredId', isEqualTo: thingId).snapshots();
    return StreamZip<QuerySnapshot<DependencyFS>>([dependent, required]); // Returns 2 streams // Package: https://pub.dev/packages/async // Info: https://stackoverflow.com/a/53398215/7927429
  }

  // Get the things that *depend* upon the given thing to be able to be completed (in other words, the things that require the given thing)
  static List<DependencyFS> getDependentDependenciesOf({required List<DependencyFS>? dependenciesBidirectional, required ThingFS thing}) {
    return dependenciesBidirectional == null ? [] : dependenciesBidirectional.where((dependency) => dependency.requiredId == thing.id).toList();
  }

  // Get the things this the given thing *requires* (depends) upon to be able to be completed (in other words, the things that are required)
  static List<DependencyFS> getRequiredDependenciesOf({required List<DependencyFS>? dependenciesBidirectional, required ThingFS thing}) {
    return dependenciesBidirectional == null ? [] : dependenciesBidirectional.where((dependency) => dependency.dependentId == thing.id).toList();
  }

  static Stream<List<QuerySnapshot<DependencyFS>>> getStreamOfDependenciesOfGroup({String? groupId}) {
    if (groupId == null) return StreamZip([const Stream<QuerySnapshot<DependencyFS>>.empty()]);
    var dependent = collection.where('dependentGroupId', isEqualTo: groupId).snapshots();
    var required = collection.where('requiredGroupId', isEqualTo: groupId).snapshots();
    return StreamZip<QuerySnapshot<DependencyFS>>([dependent, required]); // Returns 2 streams // Package: https://pub.dev/packages/async // Info: https://stackoverflow.com/a/53398215/7927429
  }
}

enum EditMode {
  update,
  set,
  delete,
}
