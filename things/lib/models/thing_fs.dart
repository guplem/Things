import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/models/user_fs.dart';

// REQUIRED PARTS (rename each line)
part 'thing_fs.freezed.dart';

part 'thing_fs.g.dart';

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class ThingFS with _$ThingFS {
  const factory ThingFS({
    String? id,
    String? name,
    String? description,
    DateTime? completionDate,
    double? priority,
    DateTime? lastRejection,
    Duration? durationMin,
    Duration? durationMax,
  }) = _ThingFS;
  //TODO: Defaults should be done using @Default, not a separated class

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> collectionOf({required String groupId}) {
    return FirebaseFirestore.instance.collection('groups').doc(groupId).collection("things").withConverter<ThingFS>(
          fromFirestore: (snapshot, _) => ThingFS.fromJson({...snapshot.data()!, "id": snapshot.id}),
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id");
            return json;
          },
        );
  }

  static Stream<QuerySnapshot<ThingFS>> getStreamThingsOfGroup(String selectedGroup) {
    return collectionOf(groupId: selectedGroup).snapshots();
  }

  static Stream<DocumentSnapshot<ThingFS>> getStreamActiveThingOfUser(UserFS user) {
    return collectionOf(groupId: user.selectedGroup!).doc(user.activeThing ?? "").snapshots();
  }

  // TODO: take into acount the current session's limitations
  // TODO: Get a random thing from any of the groups

  static Future<ThingFS> getNewActiveThingProposalForUser(UserFS user) async {
    QuerySnapshot querySnapshot = await collectionOf(groupId: user.selectedGroup!).where("completionDate", isNull: true).get();
    final allData = querySnapshot.docs.map((doc) => doc.data()).toList();
    return allData[Random().nextInt(allData.length)] as ThingFS;
  }

  static Future<ThingFS> save({required ThingFS thing, required String groupId}) async {
    ThingFS? retVal;
    if (thing.id == null) {
      // If it is a new thing
      await ThingFS.collectionOf(groupId: groupId).add(thing).catchError((error) => print("Failed to add thing: $error")).then((value) async {
        print("Thing Added. ID: ${value.id}");
        await value.get().then((value) => retVal = value.data());
      });
    } else {
      // If it is an already existing thing
      await ThingFS.collectionOf(groupId: groupId).doc(thing.id).set(thing).catchError((error) => print("Failed to set thing: $error")).then((_) {
        print("Thing Set. ID: ${thing.id}");
        retVal = thing;
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save thing");
    }
    return retVal!;
  }

  static delete({required ThingFS thing, required String groupId}) async {
    await ThingFS.collectionOf(groupId: groupId).doc(thing.id).delete().catchError((error) => print("Failed to delete thing: $error"));
    print("Thing deleted. ID: ${thing.id}");
  }
}

class thingDefaults {
  static const String name = '';
  static const String description = '';
  static const DateTime? completionDate = null;
  static const double priority = 1;
  static const DateTime? lastRejection = null;
  static const Duration durationMin = Duration(minutes: 0);
  static const Duration durationMax = Duration(minutes: 5);

  static getIdOrDefault(thing) => thing.id ?? null;

  static getNameOrDefault(thing) => thing.name ?? thingDefaults.name;

  static getDescriptionOrDefault(thing) => thing.description ?? thingDefaults.description;

  static getCompletedOrDefault(thing) => thing.completionDate ?? thingDefaults.completionDate;

  static getPriorityOrDefault(thing) => thing.priority ?? thingDefaults.priority;

  static getLastRejectionOrDefault(thing) => thing.lastRejection ?? thingDefaults.lastRejection;

  static getDurationMinOrDefault(thing) => thing.durationMin ?? thingDefaults.durationMin;

  static getDurationMaxOrDefault(thing) => thing.durationMax ?? thingDefaults.durationMax;

  static getDefaultThing() {
    return const ThingFS(
      name: thingDefaults.name,
      description: thingDefaults.description,
      completionDate: thingDefaults.completionDate,
      priority: thingDefaults.priority,
      lastRejection: thingDefaults.lastRejection,
      durationMin: thingDefaults.durationMin,
      durationMax: thingDefaults.durationMax,
    );
  }
}
