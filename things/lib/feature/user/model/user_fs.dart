import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:things/feature/group/model/group_fs.dart";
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

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  //#region Definition

  const factory UserFS(
      {String? id,
      String? selectedGroup,
      String? activeThing, // ID of the active thing
      String? activeThingGroup, // ID of the group of the active thing
      String? displayName,
      String? email,
      String? photoURL,
      @Default(3) int materialVersion,
      bool? useLightMode, // If null, it means "system"
      @Default(0xFF009688) /*teal*/ int colorSelected,
      DateTime? sessionStart,
      Duration? sessionDuration}) = _UserFS;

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
  static void saveLocalUpdatesOfLoggedUser() {
    UserFS loggedUser = LoggedUserProvider.instance.user;

    //TODO: Instead of overriding all data, apply only the changes that are necessary

    // if anything has changed, update the logged user
    if (loggedUser.displayName != FirebaseAuth.instance.currentUser!.displayName ||
        loggedUser.email != FirebaseAuth.instance.currentUser!.email ||
        loggedUser.photoURL != FirebaseAuth.instance.currentUser!.photoURL) {
      loggedUser = loggedUser.copyWith(
        displayName: FirebaseAuth.instance.currentUser!.displayName,
        email: FirebaseAuth.instance.currentUser!.email,
        photoURL: FirebaseAuth.instance.currentUser!.photoURL,
      );
      overrideData(loggedUser);
    }
  }

  //TODO: Add method "deleteLoggedUser" to delete the logged user from the database. Do it when the user deletes the account using the "ProfileScreen" in the "SettingsPage" widget.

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

    Map<String, dynamic> userJson = UserFS(activeThing: finalNewThing, activeThingGroup: finalNewGroup).toJson();
    _loggedUserDocReference()
        .update({
          "activeThing": userJson["activeThing"],
          "activeThingGroup": userJson["activeThingGroup"],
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

  static void updateSelectedGroup({required String newSelectedGroupId}) {
    Map<String, dynamic> userJson = UserFS(selectedGroup: newSelectedGroupId).toJson();
    _loggedUserDocReference()
        .update({
          "selectedGroup": userJson["selectedGroup"],
        })
        .then((_) => Debug.logSuccessUpload("Group selected of logged user updated to '$newSelectedGroupId'"))
        .catchError((error) => Debug.logError("Failed to update group selected of logged user to '$newSelectedGroupId': $error"));
  }

  static void create({required String userId}) {
    if (userId != FirebaseAuth.instance.currentUser!.uid) {
      Debug.logError("Trying to create a user that is not the logged one. Logged user: ${FirebaseAuth.instance.currentUser!.uid} | User to create: $userId");
      return;
    }
    _collection.doc(userId).set(const UserFS(selectedGroup: ""));
    Debug.logSuccessUpload("User created: $userId");
  }

  //#endregion

  //#region Fetching

  static ThingReference? activeThingReference(UserFS? user) {
    if (user == null || user.activeThing == null || user.activeThingGroup == null) return null;
    return ThingReference(thingId: user.activeThing!, groupId: user.activeThingGroup!);
  }

  static Stream<DocumentSnapshot<UserFS>> loggedUserStream() => _loggedUserDocReference().stream();

  static Future<DocumentSnapshot<UserFS>> loggedUserFuture() async => await _loggedUserDocReference().future();

  static Future<List<UserFS>> usersFuture({required Set<String> userIDs}) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE: getStreamThings
    Set<String> sublist = userIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? userIDs.skip(0).take(10).toSet() : userIDs;
    return await _collection.where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<List<UserFS>> usersSearchFuture(String searchText) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429 // TODO: Use proper full text search
    return await _collection.where("displayName", isGreaterThanOrEqualTo: filteredSearchText).where("displayName", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").future();
  }

  static Future<List<UserFS>> membersOfGroupFuture({required String groupId}) async {
    return await usersFuture(userIDs: (await GroupFS.groupFuture(groupId: groupId)).data()!.members);
  }

  static Duration getRemainingSessionTime({required UserFS user}) {
    if (user.sessionDuration == null) return Duration.zero;
    Duration remainingSessionTime = user.sessionDuration! - DateTime.now().difference(user.sessionStart!);
    return remainingSessionTime.isNegative ? Duration.zero : remainingSessionTime;
  }

//#endregion
}
