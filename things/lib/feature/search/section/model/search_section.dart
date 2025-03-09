// ignore_for_file: invalid_annotation_target

import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:uuid/uuid.dart";

part "search_section.mapper.dart";

@MappableClass()
class SearchSection with SearchSectionMappable {
  final String? id;
  String? _name;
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
  final bool invalidCachedMatches; // includeToJson: false, includeFromJson: false
  final String Function(dynamic context) nameFunction;

  SearchSection({
    this.id,
    required this.sortIndex,
    this.group = -1,
    this.enabled = true,
    required this.type,
    required this.sectionOf,
    this.sectionOfId,
    this.sectionOfMax,
    this.sectionOfMin,
    this.displayedNumber,
    this.matchingThings,
    this.invalidCachedMatches = true,
    required this.nameFunction,
  });

  String name(BuildContext context) {
    _name ??= nameFunction(context);
    return _name!;
  }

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

  /// Returns a set of default sections that are used in the search screen
  static Set<SearchSection> defaultSections() {
    return {
      /////////////////////////////// FILTERS ///////////////////////////////

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
        sortIndex: 3,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[3]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[3].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
        sortIndex: 4,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[2]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[2].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
        sortIndex: 5,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[1]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[1].toDouble(),
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
        sortIndex: 6,
        type: SectionType.filter,
        sectionOf: SectionOf.duration,
        enabled: false,
        sectionOfMax: DurationEditor.maxDurations[0]?.toDouble(),
        sectionOfMin: DurationEditor.minDurations[0].toDouble(),
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Ready To do",
        // Localize
        sortIndex: 7,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusToDoId,
        enabled: false,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Blocked",
        // Localize
        sortIndex: 8,
        type: SectionType.filter,
        sectionOf: SectionOf.readiness,
        sectionOfId: _statusBlockedId,
        enabled: false,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Not Started",
        // Localize
        sortIndex: 9,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusNotStartedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Ongoing",
        // Localize
        sortIndex: 10,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusOngoingId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Temporally Finished",
        // Localize
        sortIndex: 11,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusTemporallyFinishedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Finished",
        // Localize
        sortIndex: 12,
        type: SectionType.filter,
        sectionOf: SectionOf.completion,
        sectionOfId: _statusFinishedId,
        enabled: false,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => localizedText(context).importanceMaxFem(2),
        sortIndex: 13,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 1.25,
        sectionOfMin: 0.75,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => localizedText(context).importanceMidFem(2),
        sortIndex: 14,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.75,
        sectionOfMin: 0.5,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => localizedText(context).importanceMinFem(2),
        sortIndex: 15,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.5,
        sectionOfMin: 0.25,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => localizedText(context).importanceNoneFem(2),
        sortIndex: 16,
        type: SectionType.filter,
        sectionOf: SectionOf.importance,
        enabled: false,
        sectionOfMax: 0.25,
        sectionOfMin: -0.25,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Not Deleted",
        // Localize
        sortIndex: 17,
        type: SectionType.filter,
        sectionOf: SectionOf.archive,
        sectionOfId: _notDeletedId,
        enabled: true,
      ),
      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Deleted",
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
        nameFunction: (context) => "Total",
        // Localize
        sortIndex: 1,
        type: SectionType.stat,
        sectionOf: SectionOf.total,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Minutes Required",
        // Localize
        sortIndex: 2,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredMinutesId,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Hours Required",
        // Localize
        sortIndex: 3,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredHoursId,
      ),

      SearchSection(
        id: const Uuid().v1(),
        nameFunction: (context) => "Working Days Required",
        // Localize
        sortIndex: 4,
        type: SectionType.stat,
        sectionOf: SectionOf.timeRequired,
        sectionOfId: _requiredWorkDaysId,
      ),
    };
  }

  /// Returns a set of sections with the matches updated only if the cache was invalidated
  static Future<Set<SearchSection>> getAllSectionsWithUpdatedInvalidatedMatches({required Set<SearchSection> sections}) async {
    Set<SearchSection> matchesPerSection = {};
    Debug.logDev("Requesting all sections with updated matches");
    for (SearchSection section in sections) {
      matchesPerSection.add(await section.getMatchingWithUpdatedInvalidated());
    }
    return matchesPerSection;
  }

  /// Returns a section with the matches updated only if the cache was invalidated
  Future<SearchSection> getMatchingWithUpdatedInvalidated() async {
    SearchSection updatedSection = this;

    if (invalidCachedMatches) {
      updatedSection = await _getUpdatedSectionWithMatching();
    }

    return updatedSection;
  }

  /// Returns a copy of the section with the matches updated
  Future<SearchSection> _getUpdatedSectionWithMatching() async {
    Debug.logWarningIf(invalidCachedMatches == false, "The matches are being recalculated even though the cache has not been invalidated");
    Debug.logDev("Recalculating matches for section $name");

    UserFS user = LoggedUserService().userNotifier.value!;
    DateTime date = DateTime.now();
    Set<ThingFS> thingsToMatch = ThingRepository().rawData;
    Set<ThingFS>? matchingThings = {};

    switch (sectionOf) {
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
        Debug.logDev("Filtering using a section of type ${type.name} has not been implemented yet");
        break;

      case SectionOf.readiness:
        Set<ThingFS> t = {};
        if (sectionOfId == _statusToDoId) {
          t = thingsToMatch.where((element) => element.readyToDo(date: date, allThings: thingsToMatch)).toSet();
        } else if (sectionOfId == _statusBlockedId) {
          t = thingsToMatch
              .where((element) => element.blocked(
                    date: date,
                    endAvailableTime: date.add(user.remainingAvailableTime(date: date)),
                    allThings: thingsToMatch,
                  ))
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
    }

    return copyWith(matchingThings: matchingThings, invalidCachedMatches: false);
  }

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
  int? getDisplayedNumber({required Set<ThingFS> outOf}) {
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
          Debug.logWarning("Section $sectionOf (which is a $type) has not been contemplated to be calculate its 'displayed number'");
          return -1;
      }
    }
  }
}

@MappableEnum(mode: ValuesMode.indexed)
enum SectionType { filter, stat }

@MappableEnum(mode: ValuesMode.indexed)
enum SectionOf {
  importance,
  duration,
  group,
  readiness,
  completion,
  archive,
  total,
  timeRequired,
}
