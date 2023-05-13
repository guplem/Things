import "package:cloud_firestore/cloud_firestore.dart";
import "package:rxdart/rxdart.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "thing_fs.freezed.dart";

part "thing_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class ThingFS with _$ThingFS {
  //#region Definition

  const factory ThingFS({
    String? id,
    @Default("") String creationId,
    required String groupId, // Not stored in database, only for use in the front-end
    String? name,
    String? description,
    DateTime? completionDate,
    DateTime? deletionDate,
    @Default(0.5) double priority,
    DateTime? lastRejection,
    @Default(Duration(minutes: 0)) Duration? durationMin,
    @Default(Duration(minutes: 5)) Duration? durationMax,
  }) = _ThingFS;

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> _collection({required String groupId}) {
    return FirebaseFirestore.instance.collection("groups").doc(groupId).collection("things").withConverter<ThingFS>(
          fromFirestore: (snapshot, _) => ThingFS.fromJson({...snapshot.data()!, "id": snapshot.id, "groupId": groupId}),
          // Because they are not stored as a property in the database, it is the document "name" and collection "name"
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
            json.remove("groupId"); // Because the GROUP is not stored as a property in the database, it is the collection "name"
            return json;
          },
        );
  }

  static DocumentReference<ThingFS> _thingDocReference({required ThingReference thingReference}) => _collection(groupId: thingReference.groupId).doc(thingReference.thingId);

  //#endregion

  //#region Update

  static Future<ThingFS> create({required ThingFS thing}) async {
    if (thing.id != null) {
      Debug.logWarning(true, "The thing already exists: ${thing.toJson()}");
      return thing;
    }

    var uuid = const Uuid();
    String creationId = uuid.v1(); // Generate a v1 (time-based) id

    ThingFS thingWithCreationId = thing.copyWith(creationId: creationId);
    _collection(groupId: thing.groupId).add(thingWithCreationId);
    Debug.logSuccessUpload("Thing created (added): ${thing.toJson()}");

    // Get the reference to the created thing
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    List<ThingFS> createdThingList = await _thingsInGroupQuery(groupId: thing.groupId).where("creationId", isEqualTo: creationId).limit(1).future();
    return createdThingList.first;
  }

  static void overrideData({required ThingFS thing}) {
    if (thing.id == null) {
      // If it is a new thing
      Debug.logError("Thing creation must be handled by the [create] method");
    } else {
      // If it is a new thing
      _collection(groupId: thing.groupId)
          .doc(thing.id)
          .set(thing)
          .then((_) => Debug.logSuccessUpload("Thing updated (set): ${thing.toJson()}"))
          .catchError((error) => Debug.logError("Failed to update (set) thing '${thing.id}'. ERROR: $error"));
    }
  }

  /// Marks the thing as deleted, but does not erase it from the database
  static void deleteSoftSwitch({required ThingFS thing, bool? forceDeleted}) {
    bool isBeingDeleted = forceDeleted ?? thing.deletionDate == null;
    if (isBeingDeleted && LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    DateTime? resultDeletionDate = isBeingDeleted ? DateTime.now() : null;
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, deletionDate: resultDeletionDate).toJson();
    _thingDocReference(thingReference: ThingReference(groupId: thing.groupId, thingId: thing.id!))
        .update({
          "deletionDate": thingJson["deletionDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be soft deleted with date '$resultDeletionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be soft deleted with date '$resultDeletionDate': $error"));

    if (isBeingDeleted && thing.id != null) {
      // Dependencies are "hard" deleted (can not be recovered), it would be nice to have them soft deleted instead
      DependencyFS.deleteAllFromThing(thingId: thing.id!);
    }
  }

  /// Deletes it from the database
  static void deleteHard({required ThingFS thing}) {
    _thingDocReference(thingReference: ThingReference(groupId: thing.groupId, thingId: thing.id!)).delete();
    if (thing.id != null) DependencyFS.deleteAllFromThing(thingId: thing.id!);
  }

  /// Switched the competition state of the task, unless the [forceCompletedStateTo] is set to true or false, which will set it to completed (true) or uncompleted (false) regardless of the current state
  static void completed({required ThingFS thing, bool? forceCompletedStateTo}) {
    bool isThingCompleted = forceCompletedStateTo ?? thing.completionDate == null;
    if (isThingCompleted && LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    DateTime? resultCompletionDate = isThingCompleted ? DateTime.now() : null;
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDate: resultCompletionDate).toJson();
    _thingDocReference(thingReference: ThingReference(groupId: thing.groupId, thingId: thing.id!))
        .update({
          "completionDate": thingJson["completionDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with date '$resultCompletionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with date '$resultCompletionDate': $error"));
  }

  static void reject({required ThingReference thingReference}) {
    DateTime rejectionDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, completionDate: rejectionDate).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "lastRejection": thingJson["lastRejection"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be rejected for last time with date '$rejectionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be rejected for last time with date '$rejectionDate': $error"));
  }

  static void durationChange({required ThingReference thingReference, required Duration? durationMin, required Duration? durationMax}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, durationMin: durationMin, durationMax: durationMax).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "durationMin": thingJson["durationMin"],
          "durationMax": thingJson["durationMax"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have min duration of '${durationMin?.inMinutes}'min and a max duration of '${durationMax?.inMinutes}'min"))
        .catchError((error) => Debug.logError("Failed to update thing have min duration of '${durationMin?.inMinutes}'min and a max duration of '${durationMax?.inMinutes}'min: $error"));
  }

  //#endregion

  //#region Fetching

  static Query<ThingFS> _thingsInGroupQuery({required String groupId}) => _collection(groupId: groupId);

  static Stream<List<ThingFS>> thingsInGroupStream({required String groupId}) => _thingsInGroupQuery(groupId: groupId).stream();

  static Future<List<ThingFS>> thingsInGroupFuture({required String groupId}) async => await _thingsInGroupQuery(groupId: groupId).future();

  static Stream<ThingFS?> activeThingOfUserStream({required UserFS user}) {
    if (user.activeThingGroup.isNullOrEmpty || user.activeThing.isNullOrEmpty) return Stream.value(null);
    return _collection(groupId: user.activeThingGroup!).doc(user.activeThing!).stream();
  }

  static Future<List<ThingFS>> thingsSearchFuture({required String searchText, required String groupId}) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];

    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    return await _thingsInGroupQuery(groupId: groupId)
        // .where("deletionDate", isNull: true)
        .where("name", isGreaterThanOrEqualTo: filteredSearchText)
        .where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
        .future();
  }

  static Future<List<ThingFS>> thingsFuture({required List<ThingReference> thingReferences}) async {
    if (thingReferences.isEmpty) return [];
    String firstGroupId = thingReferences.elementAt(0).groupId;
    if (thingReferences.map((e) => e.groupId).firstWhereOrNull((value) => value != firstGroupId) != null) {
      throw UnimplementedError("The fetching of things from multiple groups is not implemented yet");
    }
    List<String> thingsIDs = thingReferences.map((e) => e.thingId).toList();
    if (thingReferences.length > 10) throw UnimplementedError("The fetching of more than 10 things is not implemented yet");
    List<String> sublist = thingsIDs.length > 10 ? thingsIDs.sublist(0, 10) : thingsIDs; // To avoid huge lags
    return await _thingsInGroupQuery(groupId: firstGroupId).where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<ThingFS?> thingFuture({required ThingReference thingReference}) async {
    List<ThingFS> allData = await _thingsInGroupQuery(groupId: thingReference.groupId).where(FieldPath.documentId, isEqualTo: thingReference.thingId).future();
    if (allData.isEmpty) return null;
    if (allData.length > 1) Debug.logError("More than one thing with the same ID retrieved from FS");
    return allData[0];
  }

  // Shouldn't be used anymore, use [thingsOfGroupsStream] instead
  // static Future<List<ThingFS>> thingsOfAllGroupsOfLoggedUserFuture() async {
  //   List<GroupFS> allUserGroups = await GroupFS.groupsOfUserFuture();
  //   List<ThingFS> things = [];
  //   for (GroupFS group in allUserGroups) {
  //     // Nice to have: Think of a way to avoid waiting for the first group to finish downloading its tasks to start loading the next groups tasks
  //     things.addAll(await _thingsInGroupQuery(groupId: group.id!).future());
  //   }
  //   return things;
  // }

  static Stream<List<ThingFS>> thingsOfGroupsStream({required List<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value([]);

    return CombineLatestStream(
      List.generate(groups.length, (index) => thingsInGroupStream(groupId: groups.elementAt(index).id!)),
      (List<List<ThingFS>> allGroups) => allGroups.expand((groupThings) => groupThings).toList(),
    );
  }

//#endregion
}
