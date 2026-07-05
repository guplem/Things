// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/widgets.dart";
import "package:intl/intl.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/frequency/frequency_data.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/group_avoidance_type.dart";

// MANDATORY PART
part "thing_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(
  discriminatorValue: "Thing",
) // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class ThingFS extends FirestoreDocument with ThingFSMappable {
  @MappableField(key: "groupId")
  final String groupId; // Not stored in database, only for use in the front-end
  @MappableField(key: "name")
  final String? name;
  @MappableField(key: "description")
  final String? description;
  @MappableField(key: "completionDates")
  final List<DateTime> completionDates;
  @MappableField(key: "deletionDate")
  final DateTime? deletionDate;
  @MappableField(key: "startDate")
  final DateTime? startDate;

  /// Can act as the endDate or the deadline of the Thing. So, while accessing data, use those instead. However, the data should be saved in this value (finishDate).
  @MappableField(key: "finishDate")
  final DateTime? finishDate;
  @MappableField(key: "weeklySchedule")
  final WeeklySchedule? weeklySchedule;
  @MappableField(key: "importance")
  final double importance;
  @MappableField(key: "needs")
  final Set<String> needs;
  @MappableField(key: "lastRejection")
  final DateTime? lastRejection;
  @MappableField(key: "durationMin")
  final Duration durationMin;
  @MappableField(key: "durationMax")
  final Duration durationMax;

  /// How many times should be done - repetitions per given unit
  @MappableField(key: "repetitions")
  final int repetitions;

  /// The time period in which it should be done [repetitions] times
  @MappableField(key: "repetitionsUnit")
  final TimePeriod repetitionsUnit;

  /// How much time in seconds, after it is completed, must pass before it can be recommended again
  @MappableField(key: "wait")
  final int wait;

  /// The time period which should be waited [wait] times to recommend again
  @MappableField(key: "waitUnit")
  final TimePeriod waitUnit;

  /// The required Things to be done before this Thing can be done
  @MappableField(key: "dependencies")
  final Set<Dependency> dependencies;

  /// The last time this Thing updated its dependants
  @MappableField(key: "lastUpdateOfDependants")
  final DateTime? lastUpdateOfDependants;

  /// The last time this Thing was updated (any field modification)
  @MappableField(key: "updateDate")
  final DateTime? updateDate;

  ThingFS({
    super.id,
    super.creationId,
    required this.groupId,
    this.name,
    this.description,
    this.completionDates = const [],
    this.deletionDate,
    this.startDate,
    this.finishDate,
    this.weeklySchedule,
    this.importance = 2 / 3,
    this.needs = const {},
    this.lastRejection,
    this.durationMin = Duration.zero,
    this.durationMax = const Duration(minutes: 5),
    this.repetitions = 1,
    this.repetitionsUnit = TimePeriod.total,
    this.wait = 0,
    this.waitUnit = TimePeriod.day,
    this.dependencies = const {},
    this.lastUpdateOfDependants,
    this.updateDate,
  });

  @override
  String? getInvalidErrors(BuildContext context) {
    if (name.trimAndSetNullIfEmpty == null && description.trimAndSetNullIfEmpty == null) return localizedText(context).nameOrDescriptionRequired;
    if (hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished) return localizedText(context).incompatibleDependenciesError;
    if (hasCircularDependencies) return localizedText(context).circularDependenciesError;
    return null;
  }

  @override
  List<String> get parentDocumentIds => [groupId];

  ThingRef asRef() => ThingRef(thingId: id!, groupId: groupId);

  /// The Things that this Thing depends on, obtained using the [dependencies] IDs.
  ///
  /// **Performance optimization:**
  /// Uses a Map lookup for O(1) access per dependency instead of O(n) iteration.
  /// Previous implementation used `allThings.any()` + `allThings.firstWhere()` which was O(n×m)
  /// where n = number of things and m = number of dependencies.
  /// Current implementation is O(n + m) - single pass to build lookup map, then O(1) per dependency.
  Map<Dependency, ThingFS> dependenciesThings({Set<ThingFS>? allThings}) {
    allThings ??= ThingRepository().rawData;

    // Create a lookup map for O(1) access instead of O(n) iteration per dependency
    final Map<String, ThingFS> thingLookup = {
      for (final thing in allThings)
        if (thing.id != null) thing.id!: thing,
    };

    final Map<Dependency, ThingFS> found = {};
    for (final Dependency dependency in dependencies) {
      final ThingFS? thing = thingLookup[dependency.thingId];
      if (thing != null) {
        found[dependency] = thing;
      }
    }

    Debug.logWarningIf(
      found.length != dependencies.length,
      "Some dependencies were not found in the ThingRepository. Maybe the user has lost access or have been deleted.\nMissing dependencies (${dependencies.length - found.length}): ${dependencies.where((dependency) => !found.containsKey(dependency)).map((dependency) => dependency.thingId).toList()}",
      asAssertionInDevelopment: false,
    );
    return found;
  }

  /// The Things that depend on this Thing, obtained using the [dependencies] IDs.
  ///
  /// ⚠️ **Warning:** This method is resource intensive and should be used with caution.
  /// It iterates through all things and their dependencies.
  ///
  /// Returns a Map where each key is a Dependency with `dependantThingId` set for uniqueness.
  /// Returns `null` if this Thing has no id or if allThings is empty.
  ///
  /// **Optimization:** Added early return when `id` is null to avoid unnecessary iteration.
  Map<Dependency, ThingFS>? dependantsOfThing({Set<ThingFS>? allThings}) {
    allThings ??= ThingRepository().rawData;
    if (allThings.isEmpty) return null;

    // Early return optimization: skip iteration if this Thing has no id
    final String? thisId = id;
    if (thisId == null) return null;

    final Map<Dependency, ThingFS> found = {};
    for (final ThingFS thing in allThings) {
      for (final Dependency dependency in thing.dependencies) {
        if (dependency.thingId == thisId) {
          // Create a new Dependency with dependantThingId set to ensure uniqueness in the Map
          final Dependency uniqueDependency = dependency.copyWith(dependantThingId: thing.id);
          found[uniqueDependency] = thing;
        }
      }
    }
    return found;
  }

  /// Checks if there are circular dependencies with this Thing's dependencies.
  /// Perform DFS from each dependency to see if it eventually returns to this ThingFS.
  /// This method is resource intensive and should be used with caution.
  bool get hasCircularDependencies {
    // Cache all Things by their IDs for quick lookup
    final thingCache = {for (final thing in ThingRepository().rawData) thing.id: thing};

    // Definition of the method "Depth First Search" to detect cycles
    bool depthFirstSearch(ThingFS currentThing, String targetId, Set<String> visitedIds) {
      // If we return to the target node, a cycle is detected
      if (currentThing.id == targetId) return true;
      // If the node is null or already visited, no cycle is detected
      if (currentThing.id == null || visitedIds.contains(currentThing.id)) return false;
      // Mark the node as visited
      visitedIds.add(currentThing.id!);
      // Recursively visit all dependencies
      for (var dependency in currentThing.dependencies) {
        final dependentThing = thingCache[dependency.thingId];
        if (dependentThing != null && depthFirstSearch(dependentThing, targetId, visitedIds)) {
          return true;
        }
      }
      return false;
    }

    // Check for cycles starting from each dependency
    for (var dependency in dependencies) {
      final dependentThing = thingCache[dependency.thingId];
      if (dependentThing != null && depthFirstSearch(dependentThing, id!, <String>{})) {
        return true;
      }
    }
    return false;
  }

  /// Checks if any dependencies require full completion from a thing that can never be fully completed
  /// This happens when a dependency is set to FinishedStatus.fullyFinished but depends on a thing with periodic repetitions
  /// Returns a map of the problematic dependencies and their associated things
  Map<Dependency, ThingFS> getDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished({Set<ThingFS>? allThings}) {
    allThings ??= ThingRepository().rawData;
    Map<Dependency, ThingFS> dependenciesThings = this.dependenciesThings(allThings: allThings);
    var problematic = <Dependency, ThingFS>{};

    for (var entry in dependenciesThings.entries) {
      Dependency dependency = entry.key;
      ThingFS dependentThing = entry.value;

      if (dependency.completionCriteria == FinishedStatus.fullyFinished) {
        // Check if the thing can never be fully completed (has periodic repetitions)
        if (dependentThing.isInfinite) {
          problematic[dependency] = dependentThing;
        }
      }
    }

    return problematic;
  }

  /// Returns true if any dependency requires full completion from a thing that can never be fully completed
  bool get hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished =>
      getDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished().isNotEmpty;

  /// Checks if this thing will block any dependants that require it to be fully completed
  /// This happens when this thing has periodic repetitions but some dependants require it to be fully finished
  /// Returns a map of the problematic dependants and their associated things
  Map<Dependency, ThingFS> getDependantsBlockedBecauseRequireThisThingToBeFullyFinished({Set<ThingFS>? allThings}) {
    var problematic = <Dependency, ThingFS>{};

    // Only check if this thing has periodic repetitions
    if (isInfinite) {
      allThings ??= ThingRepository().rawData;
      Map<Dependency, ThingFS> dependants = dependantsOfThing(allThings: allThings) ?? {};

      for (var entry in dependants.entries) {
        Dependency dependency = entry.key;
        ThingFS dependantThing = entry.value;

        if (dependency.completionCriteria == FinishedStatus.fullyFinished) {
          problematic[dependency] = dependantThing;
        }
      }
    }

    return problematic;
  }

  /// Returns true if this thing will block any dependants that require it to be fully completed
  bool get hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished => getDependantsBlockedBecauseRequireThisThingToBeFullyFinished().isNotEmpty;

  /// The method performs two main actions:
  ///  - Soft deletes finalized items after a certain period
  ///  - Permanently deletes soft-deleted items after another period
  ///
  /// These actions are performed automatically based on time conditions
  Future<void> processThingDeletionStages({
    required int daysFromFinalizedUntilSoftDeleted,
    required int daysFromSoftDeletedToPermanentlyDeleted,
    DateTime? date,
  }) async {
    date ??= DateTime.now();

    // Automatic deletion of finalized things
    if (deletionDate == null && fullyFinished(date: date)) {
      DateTime? timeToSoftDelete = lastCompletionDate?.add(Duration(days: daysFromFinalizedUntilSoftDeleted));
      if (timeToSoftDelete != null && timeToSoftDelete.isBefore(date)) {
        Debug.log("Soft deleting (automatically) finalized thing $this. time since finalized: ${date.difference(lastCompletionDate!).inDays} days.");
        await ThingRepository().deleteSoftSwitch(thing: this, forceDeleted: true);
        return;
      }
    }

    // Automatic permanent deleting of soft deleted things
    if (deletionDate != null) {
      DateTime? timeToPermanentlyDelete = deletionDate!.add(Duration(days: daysFromSoftDeletedToPermanentlyDeleted));
      if (timeToPermanentlyDelete.isBefore(date)) {
        Debug.log("Permanently deleting (automatically) thing $this. time since soft deleted: ${date.difference(deletionDate!).inDays} days.");
        await ThingRepository().deleteHard(parentDocumentIds: [groupId], documentIds: {id!});
        return;
      }
    }
  }

  bool isThereEnoughTime({required Duration? remainingAvailableDuration}) {
    if (remainingAvailableDuration == null || remainingAvailableDuration.inSeconds < 1) return true;
    bool? enough = durationMin.inSeconds < remainingAvailableDuration.inSeconds;
    return enough;
  }

  bool hasUnfinishedDependency({required DateTime date, Set<ThingFS>? allThings}) {
    Map<Dependency, ThingFS> dep = {...dependenciesThings(allThings: allThings)};
    dep.removeWhere((dependency, thing) {
      return dependency.isCompleted(date: date, requiredThing: thing);
    });
    return dep.isNotEmpty;
  }

  bool hasBeenRejectedRecently({DateTime? date}) {
    if (lastRejection == null) return false;
    date ??= DateTime.now();
    if (lastRejection!.isAfter(date)) return false; // Should not be possible... but just in case...
    DateTime limitDateTime = date.subtract(const Duration(minutes: 15));
    if (lastRejection!.isAfter(limitDateTime)) return true;
    return false;
  }

  bool hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate({DateTime? date}) {
    date ??= DateTime.now();

    List<DateTime> completionsInTimeFrame = [];
    if (repetitionsUnit == TimePeriod.total) {
      completionsInTimeFrame = completionDates;
    } else if (repetitionsUnit == TimePeriod.minute) {
      completionsInTimeFrame = completionDates
          .where((completionDate) => completionDate.isSameDay(date) && completionDate.hour == date!.hour && completionDate.minute == date.minute)
          .toList();
    } else if (repetitionsUnit == TimePeriod.hour) {
      completionsInTimeFrame = completionDates
          .where((completionDate) => completionDate.isSameDay(date) && completionDate.hour == date!.hour)
          .toList();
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

    // Time-based units (hour, minute) mean absolute elapsed time, so a plain
    // Duration is correct even across a daylight-saving change.
    if (waitUnit == TimePeriod.hour) {
      return lastCompletion.add(Duration(hours: wait));
    } else if (waitUnit == TimePeriod.minute) {
      return lastCompletion.add(Duration(minutes: wait));
    }

    // Day-based units (day, week, month, year) mean "the same time of day, N
    // calendar days later". Adding a Duration of days would drift the wall-clock
    // time by an hour whenever the span crosses a daylight-saving change, so we
    // rebuild the DateTime from calendar fields instead: the constructor
    // normalizes the day overflow into later months and re-resolves the local
    // offset, keeping the original time of day in every timezone.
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

    return DateTime(
      lastCompletion.year,
      lastCompletion.month,
      lastCompletion.day + days,
      lastCompletion.hour,
      lastCompletion.minute,
      lastCompletion.second,
      lastCompletion.millisecond,
      lastCompletion.microsecond,
    );
  }

  DateTime? nextExecutionDate({DateTime? date}) {
    date ??= DateTime.now();

    // Check if it is fully completed
    bool fullyCompleted = false;
    if (repetitionsUnit != TimePeriod.total) {
      fullyCompleted = endDate?.isBefore(date) ?? false;
    } else if (repetitionsUnit == TimePeriod.total) {
      fullyCompleted = repetitions <= completionDates.length;
    }
    if (fullyCompleted) return null;

    bool completedTimeFrame = hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: date);

    DateTime? last = lastCompletionDate;
    DateTime expectedNext = last != null ? nextExecutionDateAfterWaitPeriod(date: last) : date;

    if (completedTimeFrame) {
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

  // FrequencyData scope to centralize recurrence/periodic logic
  // Only for temporal use within this class to avoid code duplication
  FrequencyData get _frequencyDataScope =>
      FrequencyData(repetitions: repetitions, repetitionsUnit: repetitionsUnit, wait: wait, waitUnit: waitUnit, finishDate: finishDate);

  /// Returns true if the Thing is expected to be done more than once.
  bool get isRecurrent => _frequencyDataScope.isRecurrent;

  /// Returns true if the Thing repeats over calendar time intervals.
  bool get isInfinite => _frequencyDataScope.isInfinite;

  /// Algorithm to calculate the expected duration of a Thing, based on the minimum and maximum duration selected by the user.
  /// In the future it could use some statistics of some sort to adapt to the user's habits.
  Duration get expectedDuration => Duration(seconds: ((durationMin.inSeconds + ((durationMax.inSeconds - durationMin.inSeconds) * 0.67)).round()));

  /// Returns the urgency of the Thing (in minutes). Meaning how many minutes are left until the deadline from the given [date].
  /// The returned value will be negative if the deadline occurs after the given [date].
  /// If the deadline is null, it will return null.
  int? urgency(DateTime? date) {
    if (deadline == null) return null;
    date ??= DateTime.now();
    return date.difference(deadline!).inMinutes;
  }

  /// Returns the importance of the Thing, taking into account if the user has avoided the group of the Thing
  /// and the avoidance type setting.
  double importanceComputed(Set<String>? avoidedGroups, {GroupAvoidanceType avoidanceType = GroupAvoidanceType.deprioritize}) {
    if (avoidedGroups == null || !avoidedGroups.contains(groupId)) return importance;

    switch (avoidanceType) {
      case GroupAvoidanceType.deprioritize:
        return importance * 0.9;
      case GroupAvoidanceType.avoid:
        return importance * 0.01;
      case GroupAvoidanceType.completelyAvoid:
        // Things from completely avoided groups are filtered out before scoring.
        // This value is a safe fallback in case one reaches this branch.
        return 0.0;
    }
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

  //#region STATUS Thing states checker

  // --- Readiness --- // Can they be done right now?

  /// Reason why it is waiting for something (can NOT be done right now)
  /// If there is a reason, it returns a non-null String (which may be empty if no context is provided)
  /// See [blocked] for more information
  String? blockedReason({required BuildContext? context, DateTime? date, DateTime? endAvailableTime, Set<ThingFS>? allThings}) {
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date));
    allThings ??= ThingRepository().rawData;

    if ((startDate != null && startDate!.isAfter(date))) {
      return context != null ? localizedText(context).thingBlockedByStartDate(DateFormat.yMMMMd().add_Hm().format(startDate!.toLocal())) : "";
    }
    if ((deletionDate != null && deletionDate!.isBefore(date))) {
      return context != null ? localizedText(context).thingBlockedByDeletion : "";
    }
    if ((weeklySchedule != null && !weeklySchedule!.isDateIncluded(date))) {
      return context != null ? localizedText(context).thingBlockedBySchedule : "";
    }
    if (!isThereEnoughTime(remainingAvailableDuration: endAvailableTime.difference(date))) {
      return context != null ? localizedText(context).thingBlockedByTime : "";
    }
    if ((nextExecutionDate(date: date)?.isAfter(date) ?? false)) {
      return context != null ? localizedText(context).thingBlockedByNextExecution : "";
    }
    if (fullyFinished(date: date)) {
      return context != null ? localizedText(context).thingBlockedByCompletion : "";
    }
    if (hasBeenRejectedRecently(date: date)) {
      return context != null ? localizedText(context).thingBlockedByRecentRejection : "";
    }
    if (hasUnfinishedDependency(date: date, allThings: allThings)) {
      return context != null ? localizedText(context).thingBlockedByDependency : "";
    }

    return null;
  }

  /// Waiting for something (can NOT be done right now)
  /// This state is for Things that may be waiting for a start date to pass, or they may be waiting for a requirement (dependency Thing) to be completed before they can begin.
  /// This stat may be used by fully completed Thing
  /// See [blockedReason] for more information
  bool blocked({DateTime? date, DateTime? endAvailableTime, Set<ThingFS>? allThings}) {
    return blockedReason(context: null, date: date, endAvailableTime: endAvailableTime, allThings: allThings) !=
        null; // Do not trim to avoid double computation
  }

  /// Impossible to do because there is an unmet need.
  ///
  /// This state is for Things that are impossible to be done. They have a need that is not met (covered) by the user right now.
  /// This stat may be used by Things that are not fully completed.
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
  /// [validNeedIds] is an optional set of valid Need IDs from the Group definition.
  /// If a Need ID in this Thing is not in [validNeedIds] (ghost need), it is ignored.
  bool impossibleToDo({Map<String, Set<String>>? unmetNeeds, Set<String>? validNeedIds}) {
    if (unmetNeeds == null || needs.isEmpty) return false;

    // Get unmet needs for this Thing's group
    final Set<String>? groupUnmetNeeds = unmetNeeds[groupId];
    if (groupUnmetNeeds == null || groupUnmetNeeds.isEmpty) return false;

    // Check if any of this Thing's needs are unmet
    for (final String needId in needs) {
      // Ghost need handling: if validNeedIds is provided, only check needs that exist in the Group
      if (validNeedIds != null && !validNeedIds.contains(needId)) {
        // This is a ghost need (doesn't exist in group), treat it as non-existent (ignore it)
        continue;
      }

      if (groupUnmetNeeds.contains(needId)) {
        return true;
      }
    }

    return false;
  }

  /// Ready to be started (can be done right now)
  /// This state is for Things that are ready to be done
  /// This stat may be used by Things that are not fully completed
  bool readyToDo({
    Map<String, Set<String>>? unmetNeeds,
    Set<String>? validNeedIds,
    DateTime? endAvailableTime,
    DateTime? date,
    Set<ThingFS>? allThings,
  }) {
    return !blocked(date: date, endAvailableTime: endAvailableTime, allThings: allThings) &&
        !impossibleToDo(unmetNeeds: unmetNeeds, validNeedIds: validNeedIds);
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
          return nextExecutionDateAfterWaitPeriod(date: date).isAfter(date) ||
              hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: lastCompletionDate);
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
}
