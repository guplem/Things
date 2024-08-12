import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:rxdart/rxdart.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_repository.dart";
import "package:uuid/uuid.dart";

class ThingRepository extends iRepository<ThingFS> {
  // Static private reference to the instance
  static ThingRepository? _instance;

  // Singleton pattern
  factory ThingRepository() => _instance ??= ThingRepository._();

  // Private constructor
  ThingRepository._();

  @override
  @protected
  List<FirestoreLocation> collectionPath([List<String>? documents]) {
    if (documents == null || documents.length != 1) {
      Debug.logError("The path for the things collection must contain exactly 1 document: groupId.");
      // TODO: Turn into assertion with new Debug class
    }

    return [FirestoreLocation("groups", documents![0]), FirestoreLocation("things")];
  }

  final Map<String, CollectionReference<ThingFS>> _collections = {};

  @override
  @protected
  CollectionReference<ThingFS> collectionReference([List<String>? documents]) {
    String collectionIdentifier = documents?.join("/") ?? ""; // Even though there should be only one document, it is still a list

    _collections[collectionIdentifier] ??= collectionPointer(collectionPath(documents)).withConverter<ThingFS>(
      fromFirestore: (DocumentSnapshot<Map<String, dynamic>> snapshot, _) {
        Map<String, dynamic> json = snapshot.data()!;

        ThingFS ret = ThingFS.fromJson({
          ...json,
          "id": snapshot.id,
          "groupId": documents![0],
        });

        // TODO: This should be deleted after a (long) while, after no Things with "Priority" field in the database are left
        if (json["priority"] != null) {
          ret = ret.copyWith(importance: json["priority"] as double);
        }
        // delete until here

        // TODO: This should be deleted after a (long) while (ideally after automatic delete of completed things), meant only for compatibility during the transition from single completion to array of completion dates
        if (json["completionDate"] != null) {
          DateTime oldDate = DateTime.parse(json["completionDate"] as String);
          if (!ret.completionDates.contains(oldDate)) {
            ret = ret.copyWith(completionDates: [...ret.completionDates, oldDate]);
          }
        }
        // delete until here

        return ret;
      },
      // Because they are not stored as a property in the database, it is the document "name" and collection "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toJson();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        json.remove("groupId"); // Because the GROUP is not stored as a property in the database, it is the collection "name"
        return json;
      },
    );

