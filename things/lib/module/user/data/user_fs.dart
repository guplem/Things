// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/user/data/group_avoidance_type.dart";

// MANDATORY PART
part "user_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(
  discriminatorValue: "User",
) // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class UserFS extends FirestoreDocument with UserFSMappable {
  /// The [activeThing] field points to the ID of the thing that is currently being worked on.
  @MappableField(key: "activeThing")
  final String? activeThing;

  /// The [activeThingGroup] field points to the ID of the group of the active thing.
  @MappableField(key: "activeThingGroup")
  final String? activeThingGroup;
  @MappableField(key: "displayName")
  final String? displayName;
  @MappableField(key: "email")
  final String? email;
  @MappableField(key: "photoURL")
  final String? photoURL;
  @MappableField(key: "materialVersion")
  final int materialVersion;

  /// If null, it means "system"
  @MappableField(key: "useLightMode")
  final bool? useLightMode;
  @MappableField(key: "colorSelected")
  final int colorSelected;
  @MappableField(key: "sessionStart")
  final DateTime? sessionStart;
  @MappableField(key: "activeThingSetDate")
  final DateTime? activeThingSetDate;
  @MappableField(key: "sessionDuration")
  final Duration? sessionDuration;
  @MappableField(key: "avoidedGroups")
  final Set<String> avoidedGroups;
  @MappableField(key: "calendarWeeklySchedule")
  final WeeklySchedule? calendarWeeklySchedule;
  @MappableField(key: "calendarStartDate")
  final DateTime? calendarStartDate;
  @MappableField(key: "daysUntilAutomaticDeletionOfFinalizedThings")
  final int daysUntilAutomaticDeletionOfFinalizedThings;
  @MappableField(key: "daysUntilPermanentDeletionOfDeletedThings")
  final int daysUntilPermanentDeletionOfDeletedThings;
  @MappableField(key: "use24hourFormat")
  final bool use24hourFormat;

  /// Map of Group IDs to sets of unmet Need IDs for that Group.
  /// A Need is "unmet" if the user has explicitly marked it as such.
  /// Needs are considered "covered" by default (opt-out model).
  /// If a Group ID is not in this map, or if a Need ID is not in the set,
  /// that Need is considered covered.
  @MappableField(key: "unmetGroupNeeds") // Previously named "unmetNeeds", but had to switch to "unmetGroupNeeds" for data migration reasons.
  final Map<String, Set<String>> unmetNeeds;

  @MappableField(key: "groupAvoidanceType")
  final GroupAvoidanceType groupAvoidanceType;
  @MappableField(key: "minimumImportanceRequired")
  final double minimumImportanceRequired; // The minimum importance level required for a Thing to be recommended. Things with importance below this value will be filtered out by the prioritization algorithm.
  /// When enabled, the first Thing suggested in a new session will be a short task to help overcome inertia and build momentum. Once started, subsequent suggestions follow the normal prioritization (longer tasks first).
  @MappableField(key: "startSessionWithShortTask")
  final bool startSessionWithShortTask;

  UserFS({
    super.id,
    super.creationId,
    this.activeThing,
    this.activeThingGroup,
    this.displayName,
    this.email,
    this.photoURL,
    this.materialVersion = 3,
    this.useLightMode,
    this.colorSelected = 0xFF009688, // teal
    this.sessionStart,
    this.activeThingSetDate,
    this.sessionDuration, // THE PROBLEM
    this.avoidedGroups = const {},
    this.calendarWeeklySchedule,
    this.calendarStartDate,
    this.daysUntilAutomaticDeletionOfFinalizedThings = 7,
    this.daysUntilPermanentDeletionOfDeletedThings = 30,
    this.use24hourFormat = true,
    this.unmetNeeds = const {},
    this.groupAvoidanceType = GroupAvoidanceType.deprioritize,
    this.minimumImportanceRequired = 0.0,
    this.startSessionWithShortTask = true,
  });

  ThingRef? get activeThingRef =>
      activeThing != null && activeThingGroup != null ? ThingRef(thingId: activeThing!, groupId: activeThingGroup!) : null;

  /// Returns the set of unmet Need IDs for a specific Group.
  /// If the Group is not in the map, returns an empty set (all Needs covered).
  Set<String> getUnmetNeedsForGroup(String groupId) {
    return unmetNeeds[groupId] ?? {};
  }

  /// Checks if a specific Need in a Group is unmet.
  bool isNeedUnmet(String groupId, String needId) {
    return unmetNeeds[groupId]?.contains(needId) ?? false;
  }

  /// Checks if a specific Need in a Group is covered (met).
  bool isNeedCovered(String groupId, String needId) {
    return !isNeedUnmet(groupId, needId);
  }

  /// Calculates the remaining available time for the user
  Duration remainingAvailableTime({DateTime? date}) {
    date ??= DateTime.now();

    Duration remainingSessionTime = _getRemainingSessionTime(user: this, date: date);
    Duration remainingCalendarTime = _getRemainingCalendarTime(user: this, date: date);

    if (remainingSessionTime > remainingCalendarTime) {
      return remainingSessionTime;
    } else {
      return remainingCalendarTime;
    }
  }

  /// Returns the remaining session time for the user at the given [date].
  static Duration _getRemainingSessionTime({required UserFS user, required DateTime date}) {
    if (user.sessionDuration == null || user.sessionStart == null) return Duration.zero;
    final Duration elapsedTime = date.difference(user.sessionStart!);
    if (elapsedTime.isNegative) return Duration.zero;
    final Duration remainingSessionTime = user.sessionDuration! - elapsedTime;
    return remainingSessionTime.isNegative ? Duration.zero : remainingSessionTime;
  }

  Duration _getRemainingCalendarTime({required UserFS user, required DateTime date}) {
    if (user.calendarWeeklySchedule?.isDateIncluded(date) ?? false) {
      return date.difference(calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: date));
    }
    return Duration.zero;
  }

  bool hasAdminAccess() {
    const adminIds = [
      "NHrLfqeYNEa4Yv33edH1splszo32", // 11029629+guplem@users.noreply.github.com
    ];

    return kDebugMode || adminIds.contains(id);
  }
}
