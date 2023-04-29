import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/extensions/document_reference.dart';
import 'package:things/utils/extensions/query.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/internet_connectivity_provider.dart';

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
// MANDATORY PARTS (rename each line for each model)
part 'group_fs.freezed.dart';
part 'group_fs.g.dart';


// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class GroupFS with _$GroupFS {
  const factory GroupFS({
    String? id,
    String? name,
    String? description,
    // required List<UserProfileBasicData> members,
    required List<String> members,
  }) = _GroupFS;

  factory GroupFS.fromJson(Map<String, Object?> json) => _$GroupFSFromJson(json);

  static final CollectionReference<GroupFS> _collection = FirebaseFirestore.instance.collection('groups').withConverter<GroupFS>(
        fromFirestore: (snapshot, _) => GroupFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  static Future<GroupFS?> save({required GroupFS group, required BuildContext context}) async {
    final bool isConnected = Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected;
    GroupFS? retVal = group.id == null ? null : group;
    if (group.id == null) {
      // If it is a new group
      await FlutterShortcuts.awaitIf(isConnected, () {
        _collection.add(group).catchError((error) => Debug.logError("Failed to add group: $error")).then((value) async {
          await value.get().then((value) => retVal = value.data());
          Debug.logSuccessUpload("Group Added: ${retVal?.toJson()}");
        });
      });
    } else {
      // If it is an already existing group
      await FlutterShortcuts.awaitIf(isConnected, () {
        _collection.doc(group.id).set(group).catchError((error) => Debug.logError("Failed to set group: $error")).then((_) {
          retVal = group;
          Debug.logSuccessUpload("Group Set: ${retVal?.toJson()}");
        });
      });
    }
    // if (retVal == null) {
    //   throw Exception("Failed to save group");
    // }
    return retVal;
  }

  static delete({required GroupFS group}) {
    _collection.doc(group.id).delete().catchError((error) => Debug.logError("Failed to delete group: $error"));
    Debug.logSuccessUpload("Sent command to delete group: ${group.toJson()}");
  }

  static Query<GroupFS> _groupsOfUserQuery({String? userId}) => _collection.where('members', arrayContains: userId ?? FirebaseAuth.instance.currentUser?.uid ?? "userNotSignedIn");

  static Stream<QuerySnapshot<GroupFS>> groupsOfUserStream({String? userId}) => _groupsOfUserQuery(userId: userId).stream();

  static Future<List<GroupFS>> groupsOfUserFuture({String? userId}) async => await _groupsOfUserQuery(userId: userId).future();

  static DocumentReference<GroupFS> _groupDocReference({required String groupId}) => _collection.doc(groupId);

  static Stream<DocumentSnapshot<GroupFS>> groupStream({required String groupId}) => _groupDocReference(groupId: groupId).stream();

  static Future<DocumentSnapshot<GroupFS>> groupFuture({required String groupId}) => _groupDocReference(groupId: groupId).future();

  static void updateMembers({required String groupId, required List<UserFS> newMembers}) {
    _groupDocReference(groupId: groupId).update({"members": newMembers.map((e) => e.id).toList()});
  }
}
