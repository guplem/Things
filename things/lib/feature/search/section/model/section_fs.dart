// ignore_for_file: invalid_annotation_target

import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:uuid/uuid.dart";

// MANDATORY PARTS (rename each line for each model)
part "section_fs.freezed.dart";

part "section_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class SectionFS with _$SectionFS {
  const factory SectionFS({
    String? id,
    @Default("Section") final String name,
    @Default(0) final int sortIndex,
    @Default(-1) final int group,
    @Default(true) final bool enabled,
    @Default(SectionType.filter) final SectionType type,
    @Default(SectionOf.type) final SectionOf sectionOf,
    final String? sectionOfId,
    final double? sectionOfMax,
    final double? sectionOfMin,
    @JsonKey(includeToJson: false, includeFromJson: false) final int? matchCount,
    @JsonKey(includeToJson: false, includeFromJson: false) final Set<ThingFS>? matchingThings,
    @JsonKey(includeToJson: false, includeFromJson: false) @Default(true) final bool invalidCache,
  }) = _SectionFS;

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const SectionFS._();

  factory SectionFS.fromJson(Map<String, Object?> json) => _$SectionFSFromJson(json);

  @override
  String toString() {
    return toJson().toString();
  }

  int get count => matchCount ?? matchingThings?.length ?? -1;

  bool get canBeToggledOnAndOff => type != SectionType.stat;

  static const String _statusToDoId = "statusToDoId";
  static const String _statusBlockedId = "statusBlockedId";

  static const String _statusNotStartedId = "statusNotStartedId";
  static const String _statusOngoingId = "statusOngoingId";
  static const String _statusTemporallyFinishedId = "statusTemporallyFinishedId";
  static const String _statusFinishedId = "statusFinishedId";

  static const String _requiredMinutesId = "requiredMinutesId";
  static const String _requiredHoursId = "requiredHoursId";

  // ignore: unused_field
  static const String _requiredWorkDaysId = "requiredWorkDaysId";

  static const String _deletedId = "deletedId";
  static const String _notDeletedId = "notDeletedId";

  static Set<SectionFS> defaultSections(BuildContext context) {
    return {
      /////////////////////////////// FILTERS ///////////////////////////////

      // SectionFS(
      // id: const Uuid().v1(),
      //   name: "Task",
      //   // Localize
      //   sortIndex: 0,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),
      // SectionFS(
      // id: const Uuid().v1(),
      //   name: "Note",
      //   // Localize
      //   sortIndex: 1,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),
      // SectionFS(
      // id: const Uuid().v1(),
      //   name: "Habit Change",
      //   // Localize
      //   sortIndex: 2,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),

      SectionFS(
        id: const Uuid().v1(),
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
        sortIndex: 3,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[3] == null ? null : DurationEditor.maxDurations[3]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[3].toDouble(),
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
        sortIndex: 4,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[2] == null ? null : DurationEditor.maxDurations[2]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[2].toDouble(),
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
        sortIndex: 5,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[1] == null ? null : DurationEditor.maxDurations[1]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[1].toDouble(),
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: getDurationText(context, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
        sortIndex: 6,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[0] == null ? null : DurationEditor.maxDurations[0]!.toDouble(),
        sectionOfMin: DurationEditor.minDurations[0].toDouble(),
      ),

      // TODO: Groups

      SectionFS(
        id: const Uuid().v1(),
        name: "Ready To do",
        // Localize
        sortIndex: 7,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusToDoId,
        enabled: false,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: "Blocked",
        // Localize
        sortIndex: 8,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusBlockedId,
        enabled: false,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: "Not Started",
        // Localize
        sortIndex: 9,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusNotStartedId,
        enabled: true,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: "Ongoing",
        // Localize
        sortIndex: 10,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusOngoingId,
        enabled: true,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: "Temporally Finished",
        // Localize
        sortIndex: 11,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusTemporallyFinishedId,
        enabled: true,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: "Finished",
        // Localize
        sortIndex: 12,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusFinishedId,
        enabled: false,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: localizedText(context).criticalFem(2),
        sortIndex: 13,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 1.25,
        sectionOfMin: 0.75,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: localizedText(context).mandatoryFem(2),
        sortIndex: 14,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.75,
        sectionOfMin: 0.25,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: localizedText(context).optional(2),
        sortIndex: 15,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.25,
        sectionOfMin: -0.25,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: "Not Deleted",
        // Localize
        sortIndex: 16,
        type: SectionType.filter,
        sectionOf: SectionOf.archive,
        sectionOfId: _notDeletedId,
        enabled: true,
      ),
      SectionFS(
        id: const Uuid().v1(),
        name: "Deleted",
        // Localize
        sortIndex: 17,
        type: SectionType.filter,
        sectionOf: SectionOf.archive,
        sectionOfId: _deletedId,
        enabled: false,
      ),

      /////////////////////////////// STATS ///////////////////////////////

      SectionFS(
        id: const Uuid().v1(),
        name: "Total",
        // Localize
        sortIndex: 1,
        type: SectionType.stat,
        sectionOf: SectionOf.total,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: "Minutes Required",
        // Localize
        sortIndex: 2,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredMinutesId,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: "Hours Required",
        // Localize
        sortIndex: 3,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredHoursId,
      ),

      SectionFS(
        id: const Uuid().v1(),
        name: "Working Days Required",
        // Localize
        sortIndex: 4,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredWorkDaysId,
      ),
    };
  }

  /// ThingsToMatch is the set of things that will be filtered by the sections
  static Future<Set<ThingFS>> getMatchingAny({bool invalidateAllCaches = false, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing, required Set<SectionFS> sections}) async {
    date ??= DateTime.now();
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    // Sections with different "sectionOf" use an AND operator with sections with other "sectionOf"
    // Sections with the same "sectionOf" use an OR operator with sections with the same "sectionOf"
    Set<Set<ThingFS>> filteredPerSection = {};
    for (SectionOf sectionOf in SectionOf.values) {
      Set<SectionFS> relatedSections = sections.where((element) => element.sectionOf == sectionOf && element.enabled == true && element.type == SectionType.filter).toSet();
      if (relatedSections.isNotEmpty) {
        Set<ThingFS> thingsWithSameSectionOf = {};
        for (SectionFS section in relatedSections) {
          thingsWithSameSectionOf.addAll((await section.getMatching(
              forceInvalidCache: section.invalidCache || invalidateAllCaches || section.matchingThings == null, thingsToMatch: thingsToMatch, date: date, user: user, allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing)));
        }
        filteredPerSection.add(thingsWithSameSectionOf);
      }
    }

    // return only those ThingFS that are in all the sets within filteredPerSection
    if (filteredPerSection.isNotEmpty) {
      Set<ThingFS> filtered = filteredPerSection.first;
      for (Set<ThingFS> set in filteredPerSection) {
        filtered = filtered.intersection(set);
      }
      return filtered;
    }

    return {};
  }

  Future<Set<ThingFS>> getMatching({required bool forceInvalidCache, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing}) async {
    date ??= DateTime.now();
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    SectionFS? updatedSection;

    if (invalidCache || forceInvalidCache || matchingThings == null) {
      updatedSection = await _getUpdatedSectionWithMatching(thingsToMatch: thingsToMatch, date: date, user: user, allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);
    }

    return updatedSection?.matchingThings ?? matchingThings ?? {};
  }

  /// Use `getMatching(...).$1` to get the fist result (list of matching things) and `getMatching(...).$2` to get the second result (count of the matching things)
  /// ThingsToMatch is the set of things that will be filtered by this section
  Future<SectionFS> _getUpdatedSectionWithMatching({Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing}) async {
    date ??= DateTime.now();
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    Set<ThingFS>? matchingThings = {};
    int? matchCount;

    switch (sectionOf) {
      case SectionOf.type:
        Set<ThingFS> t = {};
        // TODO: Handle this (task vs note vs behaviour change)
        if (true) t = thingsToMatch;
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.duration:
        List<Set<ThingFS>> thingsByDuration = _getThingsByDuration(thingsToMatch);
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
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.group:
      // TODO: Handle this case.

      case SectionOf.readiness:
        Set<ThingFS> t = {};
        if (sectionOfId == _statusToDoId) {
          t = thingsToMatch.where((element) => element.readyToDo(date: date, user: user, allDependencies: allDependencies, allThings: allThings)).toSet();
        } else if (sectionOfId == _statusBlockedId) {
          t = thingsToMatch.where((element) => element.blocked(date: date, user: user, allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing)).toSet();
        }
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.completion:
        Set<ThingFS> t = {};
        if (sectionOfId == _statusTemporallyFinishedId) {
          t = thingsToMatch.where((element) => element.temporallyFinished(date: date)).toSet();
        } else if (sectionOfId == _statusFinishedId) {
          t = thingsToMatch.where((element) => element.finished(date: date)).toSet();
        } else if (sectionOfId == _statusNotStartedId) {
          t = thingsToMatch.where((element) => element.notStarted(date: date)).toSet();
        } else if (sectionOfId == _statusOngoingId) {
          t = thingsToMatch.where((element) => element.ongoing(date: date)).toSet();
        }
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.archive:
        Set<ThingFS> t = {};
        if (sectionOfId == _notDeletedId) {
          t = thingsToMatch.where((element) => !element.deleted(date: date)).toSet();
        } else if (sectionOfId == _deletedId) {
          t = thingsToMatch.where((element) => element.deleted(date: date)).toSet();
        }
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.importance:
        List<Set<ThingFS>> thingsByImportance = _getThingsByImportance(thingsToMatch);
        Set<ThingFS> t = {};
        if ((sectionOfMin ?? 0) >= -0.25 && (sectionOfMax ?? double.infinity) <= 0.25) {
          t = thingsByImportance[0];
        } else if ((sectionOfMin ?? 0) >= 0.25 && (sectionOfMax ?? double.infinity) <= 0.75) {
          t = thingsByImportance[1];
        } else if ((sectionOfMin ?? 0) >= 0.75 && (sectionOfMax ?? double.infinity) <= 1.25) {
          t = thingsByImportance[2];
        }
        matchingThings = t;
        matchCount = null;
        break;

      case SectionOf.total:
        matchingThings = thingsToMatch;
        matchCount = null;
        break;

      case SectionOf.timeRequired:
        if (sectionOfId == _requiredMinutesId) {
          int minutes = 0;
          for (ThingFS element in thingsToMatch) {
            minutes += element.expectedDuration.inMinutes;
          }
          matchingThings = thingsToMatch;
          matchCount = minutes;
          break;
        }
        int hours = 0;
        for (ThingFS element in thingsToMatch) {
          hours += element.expectedDuration.inHours;
        }
        matchingThings = thingsToMatch;
        matchCount = sectionOfId == _requiredHoursId ? hours : (hours / 8).ceil();
        break;

      default:
        Debug.logWarning(true, "Unrecognized section: $sectionOf");
        matchingThings = null;
        matchCount = null;
        break;
    }

    return copyWith(matchingThings: matchingThings, matchCount: matchCount, invalidCache: false);
  }

  // TODO: Remove and calculate it dynamically with the section min and max in the "getMatching" method
  List<Set<ThingFS>> _getThingsByDuration(Set<ThingFS> thingsToDo) {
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

  // TODO: Remove and calculate it dynamically with the section min and max in the "getMatching" method
  List<Set<ThingFS>> _getThingsByImportance(Set<ThingFS> thingsToDo) {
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
  type,
  @JsonValue(1)
  importance,
  @JsonValue(2)
  duration,
  @JsonValue(3)
  group,
  @JsonValue(4)
  readiness,
  @JsonValue(5)
  completion,
  @JsonValue(6)
  archive,
  @JsonValue(7)
  total,
  @JsonValue(8)
  timeRequired,
}
