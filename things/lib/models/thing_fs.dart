import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:things/models/user_fs.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
// MANDATORY PARTS (rename each line for each model)
part 'thing_fs.freezed.dart';
part 'thing_fs.g.dart';
// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class ThingFS with _$ThingFS {
  const factory ThingFS({
    String? id,
    String? group, // Not stored in database, only for use in the front-end
    String? name,
    String? description,
    DateTime? completionDate,
    @Default(1) double priority,
    DateTime? lastRejection,
    @Default(Duration(minutes: 0)) Duration durationMin,
    @Default(Duration(minutes: 5)) Duration durationMax,
  }) = _ThingFS;

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> collection({required String groupId}) {
    return FirebaseFirestore.instance.collection('groups').doc(groupId).collection("things").withConverter<ThingFS>(
          fromFirestore: (snapshot, _) => ThingFS.fromJson({...snapshot.data()!, "id": snapshot.id, "group": groupId}), // Because they are not stored as a property in the database
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id"); // Because 'id' is not stored as a property in the database
            json.remove("group"); // Because 'group' is not stored as a property in the database
            return json;
          },
        );
  }

  static Stream<QuerySnapshot<ThingFS>> getStreamThingsInGroup(String groupId) {
    return collection(groupId: groupId).snapshots();
  }

  static Stream<DocumentSnapshot<ThingFS>> getStreamActiveThingOfUser(UserFS user) {
    return collection(groupId: user.selectedGroup!).doc(user.activeThing ?? "").snapshots();
  }

  static Future<ThingFS?> getNewActiveThingProposalForUser(UserFS user) async {
    // TODO: take into account the current session's limitations
    // TODO: Get a random thing from any of the groups (? or just the selected one as it is now... TBD)

    QuerySnapshot querySnapshot = await collection(groupId: user.selectedGroup!).where("completionDate", isNull: true).get();
    List<ThingFS> allData = querySnapshot.docs.map((doc) => doc.data() as ThingFS).toList();
    if (allData.isEmpty) return null;
    return allData[Random().nextInt(allData.length)];
  }

  static Future<ThingFS> save({required ThingFS thing, String? groupId}) async {
    if (groupId == null && thing.group == null) {
      throw Exception("groupId is null and thing.group is null. One of them must be not null.");
    }
    ThingFS? retVal;
    if (thing.id == null) {
      // If it is a new thing
      await ThingFS.collection(groupId: groupId ?? thing.group!).add(thing).catchError((error) => print("Failed to add thing: $error")).then((value) async {
        await value.get().then((value) => retVal = value.data());
        print("Thing Added: ${retVal?.toJson()}");
      });
    } else {
      // If it is an already existing thing
      await ThingFS.collection(groupId: groupId ?? thing.group!).doc(thing.id).set(thing).catchError((error) => print("Failed to set thing: $error")).then((_) {
        retVal = thing;
        print("Thing Set: ${retVal?.toJson()}");
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save thing");
    }
    return retVal!;
  }

  static Future<void> delete({required ThingFS thing, required String groupId}) async {
    await ThingFS.collection(groupId: groupId).doc(thing.id).delete().catchError((error) => print("Failed to delete thing: $error"));
    print("Thing deleted: ${thing.toJson()}");
  }
}
