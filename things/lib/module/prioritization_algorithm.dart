import "dart:math";

import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_start.dart";
import "package:things/router/app_router.dart";

/// Algorithm for selecting the best Thing to work on based on importance,
/// urgency, duration, and other prioritization factors.
class PrioritizationAlgorithm {
  /// Returns the best Thing to work on from the available things.
  ///
  /// The algorithm prioritizes Things in the following order:
  /// 1. **Importance**: Things with highest importance (including inherited importance from dependants)
  /// 2. **Urgency**: Among equally important Things, prefer those with closer deadlines
  /// 3. **Duration**: Among equally urgent Things, prefer longer-duration tasks (or shorter if [preferShortDuration] is true)
  /// 4. **Rejection history**: Among equal duration Things, prefer those rejected longest ago
  ///
  /// When [preferShortDuration] is true, the algorithm prefers shorter tasks to help
  /// build momentum at the start of a session. This helps overcome inertia by starting
  /// with a quick win. Default is false (prefer longer tasks).
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
  ///
  /// **Performance optimizations:**
  /// - Pre-computes importance map outside filter loops to avoid O(n²) complexity
  /// - Caches urgency and duration values to avoid repeated method calls
  /// - Uses early returns when a single candidate remains after each filtering stage
  static ThingFS? getBest({
    Set<ThingFS>? allThings,
    Set<ThingFS>? avoidSelecting,
    DateTime? date,
    Duration? availableTime,
    Set<String>? avoidedGroups,
    GroupAvoidanceType? groupAvoidanceType,
    Map<String, Set<String>>? unmetNeeds,
    double? minimumImportance,
    bool preferShortDuration = false,
  }) {
    allThings ??= ThingRepository().rawData;
    avoidSelecting ??= {};
    date ??= DateTime.now();
    availableTime ??= LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date);
    avoidedGroups ??= LoggedUserService().userNotifier.value?.avoidedGroups ?? {};
    groupAvoidanceType ??= LoggedUserService().userNotifier.value?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize;
    minimumImportance ??= LoggedUserService().userNotifier.value?.minimumImportanceRequired ?? 0.0;

    // For each Thing, calculate the importance of the Thing, considering the importance of the Things that are dependent on it
    Map<ThingFS, double> importanceMap = {};
    for (ThingFS thing in allThings) {
      importanceMap[thing] = thing.importanceComputed(avoidedGroups, avoidanceType: groupAvoidanceType);
      Map<Dependency, ThingFS> dependencyMap = thing.dependenciesThings(allThings: allThings);
      for (MapEntry<Dependency, ThingFS> entry in dependencyMap.entries) {
        ThingFS? requiredThing = entry.value;
        Dependency dependency = entry.key;
        if (!dependency.isCompleted(date: date, requiredThing: requiredThing)) {
          final double importanceComputed = thing.importanceComputed(avoidedGroups, avoidanceType: groupAvoidanceType);
          if (importanceMap[requiredThing] == null || importanceMap[requiredThing]! < importanceComputed) {
            importanceMap[requiredThing] = importanceComputed;
          }
        }
      }
    }

    // Filter the Things that can be done at the given date
    List<ThingFS> filteredThings = getThingsToDo(
      endAvailableTime: date.add(availableTime),
      thingsToFilter: allThings.toSet(),
      date: date,
      includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      allThings: allThings,
      unmetNeeds: unmetNeeds,
      minimumImportance: minimumImportance,
      avoidedGroups: avoidedGroups,
      groupAvoidanceType: groupAvoidanceType,
    ).toList();

    // Remove things we want to avoid selecting
    filteredThings = filteredThings.where((thing) => !avoidSelecting!.contains(thing)).toList();

    if (filteredThings.isEmpty) return null;

    // ── Optimization: Pre-compute importance map for filtered things only ──
    // This computation was previously done inside the filter loop, causing O(n²) complexity.
    // Now we build a single map lookup O(n) and use it for O(1) access during filtering.
    final Map<ThingFS, double> importanceMapOfFilteredThings = {
      for (final ThingFS thing in filteredThings)
        thing: importanceMap[thing] ?? thing.importanceComputed(avoidedGroups, avoidanceType: groupAvoidanceType),
    };

