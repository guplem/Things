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

  static Stream<DocumentSnapshot<UserFS>> getStreamLoggedUserDocument() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .withConverter<UserFS>(
      fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
      toFirestore: (dataObj, _) => dataObj.toJson(),
    )
        .snapshots();
  }

}
