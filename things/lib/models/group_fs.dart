import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/poy/extensions/document_reference_extensions.dart';
import 'package:things/poy/extensions/query_extensions.dart';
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

  static CollectionReference<GroupFS> collection = FirebaseFirestore.instance.collection('groups').withConverter<GroupFS>(
        fromFirestore: (snapshot, _) => GroupFS.fromJson({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          // json.remove("members"); json.addAll({"members": dataObj.members.map((e) => e.toJson()).toList()}); // Removed because in method "getStreamGroupsOfLoggedUser" I couldn't figure out how to search within a property in an json inside an array
          json.remove("id"); // Because ID is not stored as a property in the database
          return json;
        },
      );

  // TODO: Copy this structure (a query used by getStream and get(Future) methods) to all the other models (and other methods of this model)
  static Query<GroupFS> _groupsOfLoggedUserQuery() => collection.where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid);
  static Stream<QuerySnapshot<GroupFS>> groupsOfLoggedUserStream() => _groupsOfLoggedUserQuery().stream();
  static Future<List<GroupFS>> groupsOfLoggedUserFuture() async => await _groupsOfLoggedUserQuery().future();


  static DocumentReference<GroupFS> _groupQuery({required String groupId}) => collection.doc(groupId);
  static Stream<DocumentSnapshot<GroupFS>> groupStream({required String groupId}) => _groupQuery(groupId: groupId).stream();
  static Future<DocumentSnapshot<GroupFS>> groupFuture({required String groupId}) => _groupQuery(groupId: groupId).future();

  static Future<GroupFS> save({required GroupFS group}) async {
    GroupFS? retVal;
    if (group.id == null) {
      // If it is a new group
      await collection.add(group).catchError((error) => print("Failed to add group: $error")).then((value) async {
        await value.get().then((value) => retVal = value.data());
        print("Group Added: ${retVal?.toJson()}");
      });
    } else {
      // If it is an already existing group
      await collection.doc(group.id).set(group).catchError((error) => print("Failed to set group: $error")).then((_) {
        retVal = group;
        print("Group Set: ${retVal?.toJson()}");
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save group");
    }
    return retVal!;
  }

  static Future<void> delete({required GroupFS group}) async {
    await collection.doc(group.id).delete().catchError((error) => print("Failed to delete group: $error"));
    print("Group deleted: ${group.toJson()}");
  }
}
