import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/util/text.dart";

/// What the automatic clean-up must do with a Thing. See [ThingMutations.deletionStage].
enum ThingDeletionStage {
  /// Keep the Thing as it is.
  none,

  /// Mark the Thing as deleted (write [ThingMutations.softDeleteSwitch] with `forceDeleted: true`).
  softDelete,

  /// Erase the Thing, and remove the dependencies on it from its dependants (see [ThingMutations.dependantsWithoutDependencyOn]).
  hardDelete,
}

/// The pure part of each change to a Thing.
///
/// Each function takes the current data and `now`, and returns what to write.
/// A function that returns a `Map` returns the stored fields of a partial
/// update, in the stored JSON form (see the package README). The caller sends
/// them as one update of the Thing document.
abstract final class ThingMutations {
  /// A new Thing, ready to be created in the Group [groupId]. It has no id yet.
  static ThingFS create({required String groupId, required String? name, required DateTime now}) {
    return ThingFS(groupId: groupId, name: trimToNull(name), updateDate: now);
  }

  /// The fields that record one more completion of [thing] at [completionDate].
  ///
  /// Completing a Thing writes nothing to its dependants: a dependant reads
  /// the state of the Things it depends on each time it is evaluated.
  static Map<String, dynamic> complete({required ThingFS thing, required DateTime completionDate, required DateTime now}) {
    final List<DateTime> completionDates = [...thing.completionDates, completionDate]..sort();
    return _storedFields(ThingFS(groupId: thing.groupId, completionDates: completionDates, updateDate: now), ["completionDates", "updateDate"]);
  }

  /// The fields that remove the completion of [thing] at [completionDate].
  static Map<String, dynamic> removeCompletion({required ThingFS thing, required DateTime completionDate, required DateTime now}) {
    final List<DateTime> completionDates = [...thing.completionDates]..remove(completionDate);
    return _storedFields(ThingFS(groupId: thing.groupId, completionDates: completionDates, updateDate: now), ["completionDates", "updateDate"]);
  }

  /// The fields that record a rejection of a Thing at [now].
  static Map<String, dynamic> reject({required DateTime now}) {
    return _storedFields(ThingFS(groupId: "", lastRejection: now, updateDate: now), ["lastRejection", "updateDate"]);
  }

  /// The fields that delete [thing] (if it is not deleted) or restore it (if it is).
  ///
  /// [forceDeleted] true always deletes, false always restores. A soft delete
  /// keeps the dependencies on the Thing, so a restore brings them back.
  static Map<String, dynamic> softDeleteSwitch({required ThingFS thing, bool? forceDeleted, required DateTime now}) {
    final bool isBeingDeleted = forceDeleted ?? thing.deletionDate == null;
    return _storedFields(ThingFS(groupId: thing.groupId, deletionDate: isBeingDeleted ? now : null, updateDate: now), ["deletionDate", "updateDate"]);
  }

  /// Whether [thing] must be deleted automatically at [now]:
  ///  - a fully finished Thing is soft deleted [daysFromFinalizedUntilSoftDeleted] days after its last completion;
  ///  - a soft deleted Thing is permanently deleted [daysFromSoftDeletedToPermanentlyDeleted] days after its deletion.
  static ThingDeletionStage deletionStage({
    required ThingFS thing,
    required int daysFromFinalizedUntilSoftDeleted,
    required int daysFromSoftDeletedToPermanentlyDeleted,
    required DateTime now,
  }) {
    if (thing.deletionDate == null && thing.fullyFinished(date: now)) {
      final DateTime? timeToSoftDelete = thing.lastCompletionDate?.add(Duration(days: daysFromFinalizedUntilSoftDeleted));
      if (timeToSoftDelete != null && timeToSoftDelete.isBefore(now)) return ThingDeletionStage.softDelete;
    }

    if (thing.deletionDate != null) {
      final DateTime timeToPermanentlyDelete = thing.deletionDate!.add(Duration(days: daysFromSoftDeletedToPermanentlyDeleted));
      if (timeToPermanentlyDelete.isBefore(now)) return ThingDeletionStage.hardDelete;
    }

    return ThingDeletionStage.none;
  }

  /// The dependants of the Thing [thingId] in [allThings], each without its dependencies on that Thing.
  /// Write them (full documents) when the Thing is permanently deleted.
  static Set<ThingFS> dependantsWithoutDependencyOn({required String thingId, required Set<ThingFS> allThings}) {
    final Set<ThingFS> dependants = allThings.where((ThingFS thing) => thing.dependencies.any((Dependency dep) => dep.thingId == thingId)).toSet();
    return {
      for (final ThingFS dependant in dependants)
        dependant.copyWith(dependencies: {...dependant.dependencies}..removeWhere((Dependency dep) => dep.thingId == thingId)),
    };
  }

  static Map<String, dynamic> _storedFields(ThingFS partial, List<String> keys) {
    final Map<String, dynamic> all = partial.toMap();
    return {for (final String key in keys) key: all[key]};
  }
}
