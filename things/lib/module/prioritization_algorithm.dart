import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_start.dart";
import "package:things/router/app_router.dart";
import "package:things_core/things_core.dart" show Prioritization;

/// Algorithm for selecting the best Thing to work on based on importance,
/// urgency, duration, and other prioritization factors.
///
/// The ranking itself lives in the core package (`Prioritization` in
/// `packages/things_core`). Each method here fills every argument left out
/// with the logged user's settings and the cached data, then calls the core.
class PrioritizationAlgorithm {
  /// Returns the best Thing to work on from the available things.
  /// See `Prioritization.getBest` for the ranking rules.
  ///
  /// [unmetNeeds] is a Map of Group ID to set of unmet Need IDs for that Group.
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
    date ??= DateTime.now();
    return Prioritization.getBest(
      allThings: allThings ?? ThingRepository().rawData,
      avoidSelecting: avoidSelecting ?? {},
      date: date,
      availableTime: availableTime ?? LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date),
      avoidedGroups: avoidedGroups ?? _userAvoidedGroups,
      groupAvoidanceType: groupAvoidanceType ?? _userGroupAvoidanceType,
      unmetNeeds: unmetNeeds,
      minimumImportance: minimumImportance ?? _userMinimumImportance,
      validNeedIdsByGroup: _validNeedIdsByGroup(),
      preferShortDuration: preferShortDuration,
    );
  }

  /// The Thing that becomes the logged user's active Thing: `Prioritization.pickActiveThing` with every setting of the
  /// logged user, including the Needs marked as unmet, like the session schedule (issue #73).
  static ThingFS? pickActiveThing({DateTime? date, Duration? availableTime, bool preferShortDuration = false}) {
    date ??= DateTime.now();
    final UserFS user = LoggedUserService().userNotifier.value!;
    return Prioritization.pickActiveThing(
      user: user,
      allThings: ThingRepository().rawData,
      groups: GroupRepository().rawData,
      date: date,
      availableTime: availableTime ?? user.getRemainingSessionTime(date: date),
      preferShortDuration: preferShortDuration,
    );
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
    return Prioritization.getSchedule(
      thingsToSchedule:
          thingsToSchedule ??
          PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false, minimumImportance: minimumImportance),
      start: start ?? DateTime.now(),
      endOfAvailableTime: endOfAvailableTime,
      avoidedGroups: avoidedGroups ?? _userAvoidedGroups,
      groupAvoidanceType: _userGroupAvoidanceType,
      unmetNeeds: unmetNeeds,
      minimumImportance: minimumImportance ?? _userMinimumImportance,
      validNeedIdsByGroup: _validNeedIdsByGroup(),
    );
  }

  static Set<String> get _userAvoidedGroups => LoggedUserService().userNotifier.value?.avoidedGroups ?? {};

  static GroupAvoidanceType get _userGroupAvoidanceType =>
      LoggedUserService().userNotifier.value?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize;

  static double get _userMinimumImportance => LoggedUserService().userNotifier.value?.minimumImportanceRequired ?? 0.0;

  static Map<String, Set<String>> _validNeedIdsByGroup() => Prioritization.validNeedIdsByGroup(GroupRepository().rawData);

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

      final DateTime now = DateTime.now();
      final Duration availableTime = Duration(seconds: availableTimeInSeconds);
      ThingFS? selectedThing = pickActiveThing(date: now, availableTime: availableTime, preferShortDuration: preferShortDuration);
      if (selectedThing != null) {
        UserRepository().updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
      } else {
        // Say when only Needs marked as unmet hold Things back, so the person knows what to change.
        final Set<ThingFS> heldBack = Prioritization.heldBackByUnmetNeeds(
          user: LoggedUserService().userNotifier.value!,
          allThings: ThingRepository().rawData,
          groups: GroupRepository().rawData,
          date: now,
          availableTime: availableTime,
        );
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(localizedText(context).noThingToActivateFound),
              content: Text(
                heldBack.isEmpty
                    ? localizedText(context).noThingToActivateFoundExplanation
                    : "${localizedText(context).noThingToActivateFoundExplanation}\n\n${localizedText(context).thingsHeldBackByUnmetNeeds(heldBack.length)}",
              ),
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
    date ??= DateTime.now();
    return Prioritization.getThingsToDo(
      allThings: allThings ?? ThingRepository().rawData,
      thingsToFilter: thingsToFilter ?? ThingRepository().rawData,
      date: date,
      endAvailableTime: endAvailableTime ?? date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date)),
      unmetNeeds: unmetNeeds,
      includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate,
      minimumImportance: minimumImportance ?? _userMinimumImportance,
      avoidedGroups: avoidedGroups ?? _userAvoidedGroups,
      groupAvoidanceType: groupAvoidanceType ?? _userGroupAvoidanceType,
      validNeedIdsByGroup: _validNeedIdsByGroup(),
    );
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
    date ??= DateTime.now();
    return Prioritization.getSorted(
      allThings: allThings ?? ThingRepository().rawData,
      date: date,
      endAvailableTime: endAvailableTime ?? date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date)),
      unmetNeeds: unmetNeeds,
      avoidedGroups: avoidedGroups ?? _userAvoidedGroups,
      groupAvoidanceType: _userGroupAvoidanceType,
      minimumImportance: _userMinimumImportance,
      validNeedIdsByGroup: _validNeedIdsByGroup(),
    );
  }
}
