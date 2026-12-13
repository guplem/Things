import "package:flutter/widgets.dart";
import "package:intl/intl.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things_core/things_core.dart";

// The model and its decision logic live in the pure-Dart core package (see adr/0012).
// This file adds the parts that need the UI, the logged user, or the repositories.
export "package:things_core/things_core.dart" show ThingFS, ThingFSMapper, ThingFSMappable, ThingBlockReason;

/// Reads a stored Thing document for the app. Every place of the app that reads a stored Thing uses this function.
///
/// A stored date decodes as a UTC date, and the app passes a local "now" to the core. The core reads the day, the hour
/// and the weekday of each date as they are, so this function moves every date into the zone of the device. Without
/// it, a completion at 00:30 local time counts for the day before in a zone ahead of UTC (issue #102).
ThingFS thingFromFirestore(Map<String, dynamic> stored, {required String id, required String groupId}) =>
    thingFromStored(stored, id: id, groupId: groupId).withDates((DateTime date) => date.toLocal());

extension ThingFSApp on ThingFS {
  /// Returns an error message if the document is not valid
  String? getInvalidErrors(BuildContext context) {
    switch (invalidReason(allThings: ThingRepository().rawData)) {
      case null:
        return null;
      case ThingInvalidReason.nameOrDescriptionRequired:
        return localizedText(context).nameOrDescriptionRequired;
      case ThingInvalidReason.incompatibleDependencies:
        return localizedText(context).incompatibleDependenciesError;
      case ThingInvalidReason.circularDependencies:
        return localizedText(context).circularDependenciesError;
    }
  }

  /// Reason why it is waiting for something (can NOT be done right now)
  /// If there is a reason, it returns a non-null String (which may be empty if no context is provided)
  /// See [ThingFS.blockReason] for the checks.
  String? blockedReason({required BuildContext? context, DateTime? date, DateTime? endAvailableTime, Set<ThingFS>? allThings}) {
    date ??= DateTime.now();
    endAvailableTime ??= date.add(LoggedUserService().userNotifier.value!.getRemainingSessionTime(date: date));
    allThings ??= ThingRepository().rawData;

    final ThingBlockReason? reason = blockReason(date: date, endAvailableTime: endAvailableTime, allThings: allThings);
    if (reason == null) return null;
    if (context == null) return "";
    switch (reason) {
      case ThingBlockReason.startDate:
        return localizedText(context).thingBlockedByStartDate(DateFormat.yMMMMd().add_Hm().format(startDate!.toLocal()));
      case ThingBlockReason.deletion:
        return localizedText(context).thingBlockedByDeletion;
      case ThingBlockReason.schedule:
        return localizedText(context).thingBlockedBySchedule;
      case ThingBlockReason.time:
        return localizedText(context).thingBlockedByTime;
      case ThingBlockReason.nextExecution:
        return localizedText(context).thingBlockedByNextExecution;
      case ThingBlockReason.completion:
        return localizedText(context).thingBlockedByCompletion;
      case ThingBlockReason.recentRejection:
        return localizedText(context).thingBlockedByRecentRejection;
      case ThingBlockReason.dependency:
        return localizedText(context).thingBlockedByDependency;
    }
  }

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

    final ThingDeletionStage stage = ThingMutations.deletionStage(
      thing: this,
      daysFromFinalizedUntilSoftDeleted: daysFromFinalizedUntilSoftDeleted,
      daysFromSoftDeletedToPermanentlyDeleted: daysFromSoftDeletedToPermanentlyDeleted,
      now: date,
    );
    switch (stage) {
      case ThingDeletionStage.none:
        return;
      case ThingDeletionStage.softDelete:
        Debug.log("Soft deleting (automatically) finalized thing $this. time since finalized: ${date.difference(lastCompletionDate!).inDays} days.");
        await ThingRepository().deleteSoftSwitch(thing: this, forceDeleted: true);
      case ThingDeletionStage.hardDelete:
        Debug.log("Permanently deleting (automatically) thing $this. time since soft deleted: ${date.difference(deletionDate!).inDays} days.");
        await ThingRepository().deleteHard(parentDocumentIds: [groupId], documentIds: {id!});
    }
  }
}
