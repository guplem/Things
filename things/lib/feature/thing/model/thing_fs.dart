import "package:cloud_firestore/cloud_firestore.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:rxdart/rxdart.dart";
import "package:things/constants.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/utils/extensions/datetime.dart";
import "package:uuid/uuid.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "thing_fs.freezed.dart";

part "thing_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class ThingFS with _$ThingFS {
  const factory ThingFS({
    String? id,
    @Default("") String creationId,
    required String groupId, // Not stored in database, only for use in the front-end
    String? name,
    String? description,
    // DateTime? completionDate,
    @Default([]) List<DateTime> completionDates,
    DateTime? deletionDate,
    DateTime? startDate,
    @Default(0.5) double priority,
    DateTime? lastRejection,
    Duration? durationMin,
    Duration? durationMax,
    @Default(1) int repetitions, // How many times should be done (repetitions per given unit)
    @Default(TimePeriod.total) TimePeriod repetitionsUnit, // The time period in which it should be done [repetitions] times
    @Default(0) int wait, // How much time(s), after it is completed, must pass before it can be recommended again
    @Default(TimePeriod.minute) TimePeriod waitUnit, // The time period which should be waited [wait] times to recommend again
  }) = _ThingFS;

  //#region Definition and helper methods

  // Empty constructor constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const ThingFS._();

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> _collection({required String groupId}) {
    return FirebaseFirestore.instance.collection("groups").doc(groupId).collection("things").withConverter<ThingFS>(
      fromFirestore: (snapshot, _) {
        var json = snapshot.data()!;
        if (json["repetitionsUnit"] != null) json["repetitionsUnit"] = _timePeriodFromValue(json["repetitionsUnit"]).toString().split(".").lastOrNull();
        if (json["waitUnit"] != null) json["waitUnit"] = _timePeriodFromValue(json["waitUnit"]).toString().split(".").lastOrNull();

        ThingFS ret = ThingFS.fromJson({
          ...json,
          "id": snapshot.id,
          "groupId": groupId,
        });

        // TODO: This should be deleted after a while, meant only for the transition from single completion to array of completion dates
        if (json["completionDate"] != null) {
          DateTime oldDate = DateTime.parse(json["completionDate"] as String);
          if (!ret.completionDates.contains(oldDate)) ret.completionDates.add(oldDate);
        }
        // delete until here

        return ret;
      },
      // Because they are not stored as a property in the database, it is the document "name" and collection "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toJson();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        json.remove("groupId"); // Because the GROUP is not stored as a property in the database, it is the collection "name"
        json["repetitionsUnit"] = _valueOfTimePeriod(TimePeriod.values.asNameMap()[json["repetitionsUnit"].toString().split(".").lastOrNull()]);
        json["waitUnit"] = _valueOfTimePeriod(TimePeriod.values.asNameMap()[json["waitUnit"].toString().split(".").lastOrNull()]);
        return json;
      },
    );
  }

  static int? _valueOfTimePeriod(TimePeriod? timePeriod) {
    if (timePeriod == null) return null;
    switch (timePeriod) {
      case TimePeriod.total:
        return -1;
      case TimePeriod.minute:
        return 0;
      case TimePeriod.hour:
        return 1;
      case TimePeriod.day:
        return 2;
      case TimePeriod.week:
        return 3;
      case TimePeriod.month:
        return 4;
      case TimePeriod.year:
        return 5;
      default:
        Debug.logError("Unexpected timePeriod: $timePeriod");
        return -1;
    }
  }

  static TimePeriod _timePeriodFromValue(int value) {
    switch (value) {
      case -1:
        return TimePeriod.total;
      case 0:
        return TimePeriod.minute;
      case 1:
        return TimePeriod.hour;
      case 2:
        return TimePeriod.day;
      case 3:
        return TimePeriod.week;
      case 4:
        return TimePeriod.month;
      case 5:
        return TimePeriod.year;
      default:
        Debug.logError("Unexpected value: $value");
        return TimePeriod.total;
    }
  }

  static DocumentReference<ThingFS> _thingDocReference({required ThingRef thingReference}) => _collection(groupId: thingReference.groupId).doc(thingReference.thingId);

  ThingRef asRef() => ThingRef(thingId: id!, groupId: groupId);

  /// Returns true if Thing is NOT completed, false if all the "work" related to this Thing until the given date has been done
  bool needsWork({DateTime? date}) {
    // Method core concept: Search for reasons for which the thing should be suggested to do, then return true.
    if (completionDates.isEmpty) return true;

    date ??= DateTime.now();
    List<DateTime> completionsInTimeFrame = [];
    DateTime nextDate = _getNextDate(lastDate: completionDates.last, wait: wait, waitUnit: waitUnit);

    if (repetitionsUnit == TimePeriod.total) {
      completionsInTimeFrame = completionDates;
      if (completionsInTimeFrame.length >= repetitions) return false;
      return nextDate.isBefore(date);
    } else if (repetitionsUnit == TimePeriod.day) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameDay(date)).toList();
      if (completionsInTimeFrame.length >= repetitions) return false;
      // DateTime nextDate = completionDates.last.add(Duration(hours: Duration.hoursPerDay * wait));
      return nextDate.isBefore(date);
    } else if (repetitionsUnit == TimePeriod.week) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameWeek(date)).toList();
      if (completionsInTimeFrame.length >= repetitions) return false;
      // DateTime nextDate = completionDates.last.add(Duration(days: 7 * wait));
      return nextDate.isBefore(date);
    } else if (repetitionsUnit == TimePeriod.month) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameMonth(date)).toList();
      if (completionsInTimeFrame.length >= repetitions) return false;
      // DateTime nextDate = completionDates.last.add(Duration(days: 28 * wait));
      while (nextDate.day < date.day) {
        nextDate = nextDate.add(const Duration(days: 1));
      }
      return nextDate.isBefore(date);
    } else if (repetitionsUnit == TimePeriod.year) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameYear(date)).toList();
      if (completionsInTimeFrame.length >= repetitions) return false;
      // DateTime nextDate = completionDates.last.add(Duration(days: 365 * wait));
      return nextDate.isBefore(date);
    }

    // Idk, just in case
    return true;
  }

  bool isCompleted({DateTime? date}) {
    return !needsWork(date: date);
  }

  DateTime _getNextDate({required DateTime lastDate, required int wait, required TimePeriod waitUnit}) {
    int hours = wait * (waitUnit == TimePeriod.hour ? 1 : 0);
    int minutes = wait * (waitUnit == TimePeriod.minute ? 1 : 0);
    int days = 0;
    if (waitUnit == TimePeriod.day) {
      days += wait;
    } else if (waitUnit == TimePeriod.week) {
      days += 7 * wait;
    } else if (waitUnit == TimePeriod.month) {
      int minimumMonthLength = 27;
      while (wait * (31 - minimumMonthLength) >= minimumMonthLength) {
        // This is done to avoid an issue, for example, while having to wait 10 months and wanting to have the recommendation on the same month day as the last completion
        minimumMonthLength++;
      }
      days += minimumMonthLength * wait;

      while (lastDate.add(Duration(days: days)).day < lastDate.day) {
        days++;
      }
    } else if (waitUnit == TimePeriod.year) {
      days += 365 * wait;
    }
    return lastDate.add(Duration(hours: hours, minutes: minutes, days: days));
  }

  String get nameFormatted {
    String? retName = name?.trimAndSetNullIfEmpty().capitalizeFirstLetter();
    retName ??= description?.trimAndSetNullIfEmpty().capitalizeFirstLetter();

    const maxLength = 50;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }

  Duration? get durationMinSpeculated => durationMin ?? (durationMax == null ? null : durationMax! * 0.5);

  Duration get durationAverage => Duration(seconds: (((durationMinSpeculated?.inSeconds ?? 0) + (durationMax?.inSeconds ?? (durationMinSpeculated?.inSeconds ?? 0))) / 2).round());

  //#endregion

  //#region Update

  static Future<ThingFS> create({required ThingFS thing}) async {
    if (thing.id != null) {
      Debug.logWarning(true, "The thing already exists: ${thing.toJson()}");
      return thing;
    }

    Uuid uuid = const Uuid();
    String creationId = uuid.v1(); // Generate a v1 (time-based) id

    ThingFS thingWithCreationId = thing.copyWith(creationId: creationId);
    _collection(groupId: thing.groupId).add(thingWithCreationId);
    Debug.logSuccessUpload("Thing created (added): ${thing.toJson()}");

    // Get the reference to the created thing
    // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    Set<ThingFS> fetchedCreatedThings = await _thingsInGroupQuery(groupId: thing.groupId).where("creationId", isEqualTo: creationId).limit(1).future();
    return fetchedCreatedThings.first;
  }

  static void overrideData({required ThingFS thing}) {
    if (thing.id == null) {
      // If it is a new thing
      Debug.logError("Thing creation must be handled by the [create] method");
    } else {
      // If it is a new thing
      _collection(groupId: thing.groupId)
          .doc(thing.id)
          .set(thing)
          .then((_) => Debug.logSuccessUpload("Thing updated (set): ${thing.toJson()}"))
          .catchError((error) => Debug.logError("Failed to update (set) thing '${thing.id}'. ERROR: $error"));
    }
  }

  /// Marks the thing as deleted, but does not erase it from the database
  static void deleteSoftSwitch({required ThingFS thing, bool? forceDeleted}) {
    bool isBeingDeleted = forceDeleted ?? thing.deletionDate == null;
    if (isBeingDeleted && LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    DateTime? resultDeletionDate = isBeingDeleted ? DateTime.now() : null;
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, deletionDate: resultDeletionDate).toJson();
    _thingDocReference(thingReference: thing.asRef())
        .update({
          "deletionDate": thingJson["deletionDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be soft deleted with date '$resultDeletionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be soft deleted with date '$resultDeletionDate': $error"));

    if (isBeingDeleted && thing.id != null) {
      // Dependencies are "hard" deleted (can not be recovered), it would be nice to have them soft deleted instead
      DependencyFS.deleteAllFromThing(thingRef: thing.asRef());
    }
  }

  /// Deletes it from the database
  static void deleteHard({required ThingFS thing}) {
    _thingDocReference(thingReference: thing.asRef()).delete();
    if (thing.id != null) DependencyFS.deleteAllFromThing(thingRef: thing.asRef());
  }

  /// Switched the competition state of the task, unless the [forceCompletedStateTo] is set to true or false, which will set it to completed (true) or uncompleted (false) regardless of the current state
  static void completed({required ThingFS thing}) {
    if (LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.add(DateTime.now());
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toJson();
    _thingDocReference(thingReference: thing.asRef())
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with dates '$completionDates'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with dates '$completionDates': $error"));
  }

  static void reject({required ThingRef thingReference}) {
    DateTime rejectionDate = DateTime.now();
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, lastRejection: rejectionDate).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "lastRejection": thingJson["lastRejection"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be rejected for last time with date '$rejectionDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to be rejected for last time with date '$rejectionDate': $error"));
  }

  static void durationChange({required ThingRef thingReference, required Duration? durationMin, required Duration? durationMax}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, durationMin: durationMin, durationMax: durationMax).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "durationMin": thingJson["durationMin"],
          "durationMax": thingJson["durationMax"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have min duration of '${durationMin?.inMinutes}'min and a max duration of '${durationMax?.inMinutes}'min"))
        .catchError((error) => Debug.logError("Failed to update thing have min duration of '${durationMin?.inMinutes}'min and a max duration of '${durationMax?.inMinutes}'min: $error"));
  }

  static void priorityChange({required ThingRef thingReference, required double priority}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, priority: priority).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "priority": thingJson["priority"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a priority of '$priority'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a priority of '$priority': $error"));
  }

  static void startDateChange({required ThingRef thingReference, required DateTime? startDate}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, startDate: startDate).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "startDate": thingJson["startDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a startDate of '$startDate'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a startDate of '$startDate': $error"));
  }

  //#endregion

  //#region Fetching

  static Query<ThingFS> _thingsInGroupQuery({required String groupId}) => _collection(groupId: groupId);

  static Stream<Set<ThingFS>> thingsInGroupStream({required String groupId}) => _thingsInGroupQuery(groupId: groupId).stream();

  static Future<Set<ThingFS>> thingsInGroupFuture({required String groupId}) async => await _thingsInGroupQuery(groupId: groupId).future();

  static Stream<ThingFS?> activeThingOfUserStream({required UserFS user}) {
    if (user.activeThingGroup.isNullOrEmpty || user.activeThing.isNullOrEmpty) return Stream.value(null);
    return _collection(groupId: user.activeThingGroup!).doc(user.activeThing!).stream();
  }

  static List<ThingFS> thingsSearch({required String searchText, required String groupId, ThingStatus include = ThingStatus.active, int limit = 20}) {
    // Old: when things were searched in the database
    // // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    // String filteredSearchText = searchText.trim();
    // if (filteredSearchText.isNullOrEmpty) return {};
    // return await _thingsInGroupQuery(groupId: groupId)
    //     // .where("deletionDate", isNull: true)
    //     .where("name", isGreaterThanOrEqualTo: filteredSearchText)
    //     .where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
    //     .future();

    Set<ThingFS> choicesThings =
        include == ThingStatus.active ? LoggedUserProvider.instance.thingsToDo : (include == ThingStatus.completed ? LoggedUserProvider.instance.thingsNotDeleted : LoggedUserProvider.instance.things);

    List<ExtractedResult<ThingFS>> results = extractTop<ThingFS>(
      query: searchText,
      limit: limit,
      choices: choicesThings.toList(growable: false),
      getter: (thing) => "${thing.name?.toLowerCase()} ${thing.description?.toLowerCase()}",
      cutoff: 30, // out of 100 (?) - the higher the more accurate but less results
    );

    return results.map((e) => e.choice).toList();
  }

  static Future<Set<ThingFS>> thingsFuture({required Set<ThingRef> thingReferences}) async {
    if (thingReferences.isEmpty) return {};
    String firstGroupId = thingReferences.elementAt(0).groupId;
    if (thingReferences.map((e) => e.groupId).firstWhereOrNull((value) => value != firstGroupId) != null) {
      throw UnimplementedError("The fetching of things from multiple groups is not implemented yet");
    }
    List<String> thingsIDs = thingReferences.map((e) => e.thingId).toList();
    if (thingReferences.length > 10) throw UnimplementedError("The fetching of more than 10 things is not implemented yet");
    List<String> sublist = thingsIDs.length > 10 ? thingsIDs.sublist(0, 10) : thingsIDs; // To avoid huge lags
    return await _thingsInGroupQuery(groupId: firstGroupId).where(FieldPath.documentId, whereIn: sublist).future();
  }

  static Future<ThingFS?> thingFuture({required ThingRef thingReference}) async {
    Set<ThingFS> allData = await _thingsInGroupQuery(groupId: thingReference.groupId).where(FieldPath.documentId, isEqualTo: thingReference.thingId).future();
    if (allData.isEmpty) return null;
    if (allData.length > 1) Debug.logError("More than one thing with the same ID retrieved from FS");
    return allData.first;
  }

  static Stream<Set<ThingFS>> thingsOfGroupsStream({required Set<GroupFS>? groups}) {
    if (groups == null || groups.isEmpty) return Stream.value({});

    return CombineLatestStream(
      List.generate(groups.length, (index) => thingsInGroupStream(groupId: groups.elementAt(index).id!)),
      (List<Set<ThingFS>> streamResult) => streamResult.expand((thingsOfGroup) => thingsOfGroup).toSet(),
    );
  }

//#endregion
}

// active: nor completed nor deleted
// completed: completed (but NOT deleted)
// deleted: deleted
enum ThingStatus { active, completed, deleted }
