import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/models/thing_fs.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

// MANDATORY PARTS (rename each line for each model)
part 'user_fs.freezed.dart';

part 'user_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS({
    String? id,
    String? selectedGroup,
    String? activeThing, // ID of the active thing
    String? activeThingGroup, // ID of the group of the active thing
    String? displayName,
    String? email,
    String? photoURL,
    @Default(3) int materialVersion,
    @Default(true) bool useLightMode,
    @Default(0xFF009688) /*teal*/ int colorSelected,
  }) = _UserFS;

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  static final CollectionReference<UserFS> _collection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  static Stream<DocumentSnapshot<UserFS>> getStreamLoggedUser() {
    return _collection.doc(FirebaseAuth.instance.currentUser!.uid).snapshots();
  }

  static Future<List<UserFS>> getUsers(List<String> userIDs) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE: getStreamThings
    List<String> sublist = userIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? userIDs.sublist(0, 10) : userIDs;
    var querySnapshot = await _collection.where(FieldPath.documentId, whereIn: sublist).get();
    List<UserFS> allData = querySnapshot.docs.map((doc) => doc.data() as UserFS).toList();
    return allData;
  }

  static Future<UserFS> saveLoggedUser(UserFS userFS) async {
    await _collection
        .doc(FirebaseAuth.instance.currentUser!.uid) // This ensures that the modification is done to the logged user
        .set(userFS)
        .then((value) => print("User set: ${userFS.toJson()}"))
        .catchError((error) => print("Failed to update logged user (${FirebaseAuth.instance.currentUser!.uid}). ERROR: $error"));
    return userFS.copyWith(id: FirebaseAuth.instance.currentUser!.uid);
  }

  //newThing = null || newThing = loggedUser.activeThing --> activeThing = null. Otherwise: activeThing = newThing
  static void trySetRemoveOrSwitchSelectedThingOnLoggedUser({required context, required ThingFS? newThing}) {
    UserFS newUser = Provider.of<LoggedUserProvider>(context, listen: false).user;
    if (newThing == null || newUser.activeThing == newThing.id) {
      newUser = newUser.copyWith(activeThing: null, activeThingGroup: null);
    } else {
      newUser = newUser.copyWith(activeThing: newThing.id, activeThingGroup: newThing.groupId);
    }
    saveLoggedUser(newUser);
  }

  static Future<UserFS> saveUpdatedLoggedUserAuthDataToFS(context) async {
    UserFS loggedUser = Provider.of<LoggedUserProvider>(context, listen: false).user;
    // if anything has changed, update the logged user
    if (loggedUser.displayName != FirebaseAuth.instance.currentUser!.displayName ||
        loggedUser.email != FirebaseAuth.instance.currentUser!.email ||
        loggedUser.photoURL != FirebaseAuth.instance.currentUser!.photoURL) {
      loggedUser = loggedUser.copyWith(
        displayName: FirebaseAuth.instance.currentUser!.displayName,
        email: FirebaseAuth.instance.currentUser!.email,
        photoURL: FirebaseAuth.instance.currentUser!.photoURL,
      );
      return await saveLoggedUser(loggedUser);
    }
    return loggedUser;
  }

  static Future<List<UserFS>> searchUsersWith(String searchText) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    var querySnapshot = await _collection.where("displayName", isGreaterThanOrEqualTo: filteredSearchText).where("displayName", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").get();
    List<UserFS> allData = querySnapshot.docs.map((doc) => doc.data() as UserFS).toList();
    return allData;
  }
}
