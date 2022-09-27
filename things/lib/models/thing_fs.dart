import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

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
    bool? completed,
    double? priority,
    DateTime? lastRejection,
    Duration? durationMin,
    Duration? durationMax,
  }) = _ThingFS;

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

  static Future<ThingFS?> save({required ThingFS thing, required String groupId}) async {
    if (thing.id == null) {
      // If it is a new thing
      ThingFS.collectionOf(groupId: groupId).add(thing).then((value) {
        print("Thing Added. ID: ${thing.id}");
        return value;
      }).catchError((error) => print("Failed to add thing: $error"));
    } else {
      // If it is an already existing thing
      ThingFS.collectionOf(groupId: groupId).doc(thing.id).set(thing).then((value) {
        print("Thing Set. ID: ${thing.id}");
        return value;
      }).catchError((error) => print("Failed to set thing: $error"));
    }
    return null;
  }
}

class thingDefaults {
  // Whenever a "..._DB" exists at the end of the name, indicates that that is the value to store, by default, in the database, not to use in flutter
  // But the flutter default value can be stored in the database if no field ended in _DB exists for it

  static const String name = '';
  static const String description = '';
  static const bool completed = false;
  static const double priority = 1;
  static const DateTime? lastRejection = null;
  static const Duration durationMin = Duration(minutes: 0);
  static const Duration durationMax = Duration(minutes: 5);

  static getIdOrDefault(thing) => thing.id ?? null;
  static getNameOrDefault(thing) => thing.name ?? thingDefaults.name;
  static getDescriptionOrDefault(thing) => thing.description ?? thingDefaults.description;
  static getCompletedOrDefault(thing) => thing.completed ?? thingDefaults.completed;
  static getPriorityOrDefault(thing) => thing.priority ?? thingDefaults.priority;
  static getLastRejectionOrDefault(thing) => thing.lastRejection ?? thingDefaults.lastRejection;
  static getDurationMinOrDefault(thing) => thing.durationMin ?? thingDefaults.durationMin;
  static getDurationMaxOrDefault(thing) => thing.durationMax ?? thingDefaults.durationMax;

  static getDefaultThing() {
    return const ThingFS(
      name: thingDefaults.name,
      description: thingDefaults.description,
      completed: thingDefaults.completed,
      priority: thingDefaults.priority,
      lastRejection: thingDefaults.lastRejection,
      durationMin: thingDefaults.durationMin,
      durationMax: thingDefaults.durationMax,
    );
  }
}
