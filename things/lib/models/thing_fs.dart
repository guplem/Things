import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

// REQUIRED PARTS (rename each line)
part 'thing_fs.freezed.dart';

part 'thing_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class ThingFS with _$ThingFS {
  const factory ThingFS({
    required String name,
    required String description,
  }) = _ThingFS;

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static Stream<QuerySnapshot<ThingFS>> getStreamThingsOfGroup(String selectedGroup) {
    return FirebaseFirestore.instance
        .collection('groups')
        .doc(selectedGroup)
        .collection('things')
        //.where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid)
        .withConverter<ThingFS>(
          fromFirestore: (snapshot, _) => ThingFS.fromJson({...snapshot.data()!, "id": snapshot.id}),
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id");
            return json;
          },
        )
        .snapshots();
  }
}
