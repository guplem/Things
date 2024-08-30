// ignore_for_file: invalid_annotation_target

import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/auth/logged_user_service.dart";

import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/router/app_router.dart";
import "package:uuid/uuid.dart";

part "search_section.mapper.dart";

@MappableClass()
class SearchSection with SearchSectionMappable {
  final String? id;
  final String name;
  final int sortIndex;
  final int group;
  final bool enabled;
  final SectionType type;
  final SectionOf sectionOf;
  final String? sectionOfId;
  final double? sectionOfMax;
  final double? sectionOfMin;
  final int? displayedNumber; // includeToJson: false, includeFromJson: false
  final Set<ThingFS>? matchingThings; // includeToJson: false, includeFromJson: false
  final bool invalidCache; // includeToJson: false, includeFromJson: false

  SearchSection({
    this.id,
    this.name = "Section",
    this.sortIndex = 0,
    this.group = -1,
    this.enabled = true,
    this.type = SectionType.filter,
    this.sectionOf = SectionOf.type,
    this.sectionOfId,
    this.sectionOfMax,
    this.sectionOfMin,
    this.displayedNumber,
    this.matchingThings,
    this.invalidCache = true,
  });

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

  static Set<SearchSection> defaultSections([BuildContext? context]) {
    BuildContext contextFallback = context ?? AppRouter().context!;

    return {
      /////////////////////////////// FILTERS ///////////////////////////////

      // Section(
      // id: const Uuid().v1(),
      //   name: "Task",
      //   // Localize
      //   sortIndex: 0,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),
      // Section(
      // id: const Uuid().v1(),
      //   name: "Note",
      //   // Localize
      //   sortIndex: 1,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),
      // Section(
      // id: const Uuid().v1(),
      //   name: "Habit Change",
      //   // Localize
      //   sortIndex: 2,
      //   type: SectionType.filter,
      //   sectionOf: SectionOf.type,
      //   enabled: true,
      // ),

      SearchSection(
        id: const Uuid().v1(),
        name: getDurationText(contextFallback, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
        sortIndex: 3,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[3]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[3].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: getDurationText(contextFallback, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
        sortIndex: 4,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[2]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[2].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: getDurationText(contextFallback, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
        sortIndex: 5,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[1]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[1].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: getDurationText(contextFallback, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
        sortIndex: 6,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[0]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[0].toDouble(),
      ),

      // TODO: Groups

      SearchSection(
        id: const Uuid().v1(),
        name: "Ready To do",
        // Localize
        sortIndex: 7,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusToDoId,
        enabled: false,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: "Blocked",
        // Localize
        sortIndex: 8,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusBlockedId,
        enabled: false,
      ),

      SearchSection(
        id: const Uuid().v1(),
        name: "Not Started",
        // Localize
        sortIndex: 9,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusNotStartedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: "Ongoing",
        // Localize
        sortIndex: 10,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusOngoingId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: "Temporally Finished",
        // Localize
        sortIndex: 11,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusTemporallyFinishedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: "Finished",
        // Localize
        sortIndex: 12,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusFinishedId,
        enabled: false,
      ),

      SearchSection(
        id: const Uuid().v1(),
        name: localizedText(contextFallback).importanceMaxFem(2),
        sortIndex: 13,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 1.25,
        sectionOfMin: 0.75,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: localizedText(contextFallback).importanceMidFem(2),
        sortIndex: 14,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.75,
        sectionOfMin: 0.5,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: localizedText(contextFallback).importanceMinFem(2),
        sortIndex: 15,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.5,
        sectionOfMin: 0.25,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: localizedText(contextFallback).importanceNoneFem(2),
        sortIndex: 16,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.25,
        sectionOfMin: -0.25,
      ),

      SearchSection(
        id: const Uuid().v1(),
        name: "Not Deleted",
        // Localize
        sortIndex: 17,
        type: SectionType.filter,
        sectionOf: SectionOf.archive,
        sectionOfId: _notDeletedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        name: "Deleted",
        // Localize
        sortIndex: 18,
        type: SectionType.filter,
        sectionOf: SectionOf.archive,
        sectionOfId: _deletedId,
        enabled: false,
      ),

      /////////////////////////////// STATS ///////////////////////////////

      SearchSection(
        id: const Uuid().v1(),
        name: "Total",
        // Localize
        sortIndex: 1,
        type: SectionType.stat,
        sectionOf: SectionOf.total,
      ),

      SearchSection(
        id: const Uuid().v1(),
        name: "Minutes Required",
        // Localize
        sortIndex: 2,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredMinutesId,
      ),

      SearchSection(
        id: const Uuid().v1(),
        name: "Hours Required",
        // Localize
        sortIndex: 3,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredHoursId,
      ),

      SearchSection(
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
  static Future<Set<SearchSection>> getAllSectionsWithUpdatedMatches(
      {bool invalidateAllCaches = false, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing, required Set<SearchSection> sections}) async {
    date ??= DateTime.now();
    user ??= LoggedUserService().userNotifier.value!;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    allThings ??= LoggedUserService().thingsNotifier.value;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    Set<SearchSection> matchingPerSection = {};
    for (SearchSection section in sections) {
      matchingPerSection.add(await section.getMatching(forceInvalidCache: invalidateAllCaches, thingsToMatch: thingsToMatch, date: date, user: user, allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing));
    }
    return matchingPerSection;
  }

  Future<SearchSection> getMatching({required bool forceInvalidCache, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing}) async {
    date ??= DateTime.now();
    user ??= LoggedUserService().userNotifier.value!;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    allThings ??= LoggedUserService().thingsNotifier.value;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    SearchSection updatedSection = this;

    if (invalidCache || forceInvalidCache || matchingThings == null) {
      // Debug.logDev("Updating matching things of section with name '$name' and id: $id\nReason: ${invalidCache ? "invalidCache" : forceInvalidCache ? "forceInvalidCache" : "matchingThings == null"}");
      updatedSection = await _getUpdatedSectionWithMatching(thingsToMatch: thingsToMatch, date: date, user: user, allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);
    }

    return updatedSection;
  }

  /// Use `getMatching(...).$1` to get the fist result (list of matching things) and `getMatching(...).$2` to get the second result (count of the matching things)
  /// ThingsToMatch is the set of things that will be filtered by this section
  Future<SearchSection> _getUpdatedSectionWithMatching({Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing}) async {
    date ??= DateTime.now();
    user ??= LoggedUserService().userNotifier.value!;
    allDependencies ??= LoggedUserService().dependenciesNotifier.value;
    allThings ??= LoggedUserService().thingsNotifier.value;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);

    Set<ThingFS>? matchingThings = {};

    switch (sectionOf) {
      case SectionOf.type:
        Set<ThingFS> t = {};
        // TODO: Handle this (task vs note vs behaviour change)
        if (true) t = thingsToMatch;
        matchingThings = t;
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
        break;

      case SectionOf.group:
      // TODO: Handle this case.

      case SectionOf.readiness:
        Set<ThingFS> t = {};
        if (sectionOfId == _statusToDoId) {
          t = thingsToMatch.where((element) => element.readyToDo(date: date, user: user, allDependencies: allDependencies, allThings: allThings)).toSet();
        } else if (sectionOfId == _statusBlockedId) {
          t = thingsToMatch
              .where((element) => element.blocked(date: date, endAvailableTime: user == null ? null : date?.add(user.remainingAvailableTime(date: date)), allDependencies: allDependencies, allThings: allThings, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing))
              .toSet();
        }
        matchingThings = t;
        break;

      case SectionOf.completion:
        Set<ThingFS> t = {};
        if (sectionOfId == _statusTemporallyFinishedId) {
          t = thingsToMatch.where((element) => element.temporallyFinished(date: date)).toSet();
        } else if (sectionOfId == _statusFinishedId) {
          t = thingsToMatch.where((element) => element.fullyFinished(date: date)).toSet();
        } else if (sectionOfId == _statusNotStartedId) {
          t = thingsToMatch.where((element) => element.notStarted(date: date)).toSet();
        } else if (sectionOfId == _statusOngoingId) {
          t = thingsToMatch.where((element) => element.ongoing(date: date)).toSet();
        }
        matchingThings = t;
        break;

      case SectionOf.archive:
        Set<ThingFS> t = {};
        if (sectionOfId == _notDeletedId) {
          t = thingsToMatch.where((element) => !element.deleted(date: date)).toSet();
        } else if (sectionOfId == _deletedId) {
          t = thingsToMatch.where((element) => element.deleted(date: date)).toSet();
        }
        matchingThings = t;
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
        break;

      case SectionOf.total:
        matchingThings = thingsToMatch;
        break;

      case SectionOf.timeRequired:
        matchingThings = thingsToMatch;
        break;

      default:
        Debug.logWarning(true, "Unrecognized section: $sectionOf");
        matchingThings = null;
        break;
    }

    return copyWith(matchingThings: matchingThings, displayedNumber: null, invalidCache: false);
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

  /// Returns a count of the Section taking into account all the things that are being displayed
  /// Example, calculate the number of things that are "Finished" (out of the ones that will be displayed/filtered)
  /// or, calculate the time it takes to complete all the things (out of the ones that will be displayed/filtered)
  int? calculateDisplayedNumber({required Set<ThingFS> outOf}) {
    if (type == SectionType.filter) {
      return matchingThings?.where((element) => outOf.contains(element)).length;
    } else {
      switch (sectionOf) {
        case SectionOf.total:
          return outOf.length;

        case SectionOf.timeRequired:
          int minutes = 0;
          for (ThingFS thing in outOf) {
            minutes += thing.expectedDuration.inMinutes;
          }
          if (sectionOfId == _requiredMinutesId) {
            return minutes;
          }
          int hours = (minutes / 60).ceil();
          return sectionOfId == _requiredHoursId ? hours : (hours / 8).ceil();

        default:
          Debug.logWarning(true, "Section $sectionOf (which is a $type) has not been contemplated to be calculate its 'displayed number'");
          return -1;
      }
    }
  }
}

@MappableEnum(mode: ValuesMode.indexed)
enum SectionType { filter, stat }

@MappableEnum(mode: ValuesMode.indexed)
enum SectionOf {
  type,
  importance,
  duration,
  group,
  readiness,
  completion,
  archive,
  total,
  timeRequired,
}
