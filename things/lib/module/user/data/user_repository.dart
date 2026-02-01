import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/data/i_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/schedule/schedule_data.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";

class UserRepository extends iRepository<UserFS> {
  // Static private reference to the instance
  static UserRepository? _instance;

  // Singleton pattern
  factory UserRepository() => _instance ??= UserRepository._initialize();

  // Private constructor
  UserRepository._initialize() : super(repositoryName: "UserRepository", collectionPath: ["users"]);

  @override
  @protected
  CollectionReference<UserFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<UserFS>(
      fromFirestore: (snapshot, _) {
        return UserFSMapper.fromMap({...snapshot.data()!, "id": snapshot.id});
      }, // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

  //#region Fetching

  DocumentReference<UserFS?> fetchFirebaseAuthLoggedUserFromDatabase() {
    if (FirebaseAuth.instance.currentUser == null) {
      Debug.logError("Trying to fetch the logged user in Firebase Auth when no user is logged in.");
    }
    return documentReference([FirebaseAuth.instance.currentUser!.uid]);
  }

  @Deprecated("Use LoggedUserService's userNotifier (ValueNotifier) unless used to initialize a new stream")
  DocumentReference<UserFS?> fetchLoggedUser() {
    if (!LoggedUserService().userIsLogged) {
      Debug.logError("Trying to fetch the logged user when no user is logged in.");
    }
    return _documentOfLoggedUser();
  }

  DocumentReference<UserFS?> _documentOfLoggedUser() {
    if (!LoggedUserService().userIsLogged) {
      Debug.logError("Trying to get the document of the logged user when no user is logged in.");
    }
    return documentReference([LoggedUserService().userNotifier.value!.id!]);
  }

  Future<Set<UserFS>> usersSearchFuture(String searchText) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return {};
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    return await collectionReference()
        .where("displayName", isGreaterThanOrEqualTo: filteredSearchText)
        .where("displayName", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
        .future();
  }

  //#endregion

  //#region Update

  /// Creates the user if it does not exist yet.
  /// If the user already exists, it will not be created again and the existing user will be returned.
  /// If the future is wanted of the created object, do `create().future()`.
  /// If the stream is wanted of the created object, do `create().stream()`.
  Future<UserFS?> create() async {
    Debug.logStart("Creating user in Firestore");

    String userId = FirebaseAuth.instance.currentUser!.uid;

    UserFS? dbUser = await fetchSingle([userId]).future<UserFS>();
    Debug.logWarningIf(dbUser != null, "Trying to recreate user that already exists: $userId");
    if (dbUser == null) {
      await documentReference([userId]).set(UserFS());
      Debug.logUploaded("User created: $userId");
    }

    dbUser ??= await fetchSingle([userId]).future<UserFS>();
    Debug.logWarningIf(dbUser == null, "User was not created: $userId");
    return dbUser;
  }

  /// Full update of objects within the collection of the repository given a list of previous document IDs.
  /// If the future is wanted of the updated/created objects, do `set(...).future()`.
  /// If the stream is wanted of the updated/created objects, do `set(...).stream()`.
  @override
  Future<Query<UserFS>> set({required Set<UserFS> objects, List<String>? parentDocumentIds}) async {
    if (objects.any((user) => user.id != FirebaseAuth.instance.currentUser!.uid)) {
      Debug.logError(
        "Trying to update a user that is not the logged one. Logged user: ${FirebaseAuth.instance.currentUser!.uid} | Unexpected users to update: ${objects.where((user) => user.id != FirebaseAuth.instance.currentUser!.uid).map((user) => user.id).toList().join(", ")}",
      );
      // Avoid continuing with the update
      throw Exception("Trying to update a user that is not the logged one.");
    }

    // Throw error if the user is new, UserRepository "set" method must not be used to create users
    if (objects.any((user) => user.id == null)) {
      Debug.logError('Trying to create a user using the method "set". Use the method "create" instead.');
      // Avoid continuing with the update
      throw Exception("Trying to create a user using the method 'set'.");
    }

    return await super.set(objects: objects, parentDocumentIds: parentDocumentIds);
  }

  /// Updates firestore database user to match the firebase authentication user data.
  /// This does not use a "set" because it is not a full update, it is just to keep the data in sync without overwriting the whole document.
  Future<void> updateDatabaseWithFirebaseAuthUserData() {
    UserFS? databaseUser = LoggedUserService().userNotifier.value;
    User? firebaseUser = FirebaseAuth.instance.currentUser;

    if (databaseUser == null || firebaseUser == null) {
      // Avoid continuing with the update
      return Future.value();
    }

    // Check if there are changes to update
    Map<Object, Object?> changes = {};

    if (databaseUser.displayName != firebaseUser.displayName) {
      changes.addAll({"displayName": firebaseUser.displayName});
    }

    if (databaseUser.email != firebaseUser.email) {
      changes.addAll({"email": firebaseUser.email});
    }

    if (databaseUser.photoURL != firebaseUser.photoURL) {
      changes.addAll({"photoURL": firebaseUser.photoURL});
    }

    if (changes.isNotEmpty) {
      // Update the user in Firestore
      return _documentOfLoggedUser()
          .update(changes)
          .then((_) => Debug.logUploaded("Logged user updated in FS with the local data: ${changes.toString()}"))
          .catchError((error) => Debug.logError("Failed to update logged user in FS with the local data: ${changes.toString()}. Error: $error"));
    }

    return Future.value();
  }

  /// Partially updates the user with the new thing and group, and removes the active thing if it is the same as the new thing (if specified in the method parameter)
  Future<void> updateActiveThing({required ThingFS? newThing, required bool removeActiveThingIfEqualsGivenThing}) {
    UserFS newUser = LoggedUserService().userNotifier.value!;

    String? finalNewThing;
    String? finalNewGroup;

    if (newThing != null) {
      if (newUser.activeThing != newThing.id || !removeActiveThingIfEqualsGivenThing) {
        finalNewThing = newThing.id;
        finalNewGroup = newThing.groupId;
      }
    }

    Map<String, dynamic> userJson = UserFS(activeThing: finalNewThing, activeThingGroup: finalNewGroup, activeThingSetDate: DateTime.now()).toMap();
    return _documentOfLoggedUser()
        .update({
          "activeThing": userJson["activeThing"],
          "activeThingGroup": userJson["activeThingGroup"],
          "activeThingSetDate": userJson["activeThingSetDate"],
        })
        .then((_) => Debug.logUploaded("Active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup'"))
        .catchError(
          (error) => Debug.logError("Failed to update active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup': $error"),
        );
  }

  Future<void> updateSessionDuration({required Duration newSessionDuration}) {
    Map<String, dynamic> userJson = UserFS(sessionDuration: newSessionDuration, sessionStart: DateTime.now()).toMap();
    return _documentOfLoggedUser()
        .update({"sessionDuration": userJson["sessionDuration"], "sessionStart": userJson["sessionStart"]})
        .then((_) => Debug.logUploaded("Session duration of logged user updated to '$newSessionDuration'"))
        .catchError((error) => Debug.logError("Failed to update session duration of logged user to '$newSessionDuration': $error"));
  }

  Future<void> updateCalendar({required ScheduleData? newCalendar}) {
    Map<String, dynamic> thingJson = UserFS(calendarStartDate: newCalendar?.start, calendarWeeklySchedule: newCalendar?.weeklySchedule).toMap();
    return _documentOfLoggedUser()
        .update({"calendarStartDate": thingJson["calendarStartDate"], "calendarWeeklySchedule": thingJson["calendarWeeklySchedule"]})
        .then(
          (_) => Debug.logUploaded(
            "Updated thing to have a calendar of 'Start: ${thingJson["calendarStartDate"]},\n Weekly Schedule: ${thingJson["calendarWeeklySchedule"]}'",
          ),
        )
        .catchError(
          (error) => Debug.logError(
            "Failed to update thing to have a calendar of '${thingJson["calendarStartDate"]},\n ${thingJson["calendarWeeklySchedule"]}'",
          ),
        );
  }

  Future<void> updateGroupPreference({required String groupId, required bool isPreferred}) {
    Set<String> avoidedGroupsIds = {...(LoggedUserService().userNotifier.value?.avoidedGroups ?? [])};
    if (isPreferred) {
      avoidedGroupsIds.removeWhere((id) => id == groupId);
    } else {
      avoidedGroupsIds.add(groupId);
    }
    return updateAvoidedGroups(avoidedGroupsIds: avoidedGroupsIds);
  }

  /// Updates the avoided groups for the logged user with the given set.
  /// Groups in [avoidedGroupsIds] will be marked as avoided.
  Future<void> updateAvoidedGroups({required Set<String> avoidedGroupsIds}) {
    Map<String, dynamic> userJson = UserFS(avoidedGroups: avoidedGroupsIds).toMap();
    return _documentOfLoggedUser()
        .update({"avoidedGroups": userJson["avoidedGroups"]})
        .then((_) => Debug.logUploaded("Avoided groups of logged user updated to '$avoidedGroupsIds'"))
        .catchError((error) => Debug.logError("Failed to update avoided groups of logged user updated to '$avoidedGroupsIds': $error"));
  }

  /// Updates whether a specific Need is covered for a specific Group.
  ///
  /// If [isCovered] is true, the Need will be removed from the unmet list (covered by default).
  /// If [isCovered] is false, the Need will be added to the unmet list.
  Future<void> updateCoveredNeed({required String groupId, required String needId, required bool isCovered}) {
    Map<String, Set<String>> currentUnmetNeeds = Map<String, Set<String>>.from(LoggedUserService().userNotifier.value?.unmetNeeds ?? {});

    Set<String> groupUnmetNeeds = Set<String>.from(currentUnmetNeeds[groupId] ?? {});

    if (isCovered) {
      groupUnmetNeeds.remove(needId);
    } else {
      groupUnmetNeeds.add(needId);
    }

    // Update the map with the new set, or remove the entry if it's empty
    if (groupUnmetNeeds.isEmpty) {
      currentUnmetNeeds.remove(groupId);
    } else {
      currentUnmetNeeds[groupId] = groupUnmetNeeds;
    }

    return updateUnmetNeeds(newUnmetNeeds: currentUnmetNeeds);
  }

  /// Updates the unmet Needs for a specific Group, replacing all unmet Needs for that Group.
  Future<void> updateUnmetNeedsForGroup({required String groupId, required Set<String> unmetNeedIds}) {
    Map<String, Set<String>> currentUnmetNeeds = Map<String, Set<String>>.from(LoggedUserService().userNotifier.value?.unmetNeeds ?? {});

    if (unmetNeedIds.isEmpty) {
      currentUnmetNeeds.remove(groupId);
    } else {
      currentUnmetNeeds[groupId] = unmetNeedIds;
    }

    return updateUnmetNeeds(newUnmetNeeds: currentUnmetNeeds);
  }

  /// Updates the complete unmet Needs map for the logged user.
  Future<void> updateUnmetNeeds({required Map<String, Set<String>> newUnmetNeeds}) {
    Map<String, dynamic> userJson = UserFS(unmetNeeds: newUnmetNeeds).toMap();
    return _documentOfLoggedUser()
        .update({"unmetGroupNeeds": userJson["unmetGroupNeeds"]})
        .then((_) => Debug.logUploaded("Unmet needs of logged user updated to '$newUnmetNeeds'"))
        .catchError((error) => Debug.logError("Failed to update unmet needs of logged user updated to '$newUnmetNeeds': $error"));
  }

  /// Updates the group avoidance type for the logged user.
  Future<void> updateGroupAvoidanceType({required GroupAvoidanceType newAvoidanceType}) {
    Map<String, dynamic> userJson = UserFS(groupAvoidanceType: newAvoidanceType).toMap();
    return _documentOfLoggedUser()
        .update({"groupAvoidanceType": userJson["groupAvoidanceType"]})
        .then((_) => Debug.logUploaded("Group avoidance type of logged user updated to '$newAvoidanceType'"))
        .catchError((error) => Debug.logError("Failed to update group avoidance type of logged user to '$newAvoidanceType': $error"));
  }

  /// Updates the minimum importance required for the logged user.
  /// Things with importance below this value will be filtered out by the prioritization algorithm.
  Future<void> updateMinimumImportanceRequired({required double newMinimumImportance}) {
    Map<String, dynamic> userJson = UserFS(minimumImportanceRequired: newMinimumImportance).toMap();
    return _documentOfLoggedUser()
        .update({"minimumImportanceRequired": userJson["minimumImportanceRequired"]})
        .then((_) => Debug.logUploaded("Minimum importance required of logged user updated to '$newMinimumImportance'"))
        .catchError((error) => Debug.logError("Failed to update minimum importance required of logged user to '$newMinimumImportance': $error"));
  }

  //#endregion
}