    return _collections[collectionIdentifier]!;
  }

  @override
  @protected
  DocumentReference<ThingFS> documentReference(List<String> documentsPath) {
    if (documentsPath.length != 2) {
      Debug.logError("The path for the thing document must contain exactly 2 documents: groupId, thingId.");
      // TODO: Turn into assertion with new Debug class
    }
    return collectionReference([documentsPath[0]]).doc(documentsPath[1]);
  }

  //#region Fetching

  Query<ThingFS> _thingsInGroupQuery({required String groupId}) => collectionReference([groupId]);

  Stream<Set<ThingFS>> thingsInGroupStream({required String groupId}) => _thingsInGroupQuery(groupId: groupId).stream();

  Future<Set<ThingFS>> thingsInGroupFuture({required String groupId}) async => await _thingsInGroupQuery(groupId: groupId).future();

  Stream<ThingFS?> activeThingOfUserStream({required UserFS user}) {
    if (user.activeThingGroup.isNullOrEmpty || user.activeThing.isNullOrEmpty) return Stream.value(null);
    return documentReference([user.activeThingGroup!, user.activeThing!]).stream();
  }

  List<ThingFS> thingsSearch({required String searchText, Set<ThingFS>? things, int limit = 20}) {
    // Old: when things were searched in the database
    // // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    // String filteredSearchText = searchText.trim();
    // if (filteredSearchText.isNullOrEmpty) return {};
    // return await _thingsInGroupQuery(groupId: groupId)
    //     // .where("deletionDate", isNull: true)
    //     .where("name", isGreaterThanOrEqualTo: filteredSearchText)
    //     .where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
    //     .future();

    things ??= LoggedUserProvider.instance.things;
    // Set<ThingFS> choicesThings = includeDeleted ? LoggedUserProvider.instance.things : LoggedUserProvider.instance.thingsNotDeleted;

    // Set<ThingFS> choicesThings =
    //   include == ThingStatus.active
    //     ? LoggedUserProvider.instance.thingsNotCompleted
    //     : (
    //         include == ThingStatus.completed
    //             ? LoggedUserProvider.instance.thingsNotDeleted
    //             : LoggedUserProvider.instance.things
    //     );

    List<ExtractedResult<ThingFS>> results = extractTop<ThingFS>(
      query: searchText,
      limit: limit,
      choices: things.toList(growable: false),
      getter: (thing) => "${thing.name?.toLowerCase()} ${thing.description?.toLowerCase()}",
      cutoff: 35, // out of 100 (?) - the higher the more accurate but less results
    );

    return results.map((e) => e.choice).toList();
  }

  Future<Set<ThingFS>> thingsFuture({required Set<ThingRef> thingReferences}) async {
    if (thingReferences.isEmpty) return {};
    String firstGroupId = thingReferences.elementAt(0).groupId;
    if (thingReferences.map((e) => e.groupId).firstWhereOrNull((value) => value != firstGroupId) != null) {
      throw UnimplementedError("The fetching of things from multiple groups is not implemented yet");
    }
    List<String> thingsIDs = thingReferences.map((e) => e.thingId).toList();
    if (thingReferences.length > 10) throw UnimplementedError("The fetching of more than 10 things is not implemented yet");
    List<String> sublist = thingsIDs.length > 10 ? thingsIDs.sublist(0, 10) : thingsIDs; // To avoid huge lags
    return await _thingsInGroupQuery(groupId: firstGroupId).where(FieldPath.documentId, whereIn: sublist).future();
  }

  Future<ThingFS?> thingFuture({required ThingRef thingReference}) async {
    Set<ThingFS> allData = await _thingsInGroupQuery(groupId: thingReference.groupId).where(FieldPath.documentId, isEqualTo: thingReference.thingId).future();
    if (allData.isEmpty) return null;
    if (allData.length > 1) Debug.logError("More than one thing with the same ID retrieved from FS");
    return allData.first;
  }

  Stream<Set<ThingFS>> thingsOfGroupsStream({required Set<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value({});

    return CombineLatestStream(
      List.generate(groups.length, (index) => thingsInGroupStream(groupId: groups.elementAt(index).id!)),
      (List<Set<ThingFS>> streamResult) => streamResult.expand((thingsOfGroup) => thingsOfGroup).toSet(),
    );
  }

//#endregion

  //#region Update

  Future<ThingFS> create({required ThingFS thing}) async {
    if (thing.id != null) {
      Debug.logWarning(true, "The thing already exists: ${thing.toJson()}");
      return thing;
    }

    Uuid uuid = const Uuid();
    String creationId = uuid.v1(); // Generate a v1 (time-based) id

    ThingFS thingWithCreationId = thing.copyWith(creationId: creationId);
    collectionReference([thing.groupId]).add(thingWithCreationId);
    Debug.logSuccessUpload("Thing created (added): ${thing.toJson()}");

    // Get the reference to the created thing
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    Set<ThingFS> fetchedCreatedThings = await _thingsInGroupQuery(groupId: thing.groupId).where("creationId", isEqualTo: creationId).limit(1).future();
    return fetchedCreatedThings.first;
  }

  void overrideData({required ThingFS thing}) {
    if (thing.id == null) {
      // If it is a new thing
      Debug.logError("Thing creation must be handled by the [create] method");
    } else {
      // If it is a new thing
      collectionReference([thing.groupId]).doc(thing.id).set(thing).then((_) => Debug.logSuccessUpload("Thing updated (set): ${thing.toJson()}")).catchError((error) => Debug.logError("Failed to update (set) thing '${thing.id}'. ERROR: $error"));
    }
  }

  /// Marks the thing as deleted, but does not erase it from the database
  void deleteSoftSwitch({required ThingFS thing, bool? forceDeleted}) {
    bool isBeingDeleted = forceDeleted ?? thing.deletionDate == null;
    if (isBeingDeleted && LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    DateTime? resultDeletionDate = isBeingDeleted ? DateTime.now() : null;
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, deletionDate: resultDeletionDate).toJson();
    documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "deletionDate": thingJson["deletionDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing ${thing.id} to be soft deleted with date '$resultDeletionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be soft deleted with date '$resultDeletionDate': $error"));

    if (isBeingDeleted && thing.id != null) {
      // Dependencies are "hard" deleted (can not be recovered), it would be nice to have them soft deleted instead
      DependencyRepository().deleteAllFromThing(thingRef: thing.asRef());
    }
  }

  /// Deletes it from the database
  void deleteHard({required ThingFS thing}) {
    documentReference([thing.asRef().groupId, thing.asRef().thingId]).delete();
    if (thing.id != null) DependencyRepository().deleteAllFromThing(thingRef: thing.asRef());
  }

  void completed({required ThingFS thing, DateTime? date}) {
    if (LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.add(date ?? DateTime.now());
    completionDates.sort();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toJson();
    documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with dates '$completionDates'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with dates '$completionDates': $error"));
  }

  void removeCompleted({required ThingFS thing, required DateTime date}) {
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.remove(date);
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toJson();
    documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with completed date removed '$date'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with completed date removed '$date': $error"));
  }

  void reject({required ThingRef thingReference}) {
    DateTime rejectionDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, lastRejection: rejectionDate).toJson();
    documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "lastRejection": thingJson["lastRejection"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be rejected for last time with date '$rejectionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be rejected for last time with date '$rejectionDate': $error"));
  }

  void durationChange({required ThingRef thingReference, required Duration durationMin, required Duration durationMax}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, durationMin: durationMin, durationMax: durationMax).toJson();
    documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "durationMin": thingJson["durationMin"],
          "durationMax": thingJson["durationMax"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min"))
        .catchError((error) => Debug.logError("Failed to update thing have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min: $error"));
  }

  void importanceChange({required ThingRef thingReference, required double importance}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, importance: importance).toJson();
    documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "priority": null,
          "importance": thingJson["importance"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have an importance of '$importance'"))
        .catchError((error) => Debug.logError("Failed to update thing to have an importance of '$importance': $error"));
  }

  void scheduleChange({required ThingRef thingReference, required ScheduleData? schedule}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, startDate: schedule?.start, weeklySchedule: schedule?.weeklySchedule).toJson();
    documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "startDate": thingJson["startDate"],
          "weeklySchedule": thingJson["weeklySchedule"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a schedule of '$schedule'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a schedule of '$schedule': $error"));
  }

  void frequencyChange({required ThingRef thingReference, required FrequencyData frequency}) {
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      repetitionsUnit: frequency.repetitionsUnit,
      waitUnit: frequency.waitUnit,
      repetitions: frequency.repetitions,
      wait: frequency.wait,
      finishDate: frequency.finishDate,
    ).toJson();
    documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "repetitionsUnit": thingJson["repetitionsUnit"],
          "waitUnit": thingJson["waitUnit"],
          "repetitions": thingJson["repetitions"],
          "wait": thingJson["wait"],
          "finishDate": thingJson["finishDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a frequency of '$frequency'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a frequency of '$frequency': $error"));
  }

//#endregion
}
