import "package:collection/collection.dart";
import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/frequency/frequency_data.dart";
import "package:things_core/src/schedule/weekly_schedule.dart";
import "package:things_core/src/thing/thing_reference.dart";
import "package:things_core/src/group/need_definition.dart";
import "package:things_core/src/group/group_fs.dart";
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

/// The result of [ThingMutations.reconcileNeeds].
class NeedReconciliation {
  const NeedReconciliation({required this.needIds, required this.needsToAdd});

  /// The Need ids of the Thing in the target group.
  final Set<String> needIds;

  /// The Needs to add to the target group, because it has no Need with that name yet.
  final Set<NeedDefinition> needsToAdd;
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

  /// The fields of a partial update that turns [thing] into [edited]: each stored field whose value changed, plus
  /// `updateDate`. It returns an empty map when nothing changed. The id and the group id never appear: Firestore
  /// keeps them in the document path.
  ///
  /// A new importance also clears the legacy `priority` field, like [importance], because a stored `priority` wins
  /// over `importance` when a Thing is read (see `thingFromStored`).
  static Map<String, dynamic> edit({required ThingFS thing, required ThingFS edited, required DateTime now}) {
    const Set<String> notStored = <String>{"id", "groupId", "updateDate"};
    final Map<String, dynamic> before = thing.toMap();
    final Map<String, dynamic> after = edited.toMap();
    final Map<String, dynamic> fields = <String, dynamic>{
      for (final String key in after.keys)
        if (!notStored.contains(key) && !const DeepCollectionEquality().equals(before[key], after[key])) key: after[key],
    };
    if (fields.isEmpty) return fields;
    if (fields.containsKey("importance")) fields["priority"] = null;
    // The app writes the frequency and the finish date only together (frequencyChange), so a change of one writes all five.
    if (frequencyKeys.any(fields.containsKey)) {
      for (final String key in frequencyKeys) {
        fields[key] = after[key];
      }
    }
    fields["updateDate"] = ThingFS(groupId: thing.groupId, updateDate: now).toMap()["updateDate"];
    return fields;
  }

  /// The stored keys that the app's `ThingRepository.frequencyChange` writes together (besides `updateDate`).
  static const List<String> frequencyKeys = <String>["repetitionsUnit", "waitUnit", "repetitions", "wait", "finishDate"];

  /// The fields that the app's `ThingRepository.frequencyChange` writes: the four frequency fields, the finish date
  /// (a deadline or an end date, by the frequency) and `updateDate`.
  static Map<String, dynamic> frequencyChange({required FrequencyData frequency, required DateTime now}) => _storedFields(
    ThingFS(
      groupId: "",
      repetitions: frequency.repetitions,
      repetitionsUnit: frequency.repetitionsUnit,
      wait: frequency.wait,
      waitUnit: frequency.waitUnit,
      finishDate: frequency.finishDate,
      updateDate: now,
    ),
    <String>[...frequencyKeys, "updateDate"],
  );

  /// Whether the "too often" reason of the app's rejection page, with [frequency], records a completion now: a person who
  /// says that a Thing repeats did it recently, so it counts as done and comes back after its wait. The caller records the
  /// completion ([complete]) only when the Thing is not already temporarily or fully finished, like the rejection page.
  static bool rejectionFrequencyMeansDone(FrequencyData? frequency) => frequency != null && (frequency.isInfinite || frequency.repetitions > 1);

  /// The fields that the app's `ThingRepository.scheduleChange` writes: the start date, the weekly schedule and `updateDate`.
  static Map<String, dynamic> scheduleChange({required DateTime? start, required WeeklySchedule? weeklySchedule, required DateTime now}) =>
      _storedFields(ThingFS(groupId: "", startDate: start, weeklySchedule: weeklySchedule, updateDate: now), <String>[
        "startDate",
        "weeklySchedule",
        "updateDate",
      ]);

  /// The fields that set the importance of a Thing, as the app's importance change writes them.
  static Map<String, dynamic> importance({required double importance, required DateTime now}) {
    final Map<String, dynamic> all = ThingFS(groupId: "", importance: importance, updateDate: now).toMap();
    return {"priority": null, "importance": all["importance"], "updateDate": all["updateDate"]};
  }