    // Compute max importance once, outside the filter loop
    final double maxImportanceAmongThings = importanceMapOfFilteredThings.values.reduce(max);

    // Keep only Things with the highest importance
    filteredThings = filteredThings.where((thing) {
      return importanceMapOfFilteredThings[thing] == maxImportanceAmongThings;
    }).toList();

    // Early return if only one thing remains after importance filtering
    if (filteredThings.length == 1) return filteredThings.first;

    //*************// Key comparisons - properties of the Thing that are essential //*************//

    // DEADLINE - Pre-compute urgency values to avoid repeated calls
    final Map<ThingFS, int?> urgencyCache = {for (final thing in filteredThings) thing: thing.urgency(date)};
    Set<ThingFS> urgentThings = {};
    int? maxUrgency;
    for (final ThingFS thing in filteredThings) {
      final int? urgency = urgencyCache[thing];
      if (urgency == null) continue;
      if (maxUrgency == null || urgency > maxUrgency) {
        maxUrgency = urgency;
        urgentThings = {thing};
      } else if (maxUrgency == urgency) {
        urgentThings.add(thing);
      }
    }
    if (urgentThings.length == 1) return urgentThings.first;

    // DURATION - Pre-compute duration values
    // When preferShortDuration is true (e.g., first thing in session), prefer shorter tasks
    // to build momentum. Otherwise, prefer longer tasks to tackle them early.
    final List<ThingFS> toSortByDuration = urgentThings.isEmpty ? filteredThings : urgentThings.toList();
    final Map<ThingFS, int> durationCache = {for (final thing in toSortByDuration) thing: thing.expectedDuration.inSeconds};
    Set<ThingFS> selectedByDuration = {};
    int? targetDuration;
    for (final ThingFS thing in toSortByDuration) {
      final int duration = durationCache[thing]!;
      if (targetDuration == null) {
        targetDuration = duration;
        selectedByDuration = {thing};
      } else if (preferShortDuration ? duration < targetDuration : duration > targetDuration) {
        // If preferShortDuration: pick shorter; otherwise pick longer
        targetDuration = duration;
        selectedByDuration = {thing};
      } else if (targetDuration == duration) {
        selectedByDuration.add(thing);
      }
    }
    if (selectedByDuration.length == 1) return selectedByDuration.first;

    final List<ThingFS> remainingThings = [...selectedByDuration];

    //*************// Averaged comparisons - properties of the Thing that are not critical but might help with the sort //*************//
    remainingThings.sort((a, b) {
      int sortingValue = 0;
      int sortingElements = 0;

      // DATE REJECTION
      sortingValue += (a.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        b.lastRejection ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
      sortingElements++;

      // Add here other things to sort by
      // ...

      return (sortingValue / sortingElements).round();
    });

    return remainingThings.firstOrNull;
  }

  /// Returns a list of the things, in order, predicted to be done by the user during the session
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
  static List<ThingFS> getSchedule({
    Set<String>? avoidedGroups,
    Set<ThingFS>? thingsToSchedule,
    DateTime? start,
    Map<String, Set<String>>? unmetNeeds,
    double? minimumImportance,
    required DateTime endOfAvailableTime,
  }) {
    thingsToSchedule ??= PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false, minimumImportance: minimumImportance);
    Set<ThingFS> unalteredThingsToSchedule = {...thingsToSchedule};
    Map<String, ThingFS> unalteredThingsMap = {for (ThingFS thing in unalteredThingsToSchedule) thing.id!: thing};
    start ??= DateTime.now();

    // Build a lookup map for valid need IDs per group (for ghost need handling)
    final Map<String, Set<String>> validNeedIdsByGroup = _buildValidNeedIdsByGroup();

    // Ensure that thingsToSchedule does not contain duplicated data
    Debug.logWarningIf(thingsToSchedule.map((e) => e.id).toSet().length != thingsToSchedule.length, "Duplicated elements in thingsToSchedule.");

    Duration remainingTime = endOfAvailableTime.difference(start);

    Set<ThingFS> cannotBeDoneNext = {};
    List<ThingFS> scheduledThings = [];
    DateTime thingStart = start;
    int iterations = 0;
    const int maxIterations = 25;

