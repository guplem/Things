import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "user_fs.freezed.dart";

part "user_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS({
    String? id,
    String? activeThing, // ID of the active thing
    String? activeThingGroup, // ID of the group of the active thing
    String? displayName,
    String? email,
    String? photoURL,
    @Default(3) int materialVersion,
    bool? useLightMode, // If null, it means "system"
    @Default(0xFF009688) /*teal*/ int colorSelected,
    DateTime? sessionStart,
    DateTime? activeThingSetDate,
    Duration? sessionDuration,
    @Default({}) Set<String> avoidedGroups,
    WeeklySchedule? calendarWeeklySchedule,
    DateTime? calendarStartDate,
    @Default(7) int daysUntilAutomaticDeletionOfFinalizedThings,
    @Default(30) int daysUntilPermanentDeletionOfDeletedThings,
  }) = _UserFS;

  //#region Definition

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const UserFS._();

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  static final CollectionReference<UserFS> _collection = FirebaseFirestore.instance.collection("users").withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
          return json;
        },
      );

  static DocumentReference<UserFS> _loggedUserDocReference() => _collection.doc(FirebaseAuth.instance.currentUser!.uid);

  ThingRef? get activeThingRef => activeThing != null && activeThingGroup != null ? ThingRef(thingId: activeThing!, groupId: activeThingGroup!) : null;

  //#endregion

  //#region Update
  // The only updatable user must be the logged one.

  static void overrideData(UserFS userFS) {
    if (FirebaseAuth.instance.currentUser!.uid != userFS.id) {
      Debug.logError("Trying to update a user that is not the logged one. Logged user: ${FirebaseAuth.instance.currentUser!.uid} | User to update: ${userFS.id}");
      return;
    }

    _collection
        .doc(FirebaseAuth.instance.currentUser!.uid) // This ensures that the modification is done to the logged user
        .set(userFS)
        .then((_) => Debug.logSuccessUpload("User updated (set): ${userFS.toJson()}"))
        .catchError((error) => Debug.logError("Failed to update (set) logged user '${FirebaseAuth.instance.currentUser!.uid}'. ERROR: $error"));
  }

  /// Applies the changes done to the user in the local AuthUI of firebase to the firestore database
  static void saveLocalFirebaseAuthUserToDatabase() {
    UserFS loggedUser = LoggedUserProvider.instance.user;

    Map<Object, Object?> changes = {};

    if (loggedUser.displayName != FirebaseAuth.instance.currentUser!.displayName) {
      changes.addAll({"displayName": FirebaseAuth.instance.currentUser!.displayName});
    }

    if (loggedUser.email != FirebaseAuth.instance.currentUser!.email) {
      changes.addAll({"email": FirebaseAuth.instance.currentUser!.email});
    }

    if (loggedUser.photoURL != FirebaseAuth.instance.currentUser!.photoURL) {
      changes.addAll({"photoURL": FirebaseAuth.instance.currentUser!.photoURL});
    }

    if (changes.isNotEmpty) {
      _loggedUserDocReference().update(changes).then((_) => Debug.logSuccessUpload("Logged user updated in FS with the local data: ${changes.toString()}")).catchError((error) => Debug.logError("Failed to update logged user in FS with the local data: ${changes.toString()}. Error: $error"));
    }
  }

  static void updateActiveThing({required ThingFS? newThing, required bool removeActiveThingIfEqualsGivenThing}) {
    UserFS newUser = LoggedUserProvider.instance.user;

    String? finalNewThing;
    String? finalNewGroup;

    if (newThing != null) {
      if (newUser.activeThing != newThing.id || !removeActiveThingIfEqualsGivenThing) {
        finalNewThing = newThing.id;
        finalNewGroup = newThing.groupId;
      }
    }

    Map<String, dynamic> userJson = UserFS(activeThing: finalNewThing, activeThingGroup: finalNewGroup, activeThingSetDate: DateTime.now()).toJson();
    _loggedUserDocReference()
        .update({
          "activeThing": userJson["activeThing"],
          "activeThingGroup": userJson["activeThingGroup"],
          "activeThingSetDate": userJson["activeThingSetDate"],
        })
        .then((_) => Debug.logSuccessUpload("Active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup'"))
        .catchError((error) => Debug.logError("Failed to update active thing of logged user updated to '$finalNewThing' of group '$finalNewGroup': $error"));
  }

  static void updateSessionDuration({required Duration newSessionDuration}) {
    Map<String, dynamic> userJson = UserFS(sessionDuration: newSessionDuration, sessionStart: DateTime.now()).toJson();
    _loggedUserDocReference()
        .update({
          "sessionDuration": userJson["sessionDuration"],
          "sessionStart": userJson["sessionStart"],
        })
        .then((_) => Debug.logSuccessUpload("Session duration of logged user updated to '$newSessionDuration'"))
        .catchError((error) => Debug.logError("Failed to update session duration of logged user to '$newSessionDuration': $error"));
  }

  static void updateCalendar({required ScheduleData? newCalendar}) {
    Map<String, dynamic> thingJson = UserFS(calendarStartDate: newCalendar?.start, calendarWeeklySchedule: newCalendar?.weeklySchedule).toJson();
    _loggedUserDocReference()
        .update({
          "calendarStartDate": thingJson["calendarStartDate"],
          "calendarWeeklySchedule": thingJson["calendarWeeklySchedule"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a calendar of 'Start: ${thingJson["calendarStartDate"]},\n Weekly Schedule: ${thingJson["calendarWeeklySchedule"]}'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a calendar of '${thingJson["calendarStartDate"]},\n ${thingJson["calendarWeeklySchedule"]}'"));
  }

  static void setGroupPreference({required String groupId, required bool isPreferred}) {
    Set<String> avoidedGroupsIds = LoggedUserProvider.instance.avoidedGroupsIds;
    if (isPreferred) {
      avoidedGroupsIds.removeWhere((id) => id == groupId);
    } else {
      avoidedGroupsIds.add(groupId);
    }
    Map<String, dynamic> userJson = UserFS(avoidedGroups: avoidedGroupsIds).toJson();
    _loggedUserDocReference()
        .update({
          "avoidedGroups": userJson["avoidedGroups"],
        })
        .then((_) => Debug.logSuccessUpload("Avoided groups of logged user updated to '$avoidedGroupsIds'"))
        .catchError((error) => Debug.logError("Failed to update avoided groups of logged user updated to '$avoidedGroupsIds': $error"));
  }

  static void create() {
    String userId = FirebaseAuth.instance.currentUser!.uid;
    _collection.doc(userId).future<UserFS>().then((UserFS? value) {
      Debug.logWarning(value != null, "Trying to recreate user that already exists: $userId");
      if (value == null) {
        _collection.doc(userId).set(const UserFS());
        Debug.logSuccessUpload("User created: $userId");
      }
    });
  }

  //#endregion

  //#region Fetching

  /// Try ti use LoggedUserProvider instead
  static Stream<UserFS?> loggedUserStream() => _loggedUserDocReference().stream();

  // Should not be used, use LoggedUserProvider instead
  // static Future<UserFS?> loggedUserFuture() async {
  //   return (await _loggedUserDocReference().future()).data();
  // }

  static Future<Set<UserFS>> usersFuture({required Set<String> userIDs}) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE: getStreamThings
    Set<String> sublist = userIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? userIDs.skip(0).take(10).toSet() : userIDs;
    return await _collection.where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<Set<UserFS>> usersSearchFuture(String searchText) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return {};
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    return await _collection.where("displayName", isGreaterThanOrEqualTo: filteredSearchText).where("displayName", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").future();
  }

  static Future<Set<UserFS>> membersOfGroupFuture({required String groupId}) async {
    return await usersFuture(userIDs: (await GroupFS.groupFuture(groupId: groupId))!.members);
  }

  Duration remainingAvailableTime({DateTime? date}) {
    date ??= DateTime.now();

    Duration remainingSessionTime = _getRemainingSessionTime(user: this, date: date);
    Duration remainingCalendarTime = _getRemainingCalendarTime(user: this, date: date);

    if (remainingSessionTime > remainingCalendarTime) {
      return remainingSessionTime;
    } else {
      return remainingCalendarTime;
    }
  }

  static Duration _getRemainingSessionTime({required UserFS user, required DateTime date}) {
    if (user.sessionDuration == null || user.sessionStart == null) return Duration.zero;
    Duration elapsedTime = date.difference(user.sessionStart!); // 10:00 - 7:00 = 3:00
    if (elapsedTime.isNegative) return Duration.zero;
    Duration remainingSessionTime = user.sessionDuration! - elapsedTime;
    return remainingSessionTime.isNegative ? Duration.zero : remainingSessionTime;
  }

  Duration _getRemainingCalendarTime({required UserFS user, required DateTime date}) {
    if (user.calendarWeeklySchedule?.isDateIncluded(date) ?? false) {
      return date.difference(calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: date));
    }
    return Duration.zero;
  }

//#endregion
}
