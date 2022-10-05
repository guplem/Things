import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/models/user_fs.dart';

// REQUIRED PARTS (rename each line)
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
    required List<String> members,
  }) = _GroupFS;
  //TODO: Defaults should be done using @Default, not a separated class

  factory GroupFS.fromJson(Map<String, Object?> json) => _$GroupFSFromJson(json);

  static CollectionReference<GroupFS> collection = FirebaseFirestore.instance.collection('groups').withConverter<GroupFS>(
        fromFirestore: (snapshot, _) => GroupFS.fromJson({...snapshot.data()!, "id": snapshot.id}),
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id");
          return json;
        },
      );

  static Stream<QuerySnapshot<GroupFS>> getStreamGroupsOfLoggedUser() {
    return collection.where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid).snapshots();
  }

  static Stream<DocumentSnapshot<GroupFS>> getStreamOfGroup({required String groupId}) {
    return collection.doc(groupId).snapshots();
  }

  static Future<GroupFS> save({required GroupFS group}) async {
    GroupFS? retVal;
    if (group.id == null) {
      // If it is a new group
      await collection.add(group).catchError((error) => print("Failed to add group: $error")).then( (value) async {
        print("Group Added. ID: ${value.id}");
        await value.get().then((value) => retVal = value.data());
      });
    } else {
      // If it is an already existing group
      await collection.doc(group.id).set(group).catchError((error) => print("Failed to set group: $error")).then( (_) {
        print("Group Set. ID: ${group.id}");
        retVal = group;
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save group");
    }
    return retVal!;
  }

  static delete({required GroupFS group}) async {
    await collection.doc(group.id).delete().catchError((error) => print("Failed to delete group: $error"));
    print("Group deleted. ID: ${group.id}");
  }

}

class groupDefaults {
  static const String name = '';
  static const String description = '';

  static getIdOrDefault(group) => group.id ?? null;

  static getNameOrDefault(group) => group.name ?? groupDefaults.name;

  static getDescriptionOrDefault(group) => group.description ?? groupDefaults.description;

  static getDefaultGroup({members}) {
    return GroupFS(
      name: groupDefaults.name,
      description: groupDefaults.description,
      members: members,
    );
  }
}
