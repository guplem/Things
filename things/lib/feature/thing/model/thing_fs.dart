import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/extensions/document_reference.dart';
import 'package:things/utils/extensions/query.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/internet_connectivity_provider.dart';

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import 'package:freezed_annotation/freezed_annotation.dart';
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
    DateTime? deletionDate, // UTC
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

  static Future<ThingFS> save({required ThingFS thing, required BuildContext context}) async {
    final bool isConnected = Provider.of<InternetConnectivityProvider>(context, listen: false).isConnected;
    ThingFS? retVal = thing.id == null ? null : thing;
    if (thing.id == null) {
      // If it is a new thing
      await FlutterShortcuts.awaitIf(isConnected, () {
        ThingFS._collection(groupId: thing.groupId).add(thing).catchError((error) => Debug.logError("Failed to add thing: $error")).then((value) async {
          await value.get().then((value) => retVal = value.data());
          Debug.logSuccessUpload("Thing Added: ${retVal?.toJson()}");
        });
      });
    } else {
      // If it is an already existing thing
      await FlutterShortcuts.awaitIf(isConnected, () {
        ThingFS._collection(groupId: thing.groupId).doc(thing.id).set(thing).catchError((error) => Debug.logError("Failed to set thing: $error")).then((_) {
          retVal = thing;
          Debug.logSuccessUpload("Thing Set: ${retVal?.toJson()}");
        });
      });
    }
    if (retVal == null) {
      throw Exception("Failed to save thing");
    }
    return retVal!;
  }

  static Future<ThingFS> delete(BuildContext context, {required ThingFS thing, bool? forceDeletedTo}) async {
    // ThingFS._collection(groupId: thing.groupId).doc(thing.id).delete().catchError((error) => Debug.logError("Failed to delete thing: $error"));
    bool isBeingDeleted = forceDeletedTo ?? thing.deletionDate == null;
    if (isBeingDeleted && Provider
        .of<LoggedUserProvider>(context, listen: false)
        .user
        .activeThing == thing.id) {
      UserFS.saveLoggedUser(Provider
          .of<LoggedUserProvider>(context, listen: false)
          .user
          .copyWith(activeThing: null), context: context);
    }
    DateTime? resultDeletionDate = isBeingDeleted ? DateTime.now().toUtc() : null;
    return (await ThingFS.save(thing: thing.copyWith(deletionDate: resultDeletionDate), context: context));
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
      Debug.logError("ERROR: Trying to reject a thing with a null id");
    }
    return (await ThingFS.save(thing: thing.copyWith(lastRejection: DateTime.now()), context: context));
    // await _collection(groupId: thing.groupId).doc(thing.id).update({"lastRejection": DateTime.now()});
  }

  /// Switched the competition state of the task, unless the [forceCompletedTo] is set to true or false, which will set it to completed (true) or uncompleted (false) regardless of the current state
  static Future<ThingFS> completed(BuildContext context, {required ThingFS thing, bool? forceCompletedTo}) async {
    bool isBeingCompleted = forceCompletedTo ?? thing.completionDate == null;
    if (isBeingCompleted && Provider
        .of<LoggedUserProvider>(context, listen: false)
        .user
        .activeThing == thing.id) {
      UserFS.saveLoggedUser(Provider
          .of<LoggedUserProvider>(context, listen: false)
          .user
          .copyWith(activeThing: null), context: context);
    }
    DateTime? resultCompletionDate = isBeingCompleted ? DateTime.now().toUtc() : null;
    return (await ThingFS.save(thing: thing.copyWith(completionDate: resultCompletionDate), context: context));
  }
}
