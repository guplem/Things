import "dart:math";

import "package:things_core/src/group/group_fs.dart";
import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/thing/thing_lookup.dart";
import "package:things_core/src/user/group_avoidance_type.dart";
import "package:things_core/src/user/user_fs.dart";
import "package:things_core/src/util/core_log.dart";

/// Algorithm for selecting the best Thing to work on based on importance,
/// urgency, duration, and other prioritization factors.
///
/// Every input is an argument. The app's `PrioritizationAlgorithm` fills the
/// logged user's settings and the cached data, then calls these functions.
///
/// [validNeedIdsByGroup] maps each Group ID to the Need IDs that the Group
/// defines (see [validNeedIdsByGroup]). A Need of a Thing that its Group no
/// longer defines (a ghost Need) never blocks the Thing.
abstract final class Prioritization {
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
  /// [lookup] is optional and must be built from the same [allThings] (see [ThingFS.dependenciesThings]). Without it,
  /// this call builds one.
  ///
  /// **Performance optimizations:**
  /// - Uses one [ThingLookup] for the whole call, so the cost grows in step with the library, not with its square
  /// - Pre-computes importance map outside filter loops to avoid O(n²) complexity
  /// - Caches urgency and duration values to avoid repeated method calls
  /// - Uses early returns when a single candidate remains after each filtering stage
  static ThingFS? getBest({
    required Set<ThingFS> allThings,
    ThingLookup? lookup,
    Set<ThingFS> avoidSelecting = const {},
    required DateTime date,
    required Duration availableTime,
    required Set<String> avoidedGroups,
    required GroupAvoidanceType groupAvoidanceType,
    Map<String, Set<String>>? unmetNeeds,
    required double minimumImportance,
    required Map<String, Set<String>> validNeedIdsByGroup,
    bool preferShortDuration = false,
  }) {
    assert(lookup == null || lookup.isBuiltFrom(allThings), "The lookup must be built from the set passed as allThings.");
    // One lookup for the whole call: each Thing with a dependency would build its own (issue #110).
    final ThingLookup thingLookup = lookup ?? ThingLookup(allThings);

    // For each Thing, calculate the importance of the Thing, considering the importance of the Things that are dependent on it
    Map<ThingFS, double> importanceMap = {};
    for (ThingFS thing in allThings) {
      importanceMap[thing] = thing.importanceComputed(avoidedGroups, avoidanceType: groupAvoidanceType);
      Map<Dependency, ThingFS> dependencyMap = thing.dependenciesThings(allThings: allThings, lookup: thingLookup);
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
      lookup: thingLookup,
      unmetNeeds: unmetNeeds,
      minimumImportance: minimumImportance,
      avoidedGroups: avoidedGroups,
      groupAvoidanceType: groupAvoidanceType,
      validNeedIdsByGroup: validNeedIdsByGroup,
    ).toList();

    // Remove things we want to avoid selecting
    filteredThings = filteredThings.where((thing) => !avoidSelecting.contains(thing)).toList();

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
  ///
  /// It simulates each completion inside [thingsToSchedule], so the set changes during the call.
  static List<ThingFS> getSchedule({
    required Set<ThingFS> thingsToSchedule,
    required DateTime start,
    required DateTime endOfAvailableTime,
    required Set<String> avoidedGroups,
    required GroupAvoidanceType groupAvoidanceType,
    Map<String, Set<String>>? unmetNeeds,
    required double minimumImportance,
    required Map<String, Set<String>> validNeedIdsByGroup,
  }) {
    Set<ThingFS> unalteredThingsToSchedule = {...thingsToSchedule};
    Map<String, ThingFS> unalteredThingsMap = {for (ThingFS thing in unalteredThingsToSchedule) thing.id!: thing};

    // Ensure that thingsToSchedule does not contain duplicated data
    CoreLog.warningIf(thingsToSchedule.map((e) => e.id).toSet().length != thingsToSchedule.length, "Duplicated elements in thingsToSchedule.");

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
        groupAvoidanceType: groupAvoidanceType,
        minimumImportance: minimumImportance,
        unmetNeeds: unmetNeeds,
        validNeedIdsByGroup: validNeedIdsByGroup,
      );

      if (bestThing == null) {
        DateTime? newNewlyAvailableThingAt = nextAvailabilityDate(things: thingsToSchedule, after: thingStart);
        DateTime? newlyAvailableThingAt;
        newlyAvailableThingAt = newNewlyAvailableThingAt;
        if (newlyAvailableThingAt != null) {
          thingStart = newlyAvailableThingAt.add(const Duration(minutes: 1));
          remainingTime = endOfAvailableTime.difference(thingStart);
        } else {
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
    CoreLog.warningIf(
      iterations >= maxIterations,
      "Exited schedule loop after $iterations iterations to avoid infinite loop. Something did probably go wrong.",
    );

    return scheduledThings.map((e) => unalteredThingsMap[e.id]!).toList();
  }

  /// Builds a map of Group ID to valid Need IDs for ghost need handling.
  static Map<String, Set<String>> validNeedIdsByGroup(Iterable<GroupFS> groups) {
    final Map<String, Set<String>> result = {};
    for (final GroupFS group in groups) {
      if (group.id != null) {
        result[group.id!] = group.needIds;
      }
    }
    return result;
  }

  /// The Thing that becomes the person's active Thing: [getBest] with every setting of [user], including the Needs
  /// that [user] marked as unmet. A Thing that needs an unmet Need is not ready, so it is never picked, exactly as the
  /// session schedule ([getSchedule]) leaves it out (issue #73). The app's `updateActiveThing` and the CLI's
  /// `things next` both call this, so they cannot drift apart.
  ///
  /// [lookup] is optional and must be built from the same [allThings] (see [ThingFS.dependenciesThings]).
  static ThingFS? pickActiveThing({
    required UserFS user,
    required Set<ThingFS> allThings,
    ThingLookup? lookup,
    required Iterable<GroupFS> groups,
    required DateTime date,
    required Duration availableTime,
    Set<ThingFS> avoidSelecting = const {},
    bool preferShortDuration = false,
  }) => getBest(
    allThings: allThings,
    lookup: lookup,
    avoidSelecting: avoidSelecting,
    date: date,
    availableTime: availableTime,
    avoidedGroups: user.avoidedGroups,
    groupAvoidanceType: user.groupAvoidanceType,
    unmetNeeds: user.unmetNeeds,
    minimumImportance: user.minimumImportanceRequired,
    validNeedIdsByGroup: validNeedIdsByGroup(groups),
    preferShortDuration: preferShortDuration,
  );

  /// The Things that [pickActiveThing] would consider if every Need of [user] were met: the ones that only an unmet
  /// Need holds back. Clients show it when nothing can be picked, so the person knows why.
  ///
  /// [lookup] is optional and must be built from the same [allThings] (see [ThingFS.dependenciesThings]).
  static Set<ThingFS> heldBackByUnmetNeeds({
    required UserFS user,
    required Set<ThingFS> allThings,
    ThingLookup? lookup,
    required Iterable<GroupFS> groups,
    required DateTime date,
    required Duration availableTime,
    Set<ThingFS> avoidSelecting = const {},
  }) {
    assert(lookup == null || lookup.isBuiltFrom(allThings), "The lookup must be built from the set passed as allThings.");
    // Both lists read the same set, so one lookup serves both.
    final ThingLookup thingLookup = lookup ?? ThingLookup(allThings);
    Set<ThingFS> candidates(Map<String, Set<String>>? unmetNeeds) => getThingsToDo(
      allThings: allThings,
      lookup: thingLookup,
      thingsToFilter: allThings.difference(avoidSelecting),
      date: date,
      endAvailableTime: date.add(availableTime),
      unmetNeeds: unmetNeeds,
      includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      minimumImportance: user.minimumImportanceRequired,
      avoidedGroups: user.avoidedGroups,
      groupAvoidanceType: user.groupAvoidanceType,
      validNeedIdsByGroup: validNeedIdsByGroup(groups),
    );
    return candidates(null).difference(candidates(user.unmetNeeds));
  }

  /// If [includeOnlyThoseThatCanBeDoneAtGivenDate] the filtering will remove all blocked things. If false, all Things that "require work" will be returned, no matter the dependencies, startDate, ...
  /// Things with importance below [minimumImportance] are filtered out.
  /// If [groupAvoidanceType] is [GroupAvoidanceType.completelyAvoid], Things from [avoidedGroups] are fully excluded.
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
  ///
  /// [lookup] is optional and must be built from the same [allThings] (see [ThingFS.dependenciesThings]). Without it,
  /// this call builds one lookup for all the Things, and only when [includeOnlyThoseThatCanBeDoneAtGivenDate] is true:
  /// no other path reads a dependency.
  static Set<ThingFS> getThingsToDo({
    required Set<ThingFS> allThings,
    ThingLookup? lookup,
    required Set<ThingFS> thingsToFilter,
    required DateTime date,
    required DateTime endAvailableTime,
    Map<String, Set<String>>? unmetNeeds,
    bool includeOnlyThoseThatCanBeDoneAtGivenDate = false,
    required double minimumImportance,
    required Set<String> avoidedGroups,
    required GroupAvoidanceType groupAvoidanceType,
    required Map<String, Set<String>> validNeedIdsByGroup,
  }) {
    assert(lookup == null || lookup.isBuiltFrom(allThings), "The lookup must be built from the set passed as allThings.");
    final ThingLookup? thingLookup = includeOnlyThoseThatCanBeDoneAtGivenDate ? lookup ?? ThingLookup(allThings) : null;

    Set<ThingFS> notBlockedThings = thingsToFilter.where((ThingFS thing) {
      // Filter out Things below the minimum importance required
      if (thing.importance < minimumImportance) {
        return false;
      }
      // Completely exclude Things from avoided groups when completelyAvoid mode is active
      if (groupAvoidanceType == GroupAvoidanceType.completelyAvoid && avoidedGroups.contains(thing.groupId)) {
        return false;
      }
      if (includeOnlyThoseThatCanBeDoneAtGivenDate) {
        final Set<String>? validNeedIds = validNeedIdsByGroup[thing.groupId];
        if (!thing.readyToDo(
          date: date,
          endAvailableTime: endAvailableTime,
          allThings: allThings,
          lookup: thingLookup,
          unmetNeeds: unmetNeeds,
          validNeedIds: validNeedIds,
        )) {
          return false;
        }
      }
      return !thing.temporallyOrFullyFinished(date: date);
    }).toSet();

    return notBlockedThings;
  }

  /// The earliest next execution after [after] among [things], or null when none of them has one.
  ///
  /// It looks only at each Thing's next execution (repetitions and wait periods), not at other blocks such as a start date.
  static DateTime? nextAvailabilityDate({required Set<ThingFS> things, required DateTime after}) {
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

  /// Returns every doable Thing, from best to worst.
  ///
  /// Should never be used unless for debugging purposes, it can be very resource-intensive process.
  /// It removes each picked Thing from [allThings], so the set changes during the call.
  static List<ThingFS> getSorted({
    required Set<ThingFS> allThings,
    required DateTime date,
    required DateTime endAvailableTime,
    Map<String, Set<String>>? unmetNeeds,
    required Set<String> avoidedGroups,
    required GroupAvoidanceType groupAvoidanceType,
    required double minimumImportance,
    required Map<String, Set<String>> validNeedIdsByGroup,
  }) {
    List<ThingFS> sorted = [];

    while (allThings.isNotEmpty) {
      ThingFS? bestThing = getBest(
        allThings: allThings,
        date: date,
        availableTime: endAvailableTime.difference(date),
        unmetNeeds: unmetNeeds,
        avoidedGroups: avoidedGroups,
        groupAvoidanceType: groupAvoidanceType,
        minimumImportance: minimumImportance,
        validNeedIdsByGroup: validNeedIdsByGroup,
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
