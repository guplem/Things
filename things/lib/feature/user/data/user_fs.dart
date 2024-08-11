import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "user_fs.freezed.dart";

part "user_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class UserFS with _$UserFS {
  const factory UserFS({
    String? id,
    String? activeThing, // ID of the active thing
    String? activeThingGroup, // ID of the group of the active thing
    String? displayName,
    String? email,
    String? photoURL,
    @Default(3) int materialVersion,
    bool? useLightMode, // If null, it means "system"
    @Default(0xFF009688) /*teal*/ int colorSelected,
    DateTime? sessionStart,
    DateTime? activeThingSetDate,
    Duration? sessionDuration,
    @Default({}) Set<String> avoidedGroups,
    WeeklySchedule? calendarWeeklySchedule,
    DateTime? calendarStartDate,
    @Default(7) int daysUntilAutomaticDeletionOfFinalizedThings,
    @Default(30) int daysUntilPermanentDeletionOfDeletedThings,
  }) = _UserFS;

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const UserFS._();

  factory UserFS.fromJson(Map<String, Object?> json) => _$UserFSFromJson(json);

  ThingRef? get activeThingRef => activeThing != null && activeThingGroup != null ? ThingRef(thingId: activeThing!, groupId: activeThingGroup!) : null;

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

  static Duration _getRemainingSessionTime({required UserFS user, required DateTime date}) {
    if (user.sessionDuration == null || user.sessionStart == null) return Duration.zero;
    Duration elapsedTime = date.difference(user.sessionStart!); // 10:00 - 7:00 = 3:00
    if (elapsedTime.isNegative) return Duration.zero;
    Duration remainingSessionTime = user.sessionDuration! - elapsedTime;
    return remainingSessionTime.isNegative ? Duration.zero : remainingSessionTime;
  }

  Duration _getRemainingCalendarTime({required UserFS user, required DateTime date}) {
    if (user.calendarWeeklySchedule?.isDateIncluded(date) ?? false) {
      return date.difference(calendarWeeklySchedule!.getNextEndOfScheduleAfterDate(date: date));
    }
    return Duration.zero;
  }
}
