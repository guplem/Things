import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/extensions/string_extensions.dart';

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
    required String groupId, // Not stored in database, only for use in the front-end
    String? name,
    String? description,
    DateTime? completionDate,
    @Default(1) double priority,
    DateTime? lastRejection,
    @Default(Duration(minutes: 0)) Duration durationMin,
    @Default(Duration(minutes: 5)) Duration durationMax,
  }) = _ThingFS;

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> _collection({required String groupId}) {
    if (groupId.isEmpty) throw Exception("groupId is empty");
    return FirebaseFirestore.instance.collection('groups').doc(groupId).collection("things").withConverter<ThingFS>(
          fromFirestore: (snapshot, _) => ThingFS.fromJson({...snapshot.data()!, "id": snapshot.id, "groupId": groupId}), // Because they are not stored as a property in the database
          toFirestore: (dataObj, _) {
            Map<String, dynamic> json = dataObj.toJson();
            json.remove("id"); // Because 'id' is not stored as a property in the database
            json.remove("groupId"); // Because 'group' is not stored as a property in the database
            return json;
          },
        );
  }

  static Future<ThingFS> save({required ThingFS thing, String? groupId}) async {
    if (groupId == null && thing.groupId == null) {
      throw Exception("groupId is null and thing.group is null. One of them must be not null.");
    }
    ThingFS? retVal;
    if (thing.id == null) {
      // If it is a new thing
      await ThingFS._collection(groupId: groupId ?? thing.groupId).add(thing).catchError((error) => print("Failed to add thing: $error")).then((value) async {
        await value.get().then((value) => retVal = value.data());
        print("Thing Added: ${retVal?.toJson()}");
      });
    } else {
      // If it is an already existing thing
      await ThingFS._collection(groupId: groupId ?? thing.groupId).doc(thing.id).set(thing).catchError((error) => print("Failed to set thing: $error")).then((_) {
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
    await ThingFS._collection(groupId: groupId).doc(thing.id).delete().catchError((error) => print("Failed to delete thing: $error"));
    print("Thing deleted: ${thing.toJson()}");
  }

  static Stream<QuerySnapshot<ThingFS>> getStreamThingsInGroup(String groupId) {
    return _collection(groupId: groupId).snapshots();
  }

  static Stream<DocumentSnapshot<ThingFS>> getStreamActiveThingOfUser(UserFS user) {
    if (user.activeThingGroup.isNullOrEmpty) return const Stream.empty();
    return _collection(groupId: user.activeThingGroup!).doc(user.activeThing ?? "").snapshots();
  }

  static Future<List<ThingFS>> searchThingsWith({required String searchText, required String groupId}) async {
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    var querySnapshot = await _collection(groupId: groupId).where("name", isGreaterThanOrEqualTo: filteredSearchText).where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").get();
    List<ThingFS> allData = querySnapshot.docs.map((doc) => doc.data() as ThingFS).toList();
    return allData;
  }

  static Future<List<ThingFS>> getThings(List<String> thingsIDs, {required String groupId}) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE getUsers
    List<String> sublist = thingsIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? thingsIDs.sublist(0, 10) : thingsIDs;
    var querySnapshot = await _collection(groupId: groupId).where(FieldPath.documentId, whereIn: sublist).get();
    List<ThingFS> allData = querySnapshot.docs.map((doc) => doc.data() as ThingFS).toList();
    return allData;
  }

  static Future<ThingFS?> getThing(String thingId, {required String groupId}) async {
    QuerySnapshot querySnapshot = await _collection(groupId: groupId).where(FieldPath.documentId, isEqualTo: thingId).get();
    List<ThingFS> allData = querySnapshot.docs.map((doc) => doc.data() as ThingFS).toList();
    if (allData.isEmpty) return null;
    if (allData.length > 1) throw Exception("More than one thing with the same ID retrieved from FS");
    return allData[0];
  }

  // TODO: Copy this structure (a query used by getStream and get(Future) methods) to all the other models (and other methods of this model)
  static Query<ThingFS> _queryGetThingsOfGroup(groupId) => _collection(groupId: groupId);

  static Future<List<ThingFS>> getAllThingsOfUserGroups() async {
    List<GroupFS> allUserGroups = await GroupFS.groupsOfLoggedUserFuture();
    List<ThingFS> things = [];
    for (GroupFS group in allUserGroups) {
      // TODO: Think of a way to avoid waiting for the first group to finish downloading its tasks to start loading the next groups tasks
      things.addAll((await _queryGetThingsOfGroup(group.id).get()).docs.map((doc) => doc.data()).toList());
    }
    return things;
  }
}
