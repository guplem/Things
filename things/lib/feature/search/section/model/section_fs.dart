import "package:flutter/cupertino.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

// MANDATORY PARTS (rename each line for each model)
part "section_fs.freezed.dart";

part "section_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class SectionFS with _$SectionFS {
  const factory SectionFS({
    @Default("Section") String name,
    @Default(0) int sortIndex,
    @Default(true) bool enabled,
    @Default(SectionType.filter) final SectionType type,
    @Default(SectionOf.isTask) final SectionOf sectionOf,
    String? sectionOfId,
    double? sectionOfMax,
    double? sectionOfMin,
  }) = _SectionFS;

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const SectionFS._();

  factory SectionFS.fromJson(Map<String, Object?> json) => _$SectionFSFromJson(json);

  @override
  String toString() {
    return toJson().toString();
  }

  static Set<SectionFS> defaultSections(BuildContext context) {
    return {
      const SectionFS(
        name: "Task",
        // Localize
        sortIndex: 0,
        type: SectionType.filter,
        sectionOf: SectionOf.isTask,
        enabled: true,
      ),
      const SectionFS(
        name: "Note",
        // Localize
        sortIndex: 1,
        type: SectionType.filter,
        sectionOf: SectionOf.isNote,
        enabled: true,
      ),
      const SectionFS(
        name: "Habit Change",
        // Localize
        sortIndex: 2,
        type: SectionType.filter,
        sectionOf: SectionOf.isBehaviourChange,
        enabled: true,
      ),

      SectionFS(
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
        sortIndex: 3,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: true,
        sectionOfMax: DurationEditor.maxDurations[3] == null ? null : DurationEditor.maxDurations[3]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[3].toDouble(),
      ),
      SectionFS(
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
        sortIndex: 4,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: true,
        sectionOfMax: DurationEditor.maxDurations[2] == null ? null : DurationEditor.maxDurations[2]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[2].toDouble(),
      ),
      SectionFS(
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
        sortIndex: 5,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: true,
        sectionOfMax: DurationEditor.maxDurations[1] == null ? null : DurationEditor.maxDurations[1]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[1].toDouble(),
      ),
      SectionFS(
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
        sortIndex: 6,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: true,
        sectionOfMax: DurationEditor.maxDurations[0] == null ? null : DurationEditor.maxDurations[0]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[0].toDouble(),
      ),

      // TODO: Groups

      const SectionFS(
        name: "Blocked",
        // Localize
        sortIndex: 7,
        type: SectionType.filter,
        sectionOf: SectionOf.isBlocked,
        enabled: true,
      ),

      const SectionFS(
        name: "Temporally Finished",
        // Localize
        sortIndex: 8,
        type: SectionType.filter,
        sectionOf: SectionOf.isTemporallyFinished,
        enabled: true,
      ),

      const SectionFS(
        name: "Finished",
        // Localize
        sortIndex: 9,
        type: SectionType.filter,
        sectionOf: SectionOf.isFinished,
        enabled: true,
      ),

      SectionFS(
        name: localizedText(context).criticalFem(2),
        sortIndex: 10,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: true,
        sectionOfMax: 1.25,
        sectionOfMin: 0.75,
      ),
      SectionFS(
        name: localizedText(context).mandatoryFem(2),
        sortIndex: 11,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: true,
        sectionOfMax: 0.75,
        sectionOfMin: 0.25,
      ),
      SectionFS(
        name: localizedText(context).optional(2),
        sortIndex: 12,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: true,
        sectionOfMax: 0.25,
        sectionOfMin: -0.25,
      ),

      const SectionFS(
        name: "Deleted",
        // Localize
        sortIndex: 13,
        type: SectionType.filter,
        sectionOf: SectionOf.isDeleted,
        enabled: false,
      ),

      const SectionFS(
        name: "Total",
        // Localize
        sortIndex: 1,
        type: SectionType.stat,
        sectionOf: SectionOf.total,
        enabled: true,
      ),

      const SectionFS(
        name: "Minutes Required",
        // Localize
        sortIndex: 2,
        type: SectionType.stat,
        sectionOf: SectionOf.minutesRequired,
        enabled: true,
      ),

      const SectionFS(
        name: "Hours Required",
        // Localize
        sortIndex: 3,
        type: SectionType.stat,
        sectionOf: SectionOf.hoursRequired,
        enabled: true,
      ),

      const SectionFS(
        name: "Working Days Required",
        // Localize
        sortIndex: 4,
        type: SectionType.stat,
        sectionOf: SectionOf.workingDaysRequired,
        enabled: true,
      ),
    };
  }

  static Set<ThingFS> getMatchingAny({Set<ThingFS>? things, required Set<SectionFS> sections}) {
    things ??= LoggedUserProvider.instance.things;

    Set<ThingFS> filtered = {};

    // Remove those that do not match any section
    for (SectionFS section in sections) {
      if (section.type == SectionType.filter && section.enabled) {
        (Set<ThingFS> t, int count) result = section.getMatching(things);
        filtered.addAll(result.$1);
      }
    }

    return filtered;
  }

  /// Use `getMatching(...).$1` to get the fist result (list of matching things) and `getMatching(...).$2` to get the second result (count of the matching things)
  (Set<ThingFS>, int) getMatching(Set<ThingFS> things) {
    switch (sectionOf) {
      case SectionOf.isTask:
        // TODO: Handle this case.
        return (things, things.length);
      case SectionOf.isNote:
        // TODO: Handle this case.
        return ({}, 0);
      case SectionOf.isBehaviourChange:
        // TODO: Handle this case.
        return ({}, 0);
      case SectionOf.duration:
        List<Set<ThingFS>> thingsByDuration = getThingsByDuration(things);
        Set<ThingFS> t = {};
        if ((sectionOfMin ?? 0) >= DurationEditor.minDurations[3] && (sectionOfMax ?? double.infinity) <= DurationEditor.maxDurations[3]!) {
          t = thingsByDuration[3];
        } else if ((sectionOfMin ?? 0) >= DurationEditor.minDurations[2] && (sectionOfMax ?? double.infinity) <= DurationEditor.maxDurations[2]!) {
          t = thingsByDuration[2];
        } else if ((sectionOfMin ?? 0) >= DurationEditor.minDurations[1] && (sectionOfMax ?? double.infinity) <= DurationEditor.maxDurations[1]!) {
          t = thingsByDuration[1];
        } else if ((sectionOfMin ?? 0) >= DurationEditor.minDurations[0] && (sectionOfMax ?? double.infinity) <= DurationEditor.maxDurations[0]!) {
          t = thingsByDuration[0];
        }
        return (t, t.length);
      case SectionOf.fromGroup:
      // TODO: Handle this case.
      case SectionOf.isBlocked:
        Set<ThingFS> t = things.where((element) => element.blocked()).toSet();
        return (t, t.length);
      case SectionOf.isTemporallyFinished:
        Set<ThingFS> t = things.where((element) => element.temporallyFinished()).toSet();
        return (t, t.length);
      case SectionOf.isFinished:
        Set<ThingFS> t = things.where((element) => element.finished()).toSet();
        return (t, t.length);
      case SectionOf.isDeleted:
        Set<ThingFS> t = things.where((element) => element.deletionDate != null).toSet();
        return (t, t.length);
      case SectionOf.importance:
        List<Set<ThingFS>> thingsByImportance = getThingsByImportance(things);
        Set<ThingFS> t = {};
        if ((sectionOfMin ?? 0) >= -0.25 && (sectionOfMax ?? double.infinity) <= 0.25) t = thingsByImportance[0];
        if ((sectionOfMin ?? 0) >= 0.25 && (sectionOfMax ?? double.infinity) <= 0.75) t = thingsByImportance[1];
        if ((sectionOfMin ?? 0) >= 0.75 && (sectionOfMax ?? double.infinity) <= 1.25) t = thingsByImportance[2];
        return (t, t.length);
      case SectionOf.total:
        return (things, things.length);
      case SectionOf.minutesRequired:
        int minutes = 0;
        for (ThingFS element in things) {
          minutes += element.expectedDuration.inMinutes;
        }
        return ({}, minutes);
      case SectionOf.hoursRequired:
        int hours = 0;
        for (ThingFS element in things) {
          hours += element.expectedDuration.inHours;
        }
        return ({}, hours);
      case SectionOf.workingDaysRequired:
        int hours = 0;
        for (ThingFS element in things) {
          hours += element.expectedDuration.inHours;
        }
        return ({}, (hours / 8).ceil());
      default:
        Debug.logWarning(true, "Unrecognized section: $sectionOf");
        return ({}, -1);
    }
  }

  List<Set<ThingFS>> getThingsByDuration(Set<ThingFS> thingsToDo) {
    Set<ThingFS> short = {}, medium = {}, long = {}, veryLong = {};
    for (var thing in thingsToDo) {
      if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[1]) {
        short.add(thing);
      } else if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[2]) {
        medium.add(thing);
      } else if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[3]) {
        long.add(thing);
      } else {
        veryLong.add(thing);
      }
    }

    return [short, medium, long, veryLong];
  }

  List<Set<ThingFS>> getThingsByImportance(Set<ThingFS> thingsToDo) {
    Set<ThingFS> critical = {}, mandatory = {}, optional = {};
    for (var thing in thingsToDo) {
      if (thing.importance == 0) {
        optional.add(thing);
      } else if (thing.importance == 1) {
        critical.add(thing);
      } else {
        mandatory.add(thing);
      }
    }

    return [optional, mandatory, critical];
  }
}

enum SectionType {
  @JsonValue(0)
  filter,
  @JsonValue(1)
  stat
}

enum SectionOf {
  @JsonValue(0)
  isTask,
  @JsonValue(1)
  isNote,
  @JsonValue(2)
  isBehaviourChange,
  @JsonValue(3)
  duration,
  @JsonValue(4)
  fromGroup,
  @JsonValue(5)
  isBlocked,
  @JsonValue(6)
  isTemporallyFinished,
  @JsonValue(7)
  isFinished,
  @JsonValue(8)
  isDeleted,
  @JsonValue(9)
  importance,
  @JsonValue(10)
  total,
  @JsonValue(11)
  minutesRequired,
  @JsonValue(12)
  hoursRequired,
  @JsonValue(13)
  workingDaysRequired,
}
