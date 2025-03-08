import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_many_streamed_repository.dart";

class ThingRepository extends iManyStreamedRepository<ThingFS> {
  // Static private reference to the instance
  static ThingRepository? _instance;

  // Singleton pattern
  factory ThingRepository() => _instance ??= ThingRepository._initialize();

  // Private constructor
  ThingRepository._initialize()
      : super(
          repositoryName: "ThingRepository",
          collectionPath: ["groups", "things"],
        );

  @override
  @protected
  CollectionReference<ThingFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<ThingFS>(
      fromFirestore: (DocumentSnapshot<Map<String, dynamic>> snapshot, _) {
        Map<String, dynamic> json = snapshot.data()!;

        ThingFS ret = ThingFSMapper.fromMap({
          ...json,
          "id": snapshot.id,
          "groupId": parentDocumentIds![0],
        });

        // This could be deleted after a (long) while (like 2026), after no Things with "Priority" field in the database are left (now it's "importance")
        if (json["priority"] != null) {
          ret = ret.copyWith(importance: json["priority"] as double);
        }
        // delete until here

        // This could be deleted after a (long) while (like 2026), meant only for compatibility during the transition from single completion to array of completion dates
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
        Map<String, dynamic> json = dataObj.toMap();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        json.remove("groupId"); // Because the GROUP is not stored as a property in the database, it is the collection "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

//#region data STREAM

  void processMigrations(Set<String> added) {
    // For each newly received thing (all on the first fetch), we process the deletion stages

    final Set<ThingFS> newThings = added.map((id) => dataNotifiersMap[id]).map((e) => e?.value).whereNotNull().toSet();

    if (newThings.isNotEmpty) {
      final daysUntilAutomaticDeletionOfFinalizedThings = LoggedUserService().userNotifier.value!.daysUntilAutomaticDeletionOfFinalizedThings;
      final daysUntilPermanentDeletionOfDeletedThings = LoggedUserService().userNotifier.value!.daysUntilPermanentDeletionOfDeletedThings;

      for (final ThingFS newThing in newThings) {
        newThing.processThingDeletionStages(
          daysFromFinalizedUntilSoftDeleted: daysUntilAutomaticDeletionOfFinalizedThings,
          daysFromSoftDeletedToPermanentlyDeleted: daysUntilPermanentDeletionOfDeletedThings,
        );
      }
    }
  }

//#endregion

//#region Fetching

  Set<ThingFS> get thingsNotDeleted => data.where((element) => element.deletionDate == null).toSet();

  Stream<ThingFS?> activeThingOfUser({required UserFS user}) {
    if (user.activeThingGroup.isNullOrEmpty || user.activeThing.isNullOrEmpty) return Stream.value(null);
    return documentReference([user.activeThingGroup!, user.activeThing!]).stream();
  }

  // TODO: ThingsSearch should return List<ValueNotifier<ThingFS>> (not nullable since only can search on loaded data). Imitating the "updateFilteredOptions" method in the GroupSelector
  List<ThingRef> thingsSearch({required String searchText, Set<ThingFS>? things, int limit = 20}) {
    // Old: when things were searched in the database
    // // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    // String filteredSearchText = searchText.trim();
    // if (filteredSearchText.isNullOrEmpty) return {};
    // Query<ThingFS> _thingsInGroupQuery({required String groupId}) = collectionReference([groupId]);
    // return await _thingsInGroupQuery(groupId: groupId)
    //     // .where("deletionDate", isNull: true)
    //     .where("name", isGreaterThanOrEqualTo: filteredSearchText)
    //     .where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
    //     .future();

    // ignore: deprecated_member_use_from_same_package
    things ??= ThingRepository().data;
    // Set<ThingFS> choicesThings = includeDeleted ? LoggedUserProvider().things : LoggedUserProvider().thingsNotDeleted;

    // Set<ThingFS> choicesThings =
    //   include == ThingStatus.active
    //     ? LoggedUserProvider().thingsNotCompleted
    //     : (
    //         include == ThingStatus.completed
    //             ? LoggedUserProvider().thingsNotDeleted
    //             : LoggedUserProvider().things
    //     );

    List<ExtractedResult<ThingFS>> results = extractTop<ThingFS>(
      query: searchText,
      limit: limit,
      choices: things.toList(growable: false),
      getter: (thing) => "${thing.name?.toLowerCase()} ${thing.description?.toLowerCase()}",
      cutoff: 40, // out of 100 (?) - the higher the more accurate but less results
    );

    return results.map((e) => e.choice.asRef()).toList();
  }

  Set<Dependency> get allDependencies {
    return ThingRepository().data.map((e) => e.dependencies).expand((e) => e).toSet();
  }

  ValueListenable<List<ValueNotifier<ThingFS>>> getThingsOfGroup(String groupId) {
    // TODO: This probably does not need to be a ValueNotifier, but just a list of value notifiers, since the outter value notifier won't ever be updated
    final filteredThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

    // Update filtered list whenever the main data changes
    dataNotifiers.addListener(() {
      final thingsList = dataNotifiers.value.toList();
      thingsList.removeWhere((thing) => thing.value.groupId != groupId || thing.value.deletionDate != null);
      thingsList.sort((a, b) => a.value.compareForSorting(b.value));
      filteredThings.value = thingsList;
    });

    // Initialize with current data
    final thingsList = dataNotifiers.value.toList();
    thingsList.removeWhere((thing) => thing.value.groupId != groupId || thing.value.deletionDate != null);
    thingsList.sort((a, b) => a.value.compareForSorting(b.value));
    filteredThings.value = thingsList;

    return filteredThings;
  }

  ValueListenable<List<ValueNotifier<ThingFS>>> getDeletedThings() {
    // TODO: This probably does not need to be a ValueNotifier, but just a list of value notifiers, since the outter value notifier won't ever be updated
    final filteredThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

    // Update filtered list whenever the main data changes
    dataNotifiers.addListener(() {
      final thingsList = dataNotifiers.value.toList();
      thingsList.removeWhere((thing) => thing.value.deletionDate == null);
      thingsList.sort((b, a) => (a.value.deletionDate ?? DateTime.now()).compareTo(b.value.deletionDate ?? DateTime.now()));
      filteredThings.value = thingsList;
    });

    // Initialize with current data
    final thingsList = dataNotifiers.value.toList();
    thingsList.removeWhere((thing) => thing.value.deletionDate == null);
    thingsList.sort((b, a) => (a.value.deletionDate ?? DateTime.now()).compareTo(b.value.deletionDate ?? DateTime.now()));
    filteredThings.value = thingsList;

    return filteredThings;
  }

//#endregion

//#region Update

  @override
  Future<void> deleteHard({List<String>? parentDocumentIds, required Set<String> documentIds}) async {
    final List<Future<void>> dependenciesFutures = [];
    for (String id in documentIds) {
      // DependencyRepository().deleteAllFromThing(thingRef: ThingRef(thingId: id, groupId: parentDocumentIds!.last));
      dependenciesFutures.add(removeDependenciesFromOtherThingsTo(ThingRef(thingId: id, groupId: parentDocumentIds!.last)));
    }
    await Future.wait(dependenciesFutures);
    return super.deleteHard(documentIds: documentIds, parentDocumentIds: parentDocumentIds);
  }

  /// Marks the thing as deleted, but does not erase it from the database
  /// The dependencies are deleted on the other things that depend on this one are removed on "hard delete", this way the thing can be restored and the dependencies mantained
  Future<void> deleteSoftSwitch({required ThingFS thing, bool? forceDeleted}) {
    bool isBeingDeleted = forceDeleted ?? thing.deletionDate == null;
    if (isBeingDeleted && LoggedUserService().userNotifier.value!.activeThing == thing.id) {
      UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    DateTime? resultDeletionDate = isBeingDeleted ? DateTime.now() : null;
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, deletionDate: resultDeletionDate).toMap();

    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "deletionDate": thingJson["deletionDate"],
        })
        .then((_) => Debug.logUploaded("Updated thing ${thing.id} to be soft deleted with date '$resultDeletionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be soft deleted with date '$resultDeletionDate': $error"));
  }