    while (remainingTime.inMinutes > 0 && iterations <= maxIterations) {
      iterations++;
      ThingFS? bestThing = getBest(
        allThings: thingsToSchedule,
        avoidSelecting: cannotBeDoneNext,
        availableTime: remainingTime,
        date: thingStart,
        avoidedGroups: avoidedGroups,
        minimumImportance: minimumImportance,
        unmetNeeds: unmetNeeds,
      );

      if (bestThing == null) {
        DateTime? newNewlyAvailableThingAt = _momentAtWhichTheNextThingBecomesAvailable(things: thingsToSchedule, after: thingStart);
        DateTime? newlyAvailableThingAt;
        newlyAvailableThingAt = newNewlyAvailableThingAt;
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt.add(const Duration(minutes: 1));
          remainingTime = endOfAvailableTime.difference(thingStart);
          Debug.logDev(signature: "📅 ", messageColor: ColorsConsole.blue, "Next thing available with remaining time: $remainingTime");
        } else {
          Debug.logDev(signature: "📅 ", messageColor: ColorsConsole.white, "No more things to schedule.");
          // Nothing else can be added to the schedule
          break;
        }
      } else {
        final Set<String>? validNeedIds = validNeedIdsByGroup[bestThing.groupId];
        if (!bestThing.readyToDo(
          date: thingStart,
          endAvailableTime: endOfAvailableTime,
          allThings: thingsToSchedule,
          unmetNeeds: unmetNeeds,
          validNeedIds: validNeedIds,
        )) {
          cannotBeDoneNext.add(bestThing);
        } else if (bestThing.isThereEnoughTime(remainingAvailableDuration: remainingTime)) {
          scheduledThings.add(bestThing);
          remainingTime -= bestThing.expectedDuration;
          thingsToSchedule.remove(bestThing);
          DateTime nextCompletion = thingStart.add(bestThing.expectedDuration);
          thingsToSchedule.add(bestThing.copyWith(completionDates: [...bestThing.completionDates, nextCompletion]));
          cannotBeDoneNext.clear();
          thingStart = thingStart.add(bestThing.expectedDuration);

          // Debug.logDev(signature: "📅 ", messageColor: ColorsConsole.green, 'Scheduled: "${bestThing.id}", remaining time: $remainingTime\nThings left to schedule: ${thingsToSchedule.map((e) => e.id).toList().join(", ")}');
        }
      }
    }
    Debug.logWarningIf(
      iterations >= maxIterations,
      "Exited schedule loop after $iterations iterations to avoid infinite loop. Something did probably go wrong.",
    );

    return scheduledThings.map((e) => unalteredThingsMap[e.id]!).toList();
  }

  /// Builds a map of Group ID to valid Need IDs for ghost need handling.
  static Map<String, Set<String>> _buildValidNeedIdsByGroup() {
    final Map<String, Set<String>> result = {};
    for (final GroupFS group in GroupRepository().rawData) {
      if (group.id != null) {
        result[group.id!] = group.needIds;
      }
    }
    return result;
  }

  /// Sets up a new active Thing for the logged user.
  /// If the user has [UserFS.startSessionWithShortTask] enabled and there is no
  /// currently active Thing, a short task will be preferred to help build momentum.
  static void updateActiveThing(BuildContext context, {Duration? remainingTime, bool isFirstThingInSession = false}) {
    remainingTime ??= LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: DateTime.now());
    int availableTimeInSeconds = remainingTime.inSeconds;
    if (availableTimeInSeconds <= 0) {
      showSessionStartFlow(context);
    } else {
      // Determine if we should prefer a short task for the first thing in the session.
      // This happens when:
      // 1. The user has startSessionWithShortTask enabled
      // 2. There is no currently active thing (this is the first selection)
      final bool startWithShortTask = LoggedUserService().userNotifier.value?.startSessionWithShortTask ?? true;
      final bool preferShortDuration = startWithShortTask && isFirstThingInSession;

      ThingFS? selectedThing = PrioritizationAlgorithm.getBest(
        availableTime: Duration(seconds: availableTimeInSeconds),
        preferShortDuration: preferShortDuration,
      );
      if (selectedThing != null) {
        UserRepository().updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
      } else {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(localizedText(context).noThingToActivateFound),
              content: Text(localizedText(context).noThingToActivateFoundExplanation),
              actions: [TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).okay))],
            );
          },
        );
      }
    }
  }

  /// If [includeOnlyThoseThatCanBeDoneAtGivenDate] the filtering will remove all blocked things. If false, all Things that "require work" will be returned, no matter the dependencies, startDate, ...
  /// If [minimumImportance] is provided, Things with importance below this value will be filtered out.
  /// If [groupAvoidanceType] is [GroupAvoidanceType.completelyAvoid], Things from [avoidedGroups] are fully excluded.
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
  static Set<ThingFS> getThingsToDo({
    Set<ThingFS>? allThings,
    Set<ThingFS>? thingsToFilter,
    DateTime? date,
    DateTime? endAvailableTime,
    Map<String, Set<String>>? unmetNeeds,
    bool includeOnlyThoseThatCanBeDoneAtGivenDate = false,
    double? minimumImportance,
    Set<String>? avoidedGroups,
    GroupAvoidanceType? groupAvoidanceType,
  }) {
    allThings ??= ThingRepository().rawData;
    thingsToFilter ??= ThingRepository().rawData;
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date));
    minimumImportance ??= LoggedUserService().userNotifier.value?.minimumImportanceRequired ?? 0.0;
    avoidedGroups ??= LoggedUserService().userNotifier.value?.avoidedGroups ?? {};
    groupAvoidanceType ??= LoggedUserService().userNotifier.value?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize;

    // Build a lookup map for valid need IDs per group (for ghost need handling)
    final Map<String, Set<String>> validNeedIdsByGroup = _buildValidNeedIdsByGroup();

    Set<ThingFS> notBlockedThings = thingsToFilter.where((ThingFS thing) {
      // Filter out Things below the minimum importance required
      if (thing.importance < minimumImportance!) {
        return false;
      }
      // Completely exclude Things from avoided groups when completelyAvoid mode is active
      if (groupAvoidanceType == GroupAvoidanceType.completelyAvoid && avoidedGroups!.contains(thing.groupId)) {
        return false;
      }
      if (includeOnlyThoseThatCanBeDoneAtGivenDate) {
        final Set<String>? validNeedIds = validNeedIdsByGroup[thing.groupId];
        if (!thing.readyToDo(
          date: date!,
          endAvailableTime: endAvailableTime!,
          allThings: allThings!,
          unmetNeeds: unmetNeeds,
          validNeedIds: validNeedIds,
        )) {
          return false;
        }
      }
      return !thing.temporallyOrFullyFinished(date: date!);
    }).toSet();

    return notBlockedThings;
  }

  static DateTime? _momentAtWhichTheNextThingBecomesAvailable({required Set<ThingFS> things, required DateTime after}) {
    DateTime? earliest;

    for (ThingFS thing in things) {
      DateTime? thingExecutionDate = thing.nextExecutionDate(date: after);
      if (thingExecutionDate != null) {
        if (earliest == null || thingExecutionDate.isBefore(earliest)) {
          if (thingExecutionDate.isAfter(after)) {
            earliest = thingExecutionDate;
          }
        }
      }
    }

    return earliest;
  }

  /// Should never be used unless for debugging purposes, it can be very resource-intensive process
  @Deprecated("This method is very resource-intensive and should not be used in production.")
  static List<ThingFS> getSorted({
    Set<ThingFS>? allThings,
    DateTime? date,
    DateTime? endAvailableTime,
    Map<String, Set<String>>? unmetNeeds,
    Set<String>? avoidedGroups,
  }) {
    allThings ??= ThingRepository().rawData;
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date));
    List<ThingFS> sorted = [];

    while (allThings.isNotEmpty) {
      ThingFS? bestThing = getBest(
        allThings: allThings,
        date: date,
        availableTime: endAvailableTime.difference(date),
        unmetNeeds: unmetNeeds,
        avoidedGroups: avoidedGroups,
      );

      if (bestThing == null) {
        break;
      }

      sorted.add(bestThing);
      allThings.remove(bestThing);
    }

    return sorted;
  }
}
