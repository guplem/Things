import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:things/data/i_streamed_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/frequency/frequency_data.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/schedule/schedule_data.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/user/data/user_repository.dart";

class ThingRepository extends iStreamedRepository<ThingFS> {
  // Static private reference to the instance
  static ThingRepository? _instance;

  // Singleton pattern
  factory ThingRepository() => _instance ??= ThingRepository._initialize();

  // Private constructor
  ThingRepository._initialize() : super(repositoryName: "ThingRepository", collectionPath: ["groups", "things"]);

  @override
  @protected
  CollectionReference<ThingFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<ThingFS>(
      fromFirestore: (DocumentSnapshot<Map<String, dynamic>> snapshot, _) {
        Map<String, dynamic> json = snapshot.data()!;

        ThingFS ret = ThingFSMapper.fromMap({...json, "id": snapshot.id, "groupId": parentDocumentIds![0]});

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

  Future<void> processMigrations(Set<String> added) async {
    // For each newly received thing (all on the first fetch), we process the deletion stages

    final Set<ThingFS> newThings = added.map((id) => dataNotifiersMap[id]).map((e) => e?.value).whereNotNull().toSet();

    if (newThings.isNotEmpty) {
      final daysUntilAutomaticDeletionOfFinalizedThings = LoggedUserService().userNotifier.value!.daysUntilAutomaticDeletionOfFinalizedThings;
      final daysUntilPermanentDeletionOfDeletedThings = LoggedUserService().userNotifier.value!.daysUntilPermanentDeletionOfDeletedThings;

      final List<Future<void>> futures = [];
      for (final ThingFS newThing in newThings) {
        futures.add(
          newThing.processThingDeletionStages(
            daysFromFinalizedUntilSoftDeleted: daysUntilAutomaticDeletionOfFinalizedThings,
            daysFromSoftDeletedToPermanentlyDeleted: daysUntilPermanentDeletionOfDeletedThings,
          ),
        );
      }
      await Future.wait(futures);
    }
  }

  //#endregion

  //#region Fetching

  Set<ThingFS> get thingsNotDeletedRawData => rawData.where((element) => element.deletionDate == null).toSet();

  /// The text of a Thing that the fuzzy search compares the search text against.
  /// A missing name or description contributes nothing: interpolating it would put the word "null" in the text, which both
  /// matches the query "null" and lifts the score of every unrelated query above the cutoff.
  /// The text is not lowercased here because the fuzzy matcher already lowercases both sides before comparing.
  static String _searchableText(ThingFS thing) => <String?>[thing.name, thing.description].whereNotNull().join(" ");

  /// Performs a fuzzy search on the given [searchText] within the provided [things].
  /// If [things] is not provided, it defaults to searching within every Thing in the cache, deleted ones included.
  /// Returns a sorted list of [ThingRef] by text similarity.
  List<ThingRef> thingsSearch({required String searchText, Set<ThingFS>? things, int limit = 20}) {
    // Old: Previsouly the search was done in the databse but firebase does not have proper text search: https://stackoverflow.com/a/68226813/7927429

    things ??= ThingRepository().rawData;

    /// [extractTop] returns a sorted list of the most similar choices
    List<ExtractedResult<ThingFS>> results = extractTop<ThingFS>(
      query: searchText,
      limit: limit,
      choices: things.toList(growable: false),
      getter: _searchableText,
      cutoff: 35, // out of 100 (?) - the higher the more accurate but less results, since we are using "limit", we could be less strict on this
    );

    return results.map((e) => e.choice.asRef()).toList();
  }

  // ValueListenable<List<ValueNotifier<ThingFS>>> getThingsOfGroup(String groupId) {
  //   final filteredThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

  //   // Update filtered list whenever the main data changes
  //   getAllLoaded.addListener(() {
  //     final thingsList = getAllLoaded.value.toList();
  //     thingsList.removeWhere((thing) => thing.value.groupId != groupId || thing.value.deletionDate != null);
  //     thingsList.sort((a, b) => a.value.compareForSorting(b.value));
  //     // If the lists are different, update the value
  //     if (filteredThings.value.length != thingsList.length) {
  //       filteredThings.value = thingsList;
  //     } else {
  //       for (int i = 0; i < filteredThings.value.length; i++) {
  //         if (filteredThings.value[i].value != thingsList[i].value) {
  //           filteredThings.value = thingsList;
  //           break;
  //         }
  //       }
  //     }
  //   });

  //   // Initialize with current data
  //   final thingsList = getAllLoaded.value.toList();
  //   thingsList.removeWhere((thing) => thing.value.groupId != groupId || thing.value.deletionDate != null);
  //   thingsList.sort((a, b) => a.value.compareForSorting(b.value));
  //   filteredThings.value = thingsList;

  //   return filteredThings;
  // }

  // ValueListenable<List<ValueNotifier<ThingFS>>> getDeletedThings() {
  //   final filteredThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

  //   // Update filtered list whenever the main data changes
  //   getAllLoaded.addListener(() {
  //     final thingsList = getAllLoaded.value.toList();
  //     thingsList.removeWhere((thing) => thing.value.deletionDate == null);
  //     thingsList.sort((b, a) => (a.value.deletionDate ?? DateTime.now()).compareTo(b.value.deletionDate ?? DateTime.now()));
  //     // If the lists are different, update the value
  //     if (filteredThings.value.length != thingsList.length) {
  //       filteredThings.value = thingsList;
  //     } else {
  //       for (int i = 0; i < filteredThings.value.length; i++) {
  //         if (filteredThings.value[i].value != thingsList[i].value) {
  //           filteredThings.value = thingsList;
  //           break;
  //         }
  //       }
  //     }
  //   });

  //   // Initialize with current data
  //   final thingsList = getAllLoaded.value.toList();
  //   thingsList.removeWhere((thing) => thing.value.deletionDate == null);
  //   thingsList.sort((b, a) => (a.value.deletionDate ?? DateTime.now()).compareTo(b.value.deletionDate ?? DateTime.now()));
  //   filteredThings.value = thingsList;

  //   return filteredThings;
  // }

  //#endregion

  //#region Update

  @override
  Future<void> deleteHard({List<String>? parentDocumentIds, required Set<String> documentIds}) async {
    final List<Future<void>> dependenciesFutures = [];
    for (String id in documentIds) {
      // Delete the dependencies on this thing of other things
      Set<ThingFS> dependants = rawData.where((element) => element.dependencies.any((element) => element.thingId == id)).toSet();
      for (ThingFS dependant in dependants) {
        Set<Dependency> updatedDependencies = {...dependant.dependencies};
        updatedDependencies.removeWhere((element) => element.thingId == id);
        dependenciesFutures.add(
          set(
            objects: {dependant.copyWith(dependencies: updatedDependencies)},
            parentDocumentIds: [dependant.groupId],
          ),
        );
      }
    }
    await Future.wait(dependenciesFutures);
    // Delete it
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
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, deletionDate: resultDeletionDate, updateDate: updateDate).toMap();

    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({"deletionDate": thingJson["deletionDate"], "updateDate": thingJson["updateDate"]})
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
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates, updateDate: updateDate).toMap();
    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({"completionDates": thingJson["completionDates"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to be completed with dates '$completionDates'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with dates '$completionDates': $error"));
  }

  Future<void> removeCompleted({required ThingFS thing, required DateTime date}) {
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.remove(date);
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates, updateDate: updateDate).toMap();
    return documentReference([thing.asRef().groupId, thing.asRef().thingId])
        .update({"completionDates": thingJson["completionDates"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to be completed with completed date removed '$date'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with completed date removed '$date': $error"));
  }

  Future<void> reject({required ThingRef thingReference}) {
    DateTime rejectionDate = DateTime.now();
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      lastRejection: rejectionDate,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"lastRejection": thingJson["lastRejection"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to be rejected for last time with date '$rejectionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be rejected for last time with date '$rejectionDate': $error"));
  }

  Future<void> durationChange({required ThingRef thingReference, required Duration durationMin, required Duration durationMax}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      durationMin: durationMin,
      durationMax: durationMax,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"durationMin": thingJson["durationMin"], "durationMax": thingJson["durationMax"], "updateDate": thingJson["updateDate"]})
        .then(
          (_) => Debug.logUploaded(
            "Updated thing to have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min",
          ),
        )
        .catchError(
          (error) => Debug.logError(
            "Failed to update thing have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min: $error",
          ),
        );
  }

  Future<void> importanceChange({required ThingRef thingReference, required double importance}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      importance: importance,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"priority": null, "importance": thingJson["importance"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to have an importance of '$importance'"))
        .catchError((error) => Debug.logError("Failed to update thing to have an importance of '$importance': $error"));
  }

  Future<void> scheduleChange({required ThingRef thingReference, required ScheduleData? schedule}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      startDate: schedule?.start,
      weeklySchedule: schedule?.weeklySchedule,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"startDate": thingJson["startDate"], "weeklySchedule": thingJson["weeklySchedule"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to have a schedule of '$schedule'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a schedule of '$schedule': $error"));
  }

  Future<void> frequencyChange({required ThingRef thingReference, required FrequencyData frequency}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      repetitionsUnit: frequency.repetitionsUnit,
      waitUnit: frequency.waitUnit,
      repetitions: frequency.repetitions,
      wait: frequency.wait,
      finishDate: frequency.finishDate,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({
          "repetitionsUnit": thingJson["repetitionsUnit"],
          "waitUnit": thingJson["waitUnit"],
          "repetitions": thingJson["repetitions"],
          "wait": thingJson["wait"],
          "finishDate": thingJson["finishDate"],
          "updateDate": thingJson["updateDate"],
        })
        .then((_) => Debug.logUploaded("Updated thing to have a frequency of '$frequency'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a frequency of '$frequency': $error"));
  }

  Future<void> dependenciesChange({required ThingRef thingReference, required Set<Dependency> dependencies}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      dependencies: dependencies,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"dependencies": thingJson["dependencies"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to have dependencies of '$dependencies'"))
        .catchError((error) => Debug.logError("Failed to update thing to have dependencies of '$dependencies': $error"));
  }

  Future<void> needsChange({required ThingRef thingReference, required Set<String> needs}) {
    DateTime updateDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      needs: needs,
      updateDate: updateDate,
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"needs": thingJson["needs"], "updateDate": thingJson["updateDate"]})
        .then((_) => Debug.logUploaded("Updated thing to have needs of '$needs'"))
        .catchError((error) => Debug.logError("Failed to update thing to have needs of '$needs': $error"));
  }

  /// This is done to trigger the value listenables of all devices listening to the thing, to know that something related to the thing has changed
  Future<void> dependantsUpdate({required ThingRef thingReference}) {
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      lastUpdateOfDependants: DateTime.now(),
    ).toMap();
    return documentReference([thingReference.groupId, thingReference.thingId])
        .update({"lastUpdateOfDependants": thingJson["lastUpdateOfDependants"]})
        .then((_) => Debug.logUploaded("Updated thing dependants"))
        .catchError((error) => Debug.logError("Failed to update thing dependants: $error"));
  }

  /// Moves a Thing from one group to another.
  ///
  /// This involves:
  /// 1. Creating the Thing in the new group (with a new ID)
  /// 2. Updating other Things that depend on the moved Thing (their dependencies point to the old thingId/groupId)
  /// 3. Updating the user's active thing reference if it was the moved Thing
  /// 4. Deleting the old Thing from the original group
  ///
  /// Returns the newly created Thing in the new group, or null if the operation failed.
  Future<ThingFS?> moveToGroup({
    required ThingFS thing,
    required String newGroupId,
    required String? currentActiveThingId,
    required Future<void> Function(ThingFS newThing) updateActiveThingCallback,
  }) async {
    if (thing.id == null) {
      Debug.logError("Cannot move a Thing without an ID to a new group");
      return null;
    }

    final String oldThingId = thing.id!;
    final String oldGroupId = thing.groupId;

    // 0. Reconcile Needs - map old Need IDs to new Need IDs based on name matching
    // This may create new Needs in the target Group if they don't exist
    final Set<String> reconciledNeeds = await _reconcileNeedsForGroupTransfer(
      thingNeeds: thing.needs,
      sourceGroupId: oldGroupId,
      targetGroupId: newGroupId,
    );

    // 1. Create the Thing in the new group (with a new ID and reconciled needs)
    final ThingFS thingForNewGroup = thing.copyWith(id: null, groupId: newGroupId, needs: reconciledNeeds);
    final Set<ThingFS> createdThings = await (await set(objects: <ThingFS>{thingForNewGroup}, parentDocumentIds: <String>[newGroupId])).future();

    if (createdThings.isEmpty || createdThings.first.id == null) {
      Debug.logError("Failed to create Thing in new group");
      return null;
    }

    final ThingFS newThing = createdThings.first;
    final String newThingId = newThing.id!;

    Debug.log("Thing moved: old($oldGroupId/$oldThingId) -> new($newGroupId/$newThingId), needs: ${thing.needs.length} -> ${reconciledNeeds.length}");

    // 1b. Update the moved thing's own dependencies to use the new thing ID as dependantThingId
    if (newThing.dependencies.isNotEmpty) {
      final Set<Dependency> updatedOwnDependencies = newThing.dependencies.map((Dependency dep) {
        return dep.copyWith(dependantThingId: newThingId);
      }).toSet();
      await dependenciesChange(thingReference: newThing.asRef(), dependencies: updatedOwnDependencies);
      Debug.log("Updated moved thing's own dependencies with new dependantThingId: $newThingId");
    }

    // 2. Update other Things that depend on the moved Thing
    // Find all things that have a dependency pointing to the old thing
    final Set<ThingFS> allThings = rawData;
    final List<Future<void>> updateFutures = [];

    for (final ThingFS otherThing in allThings) {
      // Skip the old thing itself
      if (otherThing.id == oldThingId && otherThing.groupId == oldGroupId) continue;
      // Skip the new thing (just created)
      if (otherThing.id == newThingId && otherThing.groupId == newGroupId) continue;

      // Check if this thing has any dependencies pointing to the old thing
      final Set<Dependency> oldDependencies = otherThing.dependencies;
      final bool hasDependencyToOldThing = oldDependencies.any((Dependency dep) => dep.thingId == oldThingId && dep.groupId == oldGroupId);

      if (hasDependencyToOldThing) {
        // Update dependencies to point to the new thing
        final Set<Dependency> updatedDependencies = oldDependencies.map((Dependency dep) {
          if (dep.thingId == oldThingId && dep.groupId == oldGroupId) {
            return Dependency(
              thingId: newThingId,
              groupId: newGroupId,
              completionCriteria: dep.completionCriteria,
              dependantThingId: dep.dependantThingId,
            );
          }
          return dep;
        }).toSet();

        Debug.log("Updating dependencies of ${otherThing.id} to point to new thing location");
        updateFutures.add(dependenciesChange(thingReference: otherThing.asRef(), dependencies: updatedDependencies));
      }
    }

    // Wait for all dependency updates to complete
    if (updateFutures.isNotEmpty) {
      await Future.wait(updateFutures);
      Debug.log("Updated ${updateFutures.length} things with dependencies pointing to the moved thing");
    }

    // 3. Update the user's active thing reference if it was the moved Thing
    if (currentActiveThingId == oldThingId) {
      await updateActiveThingCallback(newThing);
    }

    // 4. Delete the old Thing from the original group
    await deleteHard(parentDocumentIds: <String>[oldGroupId], documentIds: <String>{oldThingId});

    Debug.logUploaded("Successfully moved Thing from $oldGroupId/$oldThingId to $newGroupId/$newThingId");

    return newThing;
  }

  /// Reconciles Need IDs when moving a Thing to a different Group.
  ///
  /// For each Need on the Thing:
  /// 1. Looks up the Need name from the source Group
  /// 2. Tries to find a Need with a matching name (normalized) in the target Group
  /// 3. If found, uses the target Group's Need ID
  /// 4. If not found, creates a new Need with the same name in the target Group
  ///
  /// This ensures Needs are preserved when moving Things between Groups.
  /// Returns a Future with the reconciled Need IDs.
  Future<Set<String>> _reconcileNeedsForGroupTransfer({
    required Set<String> thingNeeds,
    required String sourceGroupId,
    required String targetGroupId,
  }) async {
    if (thingNeeds.isEmpty) return <String>{};

    // Get source and target Groups
    final GroupFS? sourceGroup = GroupRepository().rawData.firstWhereOrNull((GroupFS g) => g.id == sourceGroupId);
    final GroupFS? targetGroup = GroupRepository().rawData.firstWhereOrNull((GroupFS g) => g.id == targetGroupId);

    if (sourceGroup == null || targetGroup == null) {
      Debug.logWarning("Cannot reconcile needs: source or target group not found");
      return <String>{};
    }

    final Set<String> reconciledNeeds = <String>{};
    final Set<NeedDefinition> needsToAddToTargetGroup = <NeedDefinition>{};

    for (final String needId in thingNeeds) {
      // Find the Need definition in the source Group
      final NeedDefinition? sourceNeed = sourceGroup.getNeedById(needId);
      if (sourceNeed == null) {
        Debug.log("Need $needId not found in source group, dropping during transfer");
        continue;
      }

      // Try to find a matching Need in the target Group by normalized name
      final NeedDefinition? targetNeed = targetGroup.getNeedByName(sourceNeed.name);
      if (targetNeed != null) {
        reconciledNeeds.add(targetNeed.id);
        Debug.log("Need '${sourceNeed.name}' mapped: $needId -> ${targetNeed.id}");
      } else {
        // Create a new Need with the same name for the target Group
        final NeedDefinition newNeed = NeedDefinition(name: sourceNeed.name);
        needsToAddToTargetGroup.add(newNeed);
        reconciledNeeds.add(newNeed.id);
        Debug.log("Need '${sourceNeed.name}' created in target group with new ID: ${newNeed.id}");
      }
    }

    // If new Needs were created, update the target Group
    if (needsToAddToTargetGroup.isNotEmpty) {
      final Set<NeedDefinition> updatedNeeds = <NeedDefinition>{...targetGroup.needs, ...needsToAddToTargetGroup};
      final GroupFS updatedTargetGroup = targetGroup.copyWith(needs: updatedNeeds);
      await GroupRepository().set(objects: <GroupFS>{updatedTargetGroup});
      Debug.logUploaded("Added ${needsToAddToTargetGroup.length} new needs to target group $targetGroupId");
    }

    return reconciledNeeds;
  }

  //#endregion
}
