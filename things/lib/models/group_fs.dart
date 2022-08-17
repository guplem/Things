import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
// REQUIRED PARTS (rename each line)
part 'group_fs.freezed.dart';
part 'group_fs.g.dart';
// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build

// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class GroupFS with _$GroupFS {
  const factory GroupFS({
    required String name,
    required List<String> members,
  }) = _GroupFS;

  factory GroupFS.fromJson(Map<String, Object?> json) => _$GroupFSFromJson(json);

  static Stream<QuerySnapshot<GroupFS>> getStreamGroupsOfLoggedUser() {
    return FirebaseFirestore.instance
        .collection('groups')
        .where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid)
        .withConverter<GroupFS>(
          fromFirestore: (snapshot, _) => GroupFS.fromJson(snapshot.data()!),
          toFirestore: (dataObj, _) => dataObj.toJson(),
        )
        .snapshots();
  }

}
