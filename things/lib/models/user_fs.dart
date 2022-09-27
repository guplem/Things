import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/models/thing_fs.dart';

// REQUIRED PARTS (rename each line)
part 'user_fs.freezed.dart';

part 'user_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS({
    String? id,
    String? name,
    String? activeThing,
    required String selectedGroup,
  }) = _UserFS;

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  static CollectionReference<UserFS> collection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson({...snapshot.data()!, "id": snapshot.id}),
        toFirestore: (dataObj, _) {
          Map<String, dynamic> json = dataObj.toJson();
          json.remove("id");
          return json;
        },
      );

  static Stream<DocumentSnapshot<UserFS>> getStreamLoggedUserDocument() {
    return collection.doc(FirebaseAuth.instance.currentUser!.uid).snapshots();
  }

  static Future<void> updateLoggedUser(UserFS userFS) {
    return collection
        .doc(FirebaseAuth.instance.currentUser!.uid) // This ensures that the modification is done to the logged user
        .set(userFS)
        .then((value) => print("Logged user (${FirebaseAuth.instance.currentUser!.uid}) updated."))
        .catchError((error) => print("Failed to update logged user (${FirebaseAuth.instance.currentUser!.uid}). ERROR: $error"));
  }

  static trySetOrSwitchSelectedThingOnLoggedUser({required originalUser, required ThingFS thing}) {
    UserFS newUser;
    if (originalUser.activeThing == thing.id) {
      newUser = originalUser.copyWith(activeThing: null);
    } else {
      newUser = originalUser.copyWith(activeThing: thing.id);
    }
    updateLoggedUser(newUser);
  }

// TODO: Default values of user's fields

}
