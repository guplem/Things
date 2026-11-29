import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/user/group_avoidance_type.dart";
import "package:things_core/src/user/user_fs.dart";

/// The pure part of each change to the user document. See `ThingMutations` for the conventions.
abstract final class UserMutations {
  /// The fields that make [newThing] the active Thing of [user], or clear the active Thing.
  ///
  /// A null [newThing] clears it. With [removeActiveThingIfEqualsGivenThing], it
  /// also clears it when [newThing] already is the active Thing: the app does
  /// this when the active Thing is completed, rejected, or deleted.
  static Map<String, dynamic> setActiveThing({
    required UserFS user,
    required ThingFS? newThing,
    required bool removeActiveThingIfEqualsGivenThing,
    required DateTime now,
  }) {
    String? finalNewThing;
    String? finalNewGroup;

    if (newThing != null) {
      if (user.activeThing != newThing.id || !removeActiveThingIfEqualsGivenThing) {
        finalNewThing = newThing.id;
        finalNewGroup = newThing.groupId;
      }
    }

    final Map<String, dynamic> all = UserFS(activeThing: finalNewThing, activeThingGroup: finalNewGroup, activeThingSetDate: now).toMap();
    return {"activeThing": all["activeThing"], "activeThingGroup": all["activeThingGroup"], "activeThingSetDate": all["activeThingSetDate"]};
  }

  /// The fields that the app's `UserRepository.updateSessionDuration` writes: the new length, and a session that starts [now].
  /// A zero length ends the session.
  static Map<String, dynamic> sessionDuration({required Duration sessionDuration, required DateTime now}) =>
      _storedFields(UserFS(sessionDuration: sessionDuration, sessionStart: now), <String>["sessionDuration", "sessionStart"]);

  /// The fields that the app's `UserRepository.updateAvoidedGroups` writes: the whole set of groups that the person avoids.
  static Map<String, dynamic> avoidedGroups({required Set<String> avoidedGroups}) =>
      _storedFields(UserFS(avoidedGroups: avoidedGroups), <String>["avoidedGroups"]);

  /// The fields that the app's `UserRepository.updateGroupAvoidanceType` writes.
  static Map<String, dynamic> groupAvoidanceType({required GroupAvoidanceType groupAvoidanceType}) =>
      _storedFields(UserFS(groupAvoidanceType: groupAvoidanceType), <String>["groupAvoidanceType"]);

  /// The fields that the app's `UserRepository.updateUnmetNeeds` writes: the whole map of unmet Need ids by group id.
  static Map<String, dynamic> unmetNeeds({required Map<String, Set<String>> unmetNeeds}) =>
      _storedFields(UserFS(unmetNeeds: unmetNeeds), <String>["unmetGroupNeeds"]);

  /// The unmet Needs of [user] with those of [groupId] replaced by [unmetNeedIds], as the app's
  /// `UserRepository.updateUnmetNeedsForGroup` computes them. A group without unmet Needs leaves the map.
  static Map<String, Set<String>> unmetNeedsForGroup({required UserFS user, required String groupId, required Set<String> unmetNeedIds}) {
    final Map<String, Set<String>> result = Map<String, Set<String>>.from(user.unmetNeeds);
    if (unmetNeedIds.isEmpty) {
      result.remove(groupId);
    } else {
      result[groupId] = unmetNeedIds;
    }
    return result;
  }

  /// The fields that the app's `UserRepository.updateMinimumImportanceRequired` writes.
  static Map<String, dynamic> minimumImportanceRequired({required double minimumImportance}) =>
      _storedFields(UserFS(minimumImportanceRequired: minimumImportance), <String>["minimumImportanceRequired"]);

  /// The field of the app's "start the session with a short task" setting.
  static Map<String, dynamic> startSessionWithShortTask({required bool startSessionWithShortTask}) =>
      _storedFields(UserFS(startSessionWithShortTask: startSessionWithShortTask), <String>["startSessionWithShortTask"]);

  /// The fields of [user] that the app's rejection page also writes when a person turns [thing] into [edited] before a
  /// rejection:
  ///  - each Need that [edited] adds becomes unmet for the person in the Thing's group;
  ///  - new durations shorten the session to [edited]'s expected duration when there is no session or it is longer
  ///    (the session restarts [now]);
  ///  - a new importance above the person's minimum importance becomes the new minimum.
  ///
  /// It returns an empty map when none applies.
  static Map<String, dynamic> rejectionChanges({required UserFS user, required ThingFS thing, required ThingFS edited, required DateTime now}) {
    final Map<String, dynamic> fields = <String, dynamic>{};
    final Set<String> addedNeeds = edited.needs.difference(thing.needs);
    if (addedNeeds.isNotEmpty) {
      final Set<String> unmet = <String>{...?user.unmetNeeds[thing.groupId], ...addedNeeds};
      fields.addAll(
        unmetNeeds(
          unmetNeeds: unmetNeedsForGroup(user: user, groupId: thing.groupId, unmetNeedIds: unmet),
        ),
      );
    }
    final bool durationsChanged = edited.durationMin != thing.durationMin || edited.durationMax != thing.durationMax;
    if (durationsChanged && (user.sessionDuration == null || user.sessionDuration! > edited.expectedDuration)) {
      fields.addAll(sessionDuration(sessionDuration: edited.expectedDuration, now: now));
    }
    if (edited.importance != thing.importance && edited.importance > user.minimumImportanceRequired) {
      fields.addAll(minimumImportanceRequired(minimumImportance: edited.importance));
    }
    return fields;
  }

  static Map<String, dynamic> _storedFields(UserFS partial, List<String> keys) {
    final Map<String, dynamic> all = partial.toMap();
    return <String, dynamic>{for (final String key in keys) key: all[key]};
  }
}
