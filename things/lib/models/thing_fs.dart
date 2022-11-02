import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';

// https://pub.dev/packages/freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/extensions/document_reference_extensions.dart';
import 'package:things/poy/extensions/query_extensions.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/providers/internet_connectivity_provider.dart';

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
    DateTime? completionDate, // UTC
    @Default(0.5) double priority,
    DateTime? lastRejection,
    @Default(Duration(minutes: 0)) Duration durationMin,
    @Default(Duration(minutes: 5)) Duration durationMax,
  }) = _ThingFS;

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> _collection({required String groupId}) {
    if (groupId.isEmpty) throw Exception("groupId is empty while trying to access the collection");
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

  // TODO: In offline mode, the given "thing" in the parameters should be returned instead of the saved one (only if the thing.id is not null, otherwise null should be returned)
  static Future<ThingFS?> save({required ThingFS thing, required BuildContext context}) async {
    print("save");
    final bool isConnected = Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected;
    print("isConnected? $isConnected");
    ThingFS? retVal = thing.id == null ? null : thing;
    if (thing.id == null) {
      print("New thing");

      // If it is a new thing
      await FlutterShortcuts.awaitIf(
          isConnected,
          () => {
                ThingFS._collection(groupId: thing.groupId).add(thing).catchError((error) => print("Failed to add thing: $error")).then((value) async {
                  await value.get().then((value) => retVal = value.data());
                  print("Thing Added: ${retVal?.toJson()}");
                })
              });
    } else {
      print("Already existing thing");

      // If it is an already existing thing
      await FlutterShortcuts.awaitIf(
          isConnected,
          () => {
                ThingFS._collection(groupId: thing.groupId).doc(thing.id).set(thing).catchError((error) => print("Failed to set thing: $error")).then((_) {
                  retVal = thing;
                  print("Thing Set: ${retVal?.toJson()}");
                })
              });
    }
    // if (retVal == null) {
    //   throw Exception("Failed to save thing");
    // }
    print("save end");
    return retVal;
  }

  static Future<void> delete({required ThingFS thing}) async {
    await ThingFS._collection(groupId: thing.groupId).doc(thing.id).delete().catchError((error) => print("Failed to delete thing: $error"));
    print("Thing deleted: ${thing.toJson()}");
  }

  static Query<ThingFS> _thingsInGroupQuery({required String groupId}) => _collection(groupId: groupId);

  static Stream<QuerySnapshot<ThingFS>> thingsInGroupStream({required String groupId}) => _thingsInGroupQuery(groupId: groupId).stream();

  static Future<List<ThingFS>> thingsInGroupFuture({required String groupId}) async => await _thingsInGroupQuery(groupId: groupId).future();

  static Stream<DocumentSnapshot<ThingFS>> activeThingOfUserStream({required UserFS user}) {
    if (user.activeThingGroup.isNullOrEmpty || user.activeThing.isNullOrEmpty) return const Stream.empty();
    return _collection(groupId: user.activeThingGroup!).doc(user.activeThing!).stream();
  }

  static Future<List<ThingFS>> thingsSearchFuture({required String searchText, required String groupId}) async {
    if (groupId.isNullOrEmpty) throw Exception("groupId is empty while trying to search things");
    String filteredSearchText = searchText.trim();
    if (filteredSearchText.isNullOrEmpty) return [];
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429 // TODO: Use proper full text search
    return await _thingsInGroupQuery(groupId: groupId).where("name", isGreaterThanOrEqualTo: filteredSearchText).where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff").future();
  }

  static Future<List<ThingFS>> thingsFuture({required List<String> thingsIDs, required String groupId}) async {
    //TODO: Do multiple searches if group.members.length > 10 https://stackoverflow.com/a/64603480/7927429 // LIKE getUsers
    List<String> sublist = thingsIDs.length > 10 /*if the check is removed, the "members.sublist(0,10)" won't work*/ ? thingsIDs.sublist(0, 10) : thingsIDs;
    return await _thingsInGroupQuery(groupId: groupId).where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<ThingFS?> thingFuture({required String thingId, required String groupId}) async {
    List<ThingFS> allData = await _thingsInGroupQuery(groupId: groupId).where(FieldPath.documentId, isEqualTo: thingId).future();
    if (allData.isEmpty) return null;
    if (allData.length > 1) throw Exception("More than one thing with the same ID retrieved from FS");
    return allData[0];
  }

  static Future<List<ThingFS>> thingsOfAllGroupsOfLoggedUserFuture() async {
    List<GroupFS> allUserGroups = await GroupFS.groupsOfLoggedUserFuture();
    List<ThingFS> things = [];
    for (GroupFS group in allUserGroups) {
      // TODO: Think of a way to avoid waiting for the first group to finish downloading its tasks to start loading the next groups tasks
      things.addAll(await _thingsInGroupQuery(groupId: group.id!).future());
    }
    return things;
  }

  static Future<ThingFS> rejectThingFuture({required ThingFS thing, required BuildContext context}) async {
    if (thing.id == null) {
      print("ERROR: Trying to reject a thing with a null id");
    }
    return (await ThingFS.save(thing: thing.copyWith(lastRejection: DateTime.now()), context: context))!;
    // await _collection(groupId: thing.groupId).doc(thing.id).update({"lastRejection": DateTime.now()});
  }
}