  /// The fields that set both durations of a Thing, as the app's duration change writes them.
  static Map<String, dynamic> durations({required Duration durationMin, required Duration durationMax, required DateTime now}) {
    return _storedFields(ThingFS(groupId: "", durationMin: durationMin, durationMax: durationMax, updateDate: now), [
      "durationMin",
      "durationMax",
      "updateDate",
    ]);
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

  /// The dependants of the Thing at [reference] in [allThings], each without its dependencies on that Thing.
  /// Write them (full documents) when the Thing is permanently deleted.
  ///
  /// [reference] names the group too: a dependency on a Thing of another group with the same id stays.
  static Set<ThingFS> dependantsWithoutDependencyOn({required ThingRef reference, required Set<ThingFS> allThings}) {
    bool pointsToIt(Dependency dependency) => dependency.thingId == reference.thingId && dependency.groupId == reference.groupId;
    return {
      for (final ThingFS dependant in allThings)
        if (dependant.dependencies.any(pointsToIt)) dependant.copyWith(dependencies: {...dependant.dependencies}..removeWhere(pointsToIt)),
    };
  }

  /// The Needs of a Thing that moves from [sourceGroup] to [targetGroup], matched by name.
  ///
  /// Each Need maps to the target Need with the same normalized name. A Need that the target group does not have
  /// yet becomes a new Need (with a new id) in [NeedReconciliation.needsToAdd]. A Need that the source group does
  /// not define is dropped.
  static NeedReconciliation reconcileNeeds({required Set<String> thingNeeds, required GroupFS sourceGroup, required GroupFS targetGroup}) {
    final Set<String> needIds = <String>{};
    final Set<NeedDefinition> needsToAdd = <NeedDefinition>{};
    for (final String needId in thingNeeds) {
      final NeedDefinition? sourceNeed = sourceGroup.getNeedById(needId);
      if (sourceNeed == null) continue;
      final NeedDefinition? targetNeed = targetGroup.getNeedByName(sourceNeed.name);
      if (targetNeed != null) {
        needIds.add(targetNeed.id);
      } else {
        final NeedDefinition newNeed = NeedDefinition(name: sourceNeed.name);
        needsToAdd.add(newNeed);
        needIds.add(newNeed.id);
      }
    }
    return NeedReconciliation(needIds: needIds, needsToAdd: needsToAdd);
  }

  /// The Things of [allThings] that depend on the Thing at [oldReference], each with those dependencies pointed to
  /// [newReference] and a new `updateDate`. Write `dependencies` and `updateDate` of each one after a move.
  static Set<ThingFS> dependantsPointedTo({
    required ThingRef oldReference,
    required ThingRef newReference,
    required Set<ThingFS> allThings,
    required DateTime now,
  }) {
    bool pointsToOld(Dependency dependency) => dependency.thingId == oldReference.thingId && dependency.groupId == oldReference.groupId;
    return <ThingFS>{
      for (final ThingFS other in allThings)
        if (!(other.id == oldReference.thingId && other.groupId == oldReference.groupId) &&
            !(other.id == newReference.thingId && other.groupId == newReference.groupId) &&
            other.dependencies.any(pointsToOld))
          other.copyWith(
            updateDate: now,
            dependencies: other.dependencies
                .map(
                  (Dependency dependency) => pointsToOld(dependency)
                      ? Dependency(
                          thingId: newReference.thingId,
                          groupId: newReference.groupId,
                          completionCriteria: dependency.completionCriteria,
                          dependantThingId: dependency.dependantThingId,
                        )
                      : dependency,
                )
                .toSet(),
          ),
    };
  }

  /// The dependencies of [thing] with one more on [required], as the app's dependency editors add it: by default the
  /// required Thing only has to be temporarily finished, and `dependantThingId` is [thing]'s own id. An existing
  /// dependency on the same Thing stays as it is, with its own criterion (see [withDependencyCriterion]).
  static Set<Dependency> withDependencyOn({
    required ThingFS thing,
    required ThingFS required,
    FinishedStatus completionCriteria = FinishedStatus.temporallyFinished,
  }) {
    final bool present = thing.dependencies.any((Dependency d) => d.thingId == required.id && d.groupId == required.groupId);
    if (present) return thing.dependencies;
    return <Dependency>{...thing.dependencies, Dependency.ofThing(required, completionCriteria, dependantThingId: thing.id)};
  }

  /// The dependencies of [thing] with the criterion of each dependency on [reference] set to [completionCriteria], as
  /// the app's "fully finished" switch of a dependency sets it.
  static Set<Dependency> withDependencyCriterion({required ThingFS thing, required ThingRef reference, required FinishedStatus completionCriteria}) =>
      thing.dependencies
          .map(
            (Dependency d) =>
                d.thingId == reference.thingId && d.groupId == reference.groupId ? d.copyWith(completionCriteria: completionCriteria) : d,
          )
          .toSet();

  /// The dependencies of [thing] without any on [reference], as the app's dependant editor removes them.
  static Set<Dependency> withoutDependencyOn({required ThingFS thing, required ThingRef reference}) =>
      thing.dependencies.where((Dependency d) => !(d.thingId == reference.thingId && d.groupId == reference.groupId)).toSet();

  /// The fields that the app's `ThingRepository.dependenciesChange` writes: the whole dependency list and `updateDate`.
  static Map<String, dynamic> dependenciesChange({required Set<Dependency> dependencies, required DateTime now}) =>
      _storedFields(ThingFS(groupId: "", dependencies: dependencies, updateDate: now), <String>["dependencies", "updateDate"]);

  /// The fields that the app's `ThingRepository.needsChange` writes: the whole Need id list and `updateDate`.
  static Map<String, dynamic> needsChange({required Set<String> needs, required DateTime now}) =>
      _storedFields(ThingFS(groupId: "", needs: needs, updateDate: now), <String>["needs", "updateDate"]);

  static Map<String, dynamic> _storedFields(ThingFS partial, List<String> keys) {
    final Map<String, dynamic> all = partial.toMap();
    return {for (final String key in keys) key: all[key]};
  }
}
