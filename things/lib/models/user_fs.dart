import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

// REQUIRED PARTS (rename each line)
part 'user_fs.freezed.dart';

part 'user_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS({
    required String selectedGroup,
  }) = _UserFS;

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  static CollectionReference collection = FirebaseFirestore.instance.collection('users');

  static Stream<DocumentSnapshot<UserFS>> getStreamLoggedUserDocument() {
    return collection
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .withConverter<UserFS>(
          fromFirestore: (snapshot, _) => UserFS.fromJson({...snapshot.data()!, "id": snapshot.id}),
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id");
            return json;
          },
        )
        .snapshots();
  }

  static Future<void> updateLoggedUser(Map<String, dynamic> options) {
    return collection
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .set(options) // TODO: Change from simply the ID to s "json" with the Id and, at least, the name (basic information)
        .then((value) => print("Logged user (${FirebaseAuth.instance.currentUser!.uid}) updated."))
        .catchError((error) => print("Failed to update logged user (${FirebaseAuth.instance.currentUser!.uid}). ERROR: $error"));
  }
}
