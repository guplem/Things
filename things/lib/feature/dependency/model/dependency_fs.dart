import 'package:async/async.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/utils/extensions/query.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/internet_connectivity_provider.dart';

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
// MANDATORY PARTS (rename each line for each model)
part 'dependency_fs.freezed.dart';
part 'dependency_fs.g.dart';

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
  const factory DependencyFS({
    String? id,
    required String dependentId, // ThingFS Id
    required String dependentGroupId, // GroupFS Id
    required String requiredId, // ThingFS Id
    required String requiredGroupId, // GroupFS Id
  }) = _DependencyFS;

  factory DependencyFS.fromJson(Map<String, Object?> json) => _$DependencyFSFromJson(json);

  static final CollectionReference<DependencyFS> _collection = FirebaseFirestore.instance.collection('dependencies').withConverter<DependencyFS>(
        fromFirestore: (snapshot, _) => DependencyFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  static Future<void> _batchEdit(EditMode editMode, {required List<DependencyFS> dependencies, required BuildContext context}) async {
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
          // Throw not implemented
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

    await FlutterShortcuts.awaitIf(Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected, () => batch
        .commit()
        .onError((error, stackTrace) => Debug.logError("Failed to commit batch edit (type: $editMode) of dependencies: $error"))
        .then((value) => Debug.logSuccess("Batch edit (type: $editMode) of dependencies done")) );
  }

  static Future<void> saveMany({required List<DependencyFS> dependencies, required BuildContext context}) async {
    await _batchEdit(EditMode.set, dependencies: dependencies, context: context);
  }

  static Future<void> deleteMany({required List<DependencyFS> dependencies, required BuildContext context}) async {
    await _batchEdit(EditMode.delete, dependencies: dependencies, context: context);
  }

  static Future<DependencyFS?> save({required DependencyFS dependency, required BuildContext context}) async {
    final bool isConnected = Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected;
    DependencyFS? retVal;
    if (dependency.id == null) {
      // If it is a new dependency
      await FlutterShortcuts.awaitIf(isConnected, () {
        _collection.add(dependency).catchError((error) => Debug.logError("Failed to add dependency: $error")).then((value) async {
          await value.get().then((value) => retVal = value.data());
          Debug.logSuccess("Dependency Added: ${retVal?.toJson()}");
        });
      });
    } else {
      // If it is an already existing dependency
      await FlutterShortcuts.awaitIf(isConnected, () {
        _collection.doc(dependency.id).set(dependency).catchError((error) => Debug.logError("Failed to set dependency: $error")).then((_) {
          retVal = dependency;
          Debug.logSuccess("Dependency Set: ${retVal?.toJson()}");
        });
      });
    }
    // if (retVal == null) {
    //   throw Exception("Failed to save dependency");
    // }
    return retVal!;
  }

  static delete({required String dependencyId}) {
    _collection.doc(dependencyId).delete().catchError((error) => Debug.logError("Failed to delete dependency: $error"));
    Debug.logSuccess("Sent command to delete dependency: $dependencyId");
  }

  /// Get the DependencyFSs where the given thing depends on other things
  static Query<DependencyFS> _dependenciesWhereThingIsDependentQuery({required String? thingId}) => _collection.where('dependentId', isEqualTo: thingId);

  /// Get the DependencyFSs where the given thing is the required for another one
  static Query<DependencyFS> _dependenciesWhereThingIsRequiredQuery({required String? thingId}) => _collection.where('requiredId', isEqualTo: thingId);

  static Stream<List<QuerySnapshot<DependencyFS>>> dependenciesOfThingStream({required String? thingId}) {
    if (thingId == null) return StreamZip([const Stream<QuerySnapshot<DependencyFS>>.empty()]);
    // Returns 2 streams // Package: https://pub.dev/packages/async // Info: https://stackoverflow.com/a/53398215/7927429
    return StreamZip<QuerySnapshot<DependencyFS>>([_dependenciesWhereThingIsDependentQuery(thingId: thingId).stream(), _dependenciesWhereThingIsRequiredQuery(thingId: thingId).stream()]);
  }

  static Future<List<DependencyFS>> dependenciesOfThingFuture({required String? thingId}) async {
    return [...(await _dependenciesWhereThingIsDependentQuery(thingId: thingId).future()), ...(await _dependenciesWhereThingIsRequiredQuery(thingId: thingId).future())];
  }

  /// Get the DependencyFSs where things of the given group depend on other things
  static Query<DependencyFS> _dependenciesWhereGroupIsDependentQuery({required String? groupId}) => _collection.where('dependentGroupId', isEqualTo: groupId);

  /// Get the DependencyFSs where things of the the given group are required by another things
  static Query<DependencyFS> _dependenciesWhereGroupIsRequiredQuery({required String? groupId}) => _collection.where('requiredGroupId', isEqualTo: groupId);

  static Stream<List<QuerySnapshot<DependencyFS>>> dependenciesOfGroupStream({required String? groupId}) {
    if (groupId == null) return StreamZip([const Stream<QuerySnapshot<DependencyFS>>.empty()]);
    // Returns 2 streams // Package: https://pub.dev/packages/async // Info: https://stackoverflow.com/a/53398215/7927429
    return StreamZip<QuerySnapshot<DependencyFS>>([_dependenciesWhereGroupIsDependentQuery(groupId: groupId).stream(), _dependenciesWhereGroupIsRequiredQuery(groupId: groupId).stream()]);
  }

  /// Returns the DependencyFSs that mean that another things *depend* upon the given thing to be able to be completed (in other words, the things that require the given thing)
  static List<DependencyFS> getDependentDependenciesOf({required List<DependencyFS>? dependenciesBidirectional, required ThingFS thing}) {
    return dependenciesBidirectional == null ? [] : dependenciesBidirectional.where((dependency) => dependency.requiredId == thing.id).toList();
  }

  /// Returns the DependencyFSs that mean that the given thing *requires* (depends) upon to be able to be completed (in other words, the things that are required)
  static List<DependencyFS> getRequiredDependenciesOf({required List<DependencyFS>? dependenciesBidirectional, required ThingFS thing}) {
    return dependenciesBidirectional == null ? [] : dependenciesBidirectional.where((dependency) => dependency.dependentId == thing.id).toList();
  }
}

enum EditMode {
  update,
  set,
  delete,
}
