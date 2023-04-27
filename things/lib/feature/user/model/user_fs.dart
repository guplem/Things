import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/extensions/document_reference.dart';
import 'package:things/utils/extensions/query.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/internet_connectivity_provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
// MANDATORY PARTS (rename each line for each model)
part 'user_fs.freezed.dart';
part 'user_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS(
      {String? id,
      String? selectedGroup,
      String? activeThing, // ID of the active thing
      String? activeThingGroup, // ID of the group of the active thing
      String? displayName,
      String? email,
      String? photoURL,
      @Default(3) int materialVersion,
      @Default(true) bool useLightMode,
      @Default(0xFF009688) /*teal*/ int colorSelected,
      DateTime? sessionStart, // UTC
      Duration? sessionDuration}) = _UserFS;

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  static final CollectionReference<UserFS> _collection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  static Future<UserFS> saveLoggedUser(UserFS userFS, {required BuildContext context}) async {
    await FlutterShortcuts.awaitIf(Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected, () {
      _collection
          .doc(FirebaseAuth.instance.currentUser!.uid) // This ensures that the modification is done to the logged user
          .set(userFS)
          .then((value) => Debug.logSuccessUpload("User set: ${userFS.toJson()}"))
          .catchError((error) => Debug.logError("Failed to update logged user (${FirebaseAuth.instance.currentUser!.uid}). ERROR: $error"));
    });
    return userFS.copyWith(id: FirebaseAuth.instance.currentUser!.uid);
  }

  static Future<UserFS> saveUpdatedLoggedUserAuthDataToFS(context) async {
    UserFS loggedUser = Provider.of<LoggedUserProvider>(context, listen: false).user;
    // if anything has changed, update the logged user //TODO: check if this is necessary, maybe loggedUser != FirebaseAuth.instance.currentUser might be enough
    if (loggedUser.displayName != FirebaseAuth.instance.currentUser!.displayName ||
        loggedUser.email != FirebaseAuth.instance.currentUser!.email ||
        loggedUser.photoURL != FirebaseAuth.instance.currentUser!.photoURL) {
      loggedUser = loggedUser.copyWith(
        displayName: FirebaseAuth.instance.currentUser!.displayName,
        email: FirebaseAuth.instance.currentUser!.email,
        photoURL: FirebaseAuth.instance.currentUser!.photoURL,
      );
      return await saveLoggedUser(loggedUser, context: context);
    }
    return loggedUser;
  }

  //TODO: Add method "deleteLoggedUser" to delete the logged user from the database. Do it when the user deletes the account using the "ProfileScreen" in the "SettingsPage" widget.

  static DocumentReference<UserFS> _loggedUserDocReference() => _collection.doc(FirebaseAuth.instance.currentUser!.uid);

  static Stream<DocumentSnapshot<UserFS>> loggedUserStream() => _loggedUserDocReference().stream();

  static Future<DocumentSnapshot<UserFS>> loggedUserFuture() async => await _loggedUserDocReference().future();

  static Future<List<UserFS>> usersFuture({required List<String> userIDs}) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE: getStreamThings
    List<String> sublist = userIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? userIDs.sublist(0, 10) : userIDs;
    return await _collection.where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<List<UserFS>> usersSearchFuture(String searchText) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429 // TODO: Use proper full text search
    return await _collection.where("displayName", isGreaterThanOrEqualTo: filteredSearchText).where("displayName", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").future();
  }

  //newThing = null || newThing = loggedUser.activeThing --> activeThing = null. Otherwise: activeThing = newThing
  static void trySetRemoveOrSwitchSelectedThingOnLoggedUser({required context, required ThingFS? newThing}) {
    UserFS newUser = Provider.of<LoggedUserProvider>(context, listen: false).user;
    if (newThing == null || newUser.activeThing == newThing.id) {
      newUser = newUser.copyWith(activeThing: null, activeThingGroup: null);
    } else {
      newUser = newUser.copyWith(activeThing: newThing.id, activeThingGroup: newThing.groupId);
    }
    saveLoggedUser(newUser, context: context);
  }

  static void removeActiveThingLoggedUser({required context}) {
    UserFS user = Provider.of<LoggedUserProvider>(context, listen: false).user;
    saveLoggedUser(user.copyWith(activeThing: null, activeThingGroup: null), context: context);
  }

  static Future<List<UserFS>> membersOfGroupFuture({required String groupId}) async {
    return await usersFuture(userIDs: (await GroupFS.groupFuture(groupId: groupId)).data()!.members);
  }

  static void setLoggedUserDuration({required Duration newSessionDuration, context}) {
    UserFS newUser = Provider.of<LoggedUserProvider>(context, listen: false).user;
    newUser = newUser.copyWith(
      sessionDuration: newSessionDuration,
      sessionStart: DateTime.now().toUtc(),
    );
    saveLoggedUser(newUser, context: context);
  }

  static Duration getRemainingSessionTime({required UserFS user}) {
    if (user.sessionDuration == null) return Duration.zero;
    Duration remainingSessionTime = user.sessionDuration! - DateTime.now().difference(user.sessionStart!);
    return remainingSessionTime.isNegative ? Duration.zero : remainingSessionTime;
  }
}