  Future<void> completed({required ThingFS thing, DateTime? date}) {
    if (LoggedUserService().userNotifier.value!.activeThing == thing.id) {
      UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.add(date ?? DateTime.now());
    completionDates.sort();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toMap();
    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logUploaded("Updated thing to be completed with dates '$completionDates'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with dates '$completionDates': $error"));
  }

  Future<void> removeCompleted({required ThingFS thing, required DateTime date}) {
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.remove(date);
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toMap();
    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logUploaded("Updated thing to be completed with completed date removed '$date'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with completed date removed '$date': $error"));
  }

  Future<void> reject({required ThingRef thingReference}) {
    DateTime rejectionDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, lastRejection: rejectionDate).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "lastRejection": thingJson["lastRejection"],
        })
        .then((_) => Debug.logUploaded("Updated thing to be rejected for last time with date '$rejectionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be rejected for last time with date '$rejectionDate': $error"));
  }

  Future<void> durationChange({required ThingRef thingReference, required Duration durationMin, required Duration durationMax}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, durationMin: durationMin, durationMax: durationMax).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "durationMin": thingJson["durationMin"],
          "durationMax": thingJson["durationMax"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min"))
        .catchError((error) => Debug.logError("Failed to update thing have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min: $error"));
  }

  Future<void> importanceChange({required ThingRef thingReference, required double importance}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, importance: importance).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "priority": null,
          "importance": thingJson["importance"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have an importance of '$importance'"))
        .catchError((error) => Debug.logError("Failed to update thing to have an importance of '$importance': $error"));
  }

  Future<void> scheduleChange({required ThingRef thingReference, required ScheduleData? schedule}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, startDate: schedule?.start, weeklySchedule: schedule?.weeklySchedule).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "startDate": thingJson["startDate"],
          "weeklySchedule": thingJson["weeklySchedule"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have a schedule of '$schedule'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a schedule of '$schedule': $error"));
  }

  Future<void> frequencyChange({required ThingRef thingReference, required FrequencyData frequency}) {
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      repetitionsUnit: frequency.repetitionsUnit,
      waitUnit: frequency.waitUnit,
      repetitions: frequency.repetitions,
      wait: frequency.wait,
      finishDate: frequency.finishDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "repetitionsUnit": thingJson["repetitionsUnit"],
          "waitUnit": thingJson["waitUnit"],
          "repetitions": thingJson["repetitions"],
          "wait": thingJson["wait"],
          "finishDate": thingJson["finishDate"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have a frequency of '$frequency'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a frequency of '$frequency': $error"));
  }

  Future<void> dependenciesChange({required ThingRef thingReference, required Set<Dependency> dependencies}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, dependencies: dependencies).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "dependencies": thingJson["dependencies"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have dependencies of '$dependencies'"))
        .catchError((error) => Debug.logError("Failed to update thing to have dependencies of '$dependencies': $error"));
  }

  Future<void> needsChange({required ThingRef thingReference, required Set<String> needs}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, needs: needs).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "needs": thingJson["needs"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have needs of '$needs'"))
        .catchError((error) => Debug.logError("Failed to update thing to have needs of '$needs': $error"));
  }

  Future<void> removeDependenciesFromOtherThingsTo(ThingRef asRef) {
    // TODO: Remove the dependencies from other things that depend on this one
    return Future.value();
  }

//#endregion
}
