import "package:cloud_firestore/cloud_firestore.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:rxdart/rxdart.dart";
import "package:things/constants.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "thing_fs.freezed.dart";

part "thing_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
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
    @Default([]) List<DateTime> completionDates,
    DateTime? deletionDate,
    DateTime? startDate,

    /// Can be the endDate or the deadline, so try to use those instead while fetching data but use this one when saving data
    final DateTime? finishDate,
    WeeklySchedule? weeklySchedule,
    @Default(2/3) double importance,
    DateTime? lastRejection,
    @Default(Duration.zero) Duration durationMin,
    @Default(Duration(minutes: 5)) Duration durationMax,
    @Default(1) int repetitions, // How many times should be done (repetitions per given unit)
    @Default(TimePeriod.total) TimePeriod repetitionsUnit, // The time period in which it should be done [repetitions] times
    @Default(0) int wait, // How much time(s), after it is completed, must pass before it can be recommended again
    @Default(TimePeriod.day) TimePeriod waitUnit, // The time period which should be waited [wait] times to recommend again
  }) = _ThingFS;

  //#region Definition and helper methods

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const ThingFS._();

  factory ThingFS.fromJson(Map<String, Object?> json) => _$ThingFSFromJson(json);

  static CollectionReference<ThingFS> _collection({required String groupId}) {
    return FirebaseFirestore.instance.collection("groups").doc(groupId).collection("things").withConverter<ThingFS>(
      fromFirestore: (snapshot, _) {
        var json = snapshot.data()!;

        ThingFS ret = ThingFS.fromJson({
          ...json,
          "id": snapshot.id,
          "groupId": groupId,
        });

        // TODO: This should be deleted after a (long) while, after no Things with "Priority" field in the database are left
        if (json["priority"] != null) {
          ret = ret.copyWith(importance: json["priority"] as double);
        }
        // delete until here

        // TODO: This should be deleted after a (long) while (ideally after automatic delete of completed things), meant only for compatibility during the transition from single completion to array of completion dates
        if (json["completionDate"] != null) {
          DateTime oldDate = DateTime.parse(json["completionDate"] as String);
          if (!ret.completionDates.contains(oldDate)) {
            ret = ret.copyWith(completionDates: [...ret.completionDates, oldDate]);
          }
        }
        // delete until here

        return ret;
      },
      // Because they are not stored as a property in the database, it is the document "name" and collection "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toJson();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        json.remove("groupId"); // Because the GROUP is not stored as a property in the database, it is the collection "name"
        return json;
      },
    );
  }

  static DocumentReference<ThingFS> _thingDocReference({required ThingRef thingReference}) => _collection(groupId: thingReference.groupId).doc(thingReference.thingId);

  ThingRef asRef() => ThingRef(thingId: id!, groupId: groupId);

  bool isThereEnoughTime({required Duration? remainingAvailableDuration}) {
    if (remainingAvailableDuration == null || remainingAvailableDuration.inSeconds < 1) return true;
    bool? enough = durationMin.inSeconds < remainingAvailableDuration.inSeconds;
    return enough;
  }

  bool hasUnfinishedRequirement({required Set<ThingFS> thingsThatAreRequiredByAnyOtherThing, required Set<DependencyFS> allDependencies, required DateTime date}) {
    thingsThatAreRequiredByAnyOtherThing.removeWhere((t) => t.fullyFinished(date: date) || t.temporallyFinished(date: date));
    Iterable<ThingRef> notFinishedThingsRequiredByAnyOtherThing = thingsThatAreRequiredByAnyOtherThing.map((e) => e.asRef());

    Iterable<DependencyFS> depThingsUponThingDepends = allDependencies.where((dependency) {
      return dependency.dependent.thingId == id && dependency.dependent.groupId == groupId;
    });

    if (depThingsUponThingDepends.isEmpty) {
      return false;
    }

    for (DependencyFS depOfThing in depThingsUponThingDepends) {
      if (notFinishedThingsRequiredByAnyOtherThing.contains(ThingRef(thingId: depOfThing.required.thingId, groupId: depOfThing.required.groupId))) {
        return true;
      }
    }
    return false;
  }

  bool hasBeenRejectedRecently({DateTime? date}) {
    if (lastRejection == null) return false;
    date ??= DateTime.now();
    if (lastRejection!.isAfter(date)) return false; // Should not be possible... but just in case...
    DateTime limitDateTime = date.subtract(const Duration(minutes: 15));
    if (lastRejection!.isAfter(limitDateTime)) return true;
    return false;
  }

  static Set<ThingFS> getThoseThatAreRequiredByOtherThings({Set<DependencyFS>? allDependencies, Set<ThingFS>? allThings}) {
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    List<ThingRef> referenceToThingsThatAreRequiredByOtherThing = allDependencies.map((e) => ThingRef(thingId: e.required.thingId, groupId: e.required.groupId)).toList();
    return allThings.where((element) => referenceToThingsThatAreRequiredByOtherThing.contains(element.asRef())).toSet();
  }

  bool hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate({DateTime? date}) {
    date ??= DateTime.now();

    List<DateTime> completionsInTimeFrame = [];
    if (repetitionsUnit == TimePeriod.total) {
      completionsInTimeFrame = completionDates;
    } else if (repetitionsUnit == TimePeriod.minute) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameDay(date) && completionDate.hour == date!.hour && completionDate.minute == date.minute).toList();
    } else if (repetitionsUnit == TimePeriod.hour) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameDay(date) && completionDate.hour == date!.hour).toList();
    } else if (repetitionsUnit == TimePeriod.day) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameDay(date)).toList();
    } else if (repetitionsUnit == TimePeriod.week) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameWeek(date)).toList();
    } else if (repetitionsUnit == TimePeriod.month) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameMonth(date)).toList();
    } else if (repetitionsUnit == TimePeriod.year) {
      completionsInTimeFrame = completionDates.where((completionDate) => completionDate.isSameYear(date)).toList();
    }

    return repetitionsUnit != TimePeriod.anyTime && completionsInTimeFrame.length >= repetitions;
  }

  DateTime nextExecutionDateAfterWaitPeriod({DateTime? date}) {
    DateTime lastCompletion = date ?? lastCompletionDate ?? DateTime.now();
    DateTime? expectedNext;

    int hours = wait * (waitUnit == TimePeriod.hour ? 1 : 0);
    int minutes = wait * (waitUnit == TimePeriod.minute ? 1 : 0);
    int days = 0;
    if (waitUnit == TimePeriod.day) {
      days += wait;
    } else if (waitUnit == TimePeriod.week) {
      days += 7 * wait;
    } else if (waitUnit == TimePeriod.month) {
      for (int i = 0; i < wait; i++) {
        days += lastCompletion.add(Duration(days: days)).daysInMonth;
      }
    } else if (waitUnit == TimePeriod.year) {
      for (int i = 0; i < wait; i++) {
        days += lastCompletion.add(Duration(days: days)).daysInYear;
      }
    }
    expectedNext ??= lastCompletion.add(Duration(hours: hours, minutes: minutes, days: days));
    return expectedNext;
  }

  DateTime? nextExecutionDate({DateTime? date}) {
    date ??= DateTime.now();

    // Check if it is fully completed
    bool fullyCompleted = false;
    if (repetitionsUnit != TimePeriod.total) {
      fullyCompleted = endDate?.isBefore(date) ?? false;
    } else {
      fullyCompleted = repetitions <= completionDates.length;
    }
    if (fullyCompleted) return null;

    bool completedTimeFrame = hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: date);

    DateTime? last = lastCompletionDate;
    DateTime expectedNext = last != null ? nextExecutionDateAfterWaitPeriod(date: last) : date;

    if (completedTimeFrame /*&& repetitionsUnit != TimePeriod.forever /* Handled by completedTimeFrame */ */) {
      DateTime fromDate = date;
      if (last != null) fromDate = last;

      DateTime? nextProgrammedRepetitionWithoutWait;

      if (repetitionsUnit == TimePeriod.minute) {
        DateTime newDate = fromDate.add(const Duration(minutes: 1));
        nextProgrammedRepetitionWithoutWait = newDate.copyWith(second: 0, millisecond: 0, microsecond: 0);
      } else if (repetitionsUnit == TimePeriod.hour) {
        DateTime newDate = fromDate.add(const Duration(hours: 1));
        nextProgrammedRepetitionWithoutWait = newDate.copyWith(minute: 0, second: 0, millisecond: 0, microsecond: 0);
      } else if (repetitionsUnit == TimePeriod.day) {
        DateTime newDate = fromDate.add(const Duration(days: 1));
        nextProgrammedRepetitionWithoutWait = newDate.copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
      } else if (repetitionsUnit == TimePeriod.week) {
        DateTime newDate = fromDate.add(Duration(days: 8 - fromDate.weekday));
        nextProgrammedRepetitionWithoutWait = newDate.copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
        // Debug.log("nextProgrammedRepetitionWithoutWait: $nextProgrammedRepetitionWithoutWait. last: $last. date: $date");
      } else if (repetitionsUnit == TimePeriod.month) {
        DateTime newDate = fromDate;
        // ignore: curly_braces_in_flow_control_structures
        while (newDate.isSameMonth(fromDate)) newDate = newDate.add(const Duration(days: 1));
        nextProgrammedRepetitionWithoutWait = newDate.copyWith(hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
      } else if (repetitionsUnit == TimePeriod.year) {
        nextProgrammedRepetitionWithoutWait = DateTime(fromDate.year + 1);
      }

      if (nextProgrammedRepetitionWithoutWait != null && expectedNext.isBefore(nextProgrammedRepetitionWithoutWait)) {
        expectedNext = nextProgrammedRepetitionWithoutWait;
      }
    }

    if (startDate != null && (expectedNext.isBefore(startDate!))) {
      expectedNext = startDate!;
    }

    return weeklySchedule?.getNextDateIncluded(date: expectedNext) ?? expectedNext;
  }

  String get nameFormatted {
    String? retName = name?.trimAndSetNullIfEmpty.capitalizeFirstLetter();
    retName ??= description?.trimAndSetNullIfEmpty.capitalizeFirstLetter();

    const maxLength = 50;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }

  DateTime? get lastCompletionDate {
    if (completionDates.isNotEmpty) {
      List<DateTime> sortedCompletionDates = List.from(completionDates);
      sortedCompletionDates.sort((a, b) => a.compareTo(b));
      return sortedCompletionDates.last;
    }
    return null;
  }

  DateTime? get deadline => repetitionsUnit == TimePeriod.total ? finishDate : null;

  DateTime? get endDate => repetitionsUnit != TimePeriod.total ? finishDate : null;

  /// Algorithm to calculate the expected duration of a Thing, based on the minimum and maximum duration selected by the user.
  /// In the future it could use some statistics of some sort to adapt to the user's habits.
  Duration get expectedDuration => Duration(seconds: (((durationMin.inSeconds + durationMax.inSeconds) * 0.67).round()));

  /// Returns the urgency of the Thing (in minutes). Meaning how many minutes are left until the deadline from the given [date].
  /// The returned value will be negative if the deadline occurs after the given [date].
  /// If the deadline is null, it will return null.
  int? urgency(DateTime? date) {
    if (deadline == null) return null;
    date ??= DateTime.now();
    return date.difference(deadline!).inMinutes;
  }

  /// Returns the importance of the Thing, taking into account if the user has avoided the group of the Thing
  double importanceComputed(Set<String>? avoidedGroups) {
    if (avoidedGroups == null) return importance;
    return importance * (avoidedGroups.contains(groupId) ? 0.9 : 1);
  }

  int compareForSorting(ThingFS other, {DateTime? date}) {
    date ??= DateTime.now();

    // Prioritize those not fully finished
    int sortFinishState = (other.fullyFinished(date: date) ? -1 : 1).compareTo((fullyFinished(date: date) ? -1 : 1));
    if (sortFinishState != 0) return sortFinishState;
    // Prioritize those not temporally finished
    int sortTemporallyFinishState = (other.temporallyFinished(date: date) ? -1 : 1).compareTo((temporallyFinished(date: date) ? -1 : 1));
    if (sortTemporallyFinishState != 0) return sortTemporallyFinishState;
    // Prioritize those not blocked // Disabled because it is too much resource intensive
    // int sortBlockedState = (other.blocked(date: date) ? -1 : 1).compareTo((blocked(date: date) ? -1 : 1));
    // if (sortBlockedState != 0) return sortBlockedState;
    // Sort by last completion date
    int sortLastCompletionDate = (other.completionDates.lastOrNull ?? date).compareTo(completionDates.lastOrNull ?? date);
    if (sortLastCompletionDate != 0) return sortLastCompletionDate;
    // Sort by importance
    int sortImportance = other.importance.compareTo(importance);
    if (sortImportance != 0) return sortImportance;
    // Sort by deadline
    int sortDeadline = (other.urgency(date) ?? 1).compareTo(urgency(date) ?? 1);
    if (sortDeadline != 0) return sortDeadline;
    // Sort by duration
    int sortDuration = other.expectedDuration.compareTo(expectedDuration);
    if (sortDuration != 0) return sortDuration;
    // Sort by name
    int sortName = nameFormatted.compareTo(other.nameFormatted);
    if (sortName != 0) return sortName;

    // Fallback, just in case
    return id!.compareTo(other.id!);
  }

  //#endregion

  //#region STATUS Thing states checker

  // --- Readiness --- // Can they be done right now?

  /// Waiting for something (can NOT be done right now)
  /// This state is for Things that may be waiting for a start date to pass, or they may be waiting for a requirement to be met before they can begin.
  /// This stat may be used by fully completed Thing
  bool blocked({DateTime? date, DateTime? endAvailableTime, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing}) {
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserProvider.instance.user.remainingAvailableTime(date: date));
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    thingsThatAreRequiredByAnyOtherThing ??= getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    return (false || // Line just for code aesthetics
        (startDate != null && startDate!.isAfter(date)) ||
        (deletionDate != null && deletionDate!.isBefore(date)) ||
        (weeklySchedule != null && !weeklySchedule!.isDateIncluded(date)) ||
        !isThereEnoughTime(remainingAvailableDuration: endAvailableTime.difference(date)) ||
        (nextExecutionDate(date: date)?.isAfter(date) ?? false) ||
        fullyFinished(date: date) ||
        hasBeenRejectedRecently(date: date) ||
        hasUnfinishedRequirement(thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing, allDependencies: allDependencies, date: date) ||
        false); // Line just for code aesthetics
  }

  /// Ready to be started (can be done right now)
  /// This state is for Things that are ready to be done
  /// This stat may be used by Things that are not fully completed
  bool readyToDo({UserFS? user, DateTime? endAvailableTime, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies}) {
    return !blocked(date: date, endAvailableTime: endAvailableTime, allDependencies: allDependencies, allThings: allThings);
  }

  // --- Completion --- // How much of the Thing has been done?

  /// Nothing has been completed yet (has not been started)
  /// This state is for Things that have not yet begun. They may be waiting for the user to do them, a start date to pass, ...
  bool notStarted({DateTime? date}) => !completionDates.any((element) => element.isBefore(date ?? DateTime.now()));

  /// Started but not finished (temporally nor fully), partially completed (has been started and progress could be done now)
  /// This state is for Things that have been started but not finished. They may be waiting for the user to do them, a start date to pass, ...
  bool ongoing({DateTime? date}) => !notStarted(date: date) && !temporallyOrFullyFinished(date: date);

  /// Done, but not final (has been started and temporally completed but not finished forever)
  /// All the work that could be done until this point has been done (taking into account wait periods, repetitions, ...)
  bool temporallyFinished({DateTime? date}) {
    date ??= DateTime.now();
    if (completionDates.isEmpty) return false;
    if (startDate != null && startDate!.isAfter(date)) return false;

    DateTime? nextExecution = nextExecutionDate(date: date);

    if (nextExecution != null && nextExecution.isAfter(date)) {
      // Next execution planned after current date
      DateTime? last = lastCompletionDate;
      if (last != null) {
        // The Thing has been completed at least once
        if (last.isBefore(nextExecution)) {
          // The thing has been completed before the next planned execution date
          // Return true if the waiting period indicates that the next execution should wait after the current date or the Thing has been completed all the expected times on the time frame of the date
          return nextExecutionDateAfterWaitPeriod(date: date).isAfter(date) || hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: lastCompletionDate);
        }
      }
    }

    return false;
  }

  /// Final and never to be done again (has been fully completed)
  /// This state is for Things that have been fully completed and never should be required again. Those in this state should be ready to be archived/deleted or already deleted.
  bool fullyFinished({DateTime? date}) {
    date ??= DateTime.now();

    if (startDate != null && startDate!.isAfter(date)) return false;

    return false || // Line for code aesthetics
        (deleted(date: date)) ||
        (endDate != null && endDate!.isBefore(date)) ||
        (repetitionsUnit == TimePeriod.total && completionDates.length >= repetitions) ||
        false; // Line for code aesthetics
  }

  /// Is in the state of being "temporally finished" or "finished"
  bool temporallyOrFullyFinished({DateTime? date}) => temporallyFinished(date: date) || fullyFinished(date: date);

  /// The Thing has been deleted
  bool deleted({DateTime? date}) => deletionDate != null && deletionDate!.isBefore(date ?? DateTime.now());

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
      _collection(groupId: thing.groupId).doc(thing.id).set(thing).then((_) => Debug.logSuccessUpload("Thing updated (set): ${thing.toJson()}")).catchError((error) => Debug.logError("Failed to update (set) thing '${thing.id}'. ERROR: $error"));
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
        .then((_) => Debug.logSuccessUpload("Updated thing ${thing.id} to be soft deleted with date '$resultDeletionDate'"))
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

  void doAutomaticActions({required int daysFromFinalizedUntilSoftDeleted, required int daysFromSoftDeletedToPermanentlyDeleted, DateTime? date}) {
    date ??= DateTime.now();

    // Automatic deletion of finalized things
    if (deletionDate == null && fullyFinished(date: date)) {
      DateTime? timeToSoftDelete = lastCompletionDate?.add(Duration(days: daysFromFinalizedUntilSoftDeleted));
      if (timeToSoftDelete != null && timeToSoftDelete.isBefore(date)) {
        Debug.log("Soft deleting (automatically) finalized thing $this. time since finalized: ${date.difference(lastCompletionDate!).inDays} days.");
        deleteSoftSwitch(thing: this, forceDeleted: true);
        return;
      }
    }

    // Automatic permanent deleting of soft deleted things
    if (deletionDate != null) {
      DateTime? timeToPermanentlyDelete = deletionDate!.add(Duration(days: daysFromSoftDeletedToPermanentlyDeleted));
      if (timeToPermanentlyDelete.isBefore(date)) {
        Debug.log("Permanently deleting (automatically) thing $this. time since soft deleted: ${date.difference(deletionDate!).inDays} days.");
        deleteHard(thing: this);
        return;
      }
    }

  }

  static void completed({required ThingFS thing, DateTime? date}) {
    if (LoggedUserProvider.instance.user.activeThing == thing.id) {
      UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
    }
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.add(date ?? DateTime.now());
    completionDates.sort();
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toJson();
    _thingDocReference(thingReference: thing.asRef())
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with dates '$completionDates'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with dates '$completionDates': $error"));
  }

  static void removeCompleted({required ThingFS thing, required DateTime date}) {
    List<DateTime> completionDates = [...thing.completionDates];
    completionDates.remove(date);
    Map<String, dynamic> thingJson = ThingFS(groupId: thing.groupId, id: thing.id, completionDates: completionDates).toJson();
    _thingDocReference(thingReference: thing.asRef())
        .update({
          "completionDates": thingJson["completionDates"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to be completed with completed date removed '$date'"))
        .catchError((error) => Debug.logError("Failed to update thing to be completed with completed date removed '$date': $error"));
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

  static void durationChange({required ThingRef thingReference, required Duration durationMin, required Duration durationMax}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, durationMin: durationMin, durationMax: durationMax).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "durationMin": thingJson["durationMin"],
          "durationMax": thingJson["durationMax"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min"))
        .catchError((error) => Debug.logError("Failed to update thing have min duration of '${durationMin.inMinutes}'min and a max duration of '${durationMax.inMinutes}'min: $error"));
  }

  static void importanceChange({required ThingRef thingReference, required double importance}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, importance: importance).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "priority": null,
          "importance": thingJson["importance"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have an importance of '$importance'"))
        .catchError((error) => Debug.logError("Failed to update thing to have an importance of '$importance': $error"));
  }

  static void scheduleChange({required ThingRef thingReference, required ScheduleData? schedule}) {
    Map<String, dynamic> thingJson = ThingFS(groupId: thingReference.groupId, id: thingReference.thingId, startDate: schedule?.start, weeklySchedule: schedule?.weeklySchedule).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "startDate": thingJson["startDate"],
          "weeklySchedule": thingJson["weeklySchedule"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a schedule of '$schedule'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a schedule of '$schedule': $error"));
  }

  static void frequencyChange({required ThingRef thingReference, required FrequencyData frequency}) {
    Map<String, dynamic> thingJson = ThingFS(
      groupId: thingReference.groupId,
      id: thingReference.thingId,
      repetitionsUnit: frequency.repetitionsUnit,
      waitUnit: frequency.waitUnit,
      repetitions: frequency.repetitions,
      wait: frequency.wait,
      finishDate: frequency.finishDate,
    ).toJson();
    _thingDocReference(thingReference: thingReference)
        .update({
          "repetitionsUnit": thingJson["repetitionsUnit"],
          "waitUnit": thingJson["waitUnit"],
          "repetitions": thingJson["repetitions"],
          "wait": thingJson["wait"],
          "finishDate": thingJson["finishDate"],
        })
        .then((_) => Debug.logSuccessUpload("Updated thing to have a frequency of '$frequency'"))
        .catchError((error) => Debug.logError("Failed to update thing to have a frequency of '$frequency': $error"));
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

  static List<ThingFS> thingsSearch({required String searchText, Set<ThingFS>? things, int limit = 20}) {
    // Old: when things were searched in the database
    // // SEARCH INFO: https://stackoverflow.com/a/68226813/7927429
    // String filteredSearchText = searchText.trim();
    // if (filteredSearchText.isNullOrEmpty) return {};
    // return await _thingsInGroupQuery(groupId: groupId)
    //     // .where("deletionDate", isNull: true)
    //     .where("name", isGreaterThanOrEqualTo: filteredSearchText)
    //     .where("name", isLessThanOrEqualTo: "$filteredSearchText\uf7ff")
    //     .future();

    things ??= LoggedUserProvider.instance.things;
    // Set<ThingFS> choicesThings = includeDeleted ? LoggedUserProvider.instance.things : LoggedUserProvider.instance.thingsNotDeleted;

    // Set<ThingFS> choicesThings =
    //   include == ThingStatus.active
    //     ? LoggedUserProvider.instance.thingsNotCompleted
    //     : (
    //         include == ThingStatus.completed
    //             ? LoggedUserProvider.instance.thingsNotDeleted
    //             : LoggedUserProvider.instance.things
    //     );

    List<ExtractedResult<ThingFS>> results = extractTop<ThingFS>(
      query: searchText,
      limit: limit,
      choices: things.toList(growable: false),
      getter: (thing) => "${thing.name?.toLowerCase()} ${thing.description?.toLowerCase()}",
      cutoff: 35, // out of 100 (?) - the higher the more accurate but less results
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
