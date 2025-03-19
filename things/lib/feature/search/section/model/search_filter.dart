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

part "search_filter.mapper.dart";

@MappableClass()
class SearchFilter with SearchFilterMappable {
  final String? id;
  String? _name;
  final int sortIndex;
  final int group;
  final bool enabled;
  final FilterSection filterSection;
  final double? filterMax;
  final double? filterMin;
  final int? displayedNumber; // includeToJson: false, includeFromJson: false
  final Set<ThingFS>? matchingThings; // includeToJson: false, includeFromJson: false
  final bool invalidCachedMatches; // includeToJson: false, includeFromJson: false
  final String Function(dynamic context) nameFunction;

  SearchFilter({
    required this.id,
    required this.sortIndex,
    this.group = -1,
    this.enabled = true,
    required this.filterSection,
    this.filterMax,
    this.filterMin,
    this.displayedNumber,
    this.matchingThings,
    this.invalidCachedMatches = true,
    required this.nameFunction,
  });

  String name(BuildContext context) {
    _name ??= nameFunction(context);
    return _name!;
  }

  static const String _statusToDoId = "statusToDoId";
  static const String _statusBlockedId = "statusBlockedId";
  static const String _statusNotStartedId = "statusNotStartedId";
  static const String _statusOngoingId = "statusOngoingId";
  static const String _statusTemporallyFinishedId = "statusTemporallyFinishedId";
  static const String _statusFinishedId = "statusFinishedId";
  static const String _deletedId = "deletedId";
  static const String _notDeletedId = "notDeletedId";
  static const String _durationVeryLongId = "durationVeryLongId";
  static const String _durationLongId = "durationLongId";
  static const String _durationMediumId = "durationMediumId";
  static const String _durationShortId = "durationShortId";
  static const String _importanceMaxId = "importanceMaxId";
  static const String _importanceMidId = "importanceMidId";
  static const String _importanceMinId = "importanceMinId";
  static const String _importanceNoneId = "importanceNoneId";

  /// Returns a set of default filters that are used in the search screen
  static Set<SearchFilter> defaultFilters() {
    return {
      SearchFilter(
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
        sortIndex: 3,
        filterSection: FilterSection.duration,
        enabled: false,
        filterMax: DurationEditor.maxDurations[3]?.toDouble(),
        filterMin: DurationEditor.minDurations[3].toDouble(),
        id: _durationVeryLongId,
      ),
      SearchFilter(
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
        sortIndex: 4,
        filterSection: FilterSection.duration,
        enabled: false,
        filterMax: DurationEditor.maxDurations[2]?.toDouble(),
        filterMin: DurationEditor.minDurations[2].toDouble(),
        id: _durationLongId,
      ),
      SearchFilter(
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
        sortIndex: 5,
        filterSection: FilterSection.duration,
        enabled: false,
        filterMax: DurationEditor.maxDurations[1]?.toDouble(),
        filterMin: DurationEditor.minDurations[1].toDouble(),
        id: _durationMediumId,
      ),
      SearchFilter(
        nameFunction: (context) => getDurationText(context, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
        sortIndex: 6,
        filterSection: FilterSection.duration,
        enabled: false,
        filterMax: DurationEditor.maxDurations[0]?.toDouble(),
        filterMin: DurationEditor.minDurations[0].toDouble(),
        id: _durationShortId,
      ),
      SearchFilter(
        nameFunction: (context) => "Ready To do",
        // Localize
        sortIndex: 7,
        filterSection: FilterSection.readiness,
        id: _statusToDoId,
        enabled: false,
      ),
      SearchFilter(
        nameFunction: (context) => "Blocked",
        // Localize
        sortIndex: 8,
        filterSection: FilterSection.readiness,
        id: _statusBlockedId,
        enabled: false,
      ),
      SearchFilter(
        nameFunction: (context) => "Not Started",
        // Localize
        sortIndex: 9,
        filterSection: FilterSection.completion,
        id: _statusNotStartedId,
        enabled: true,
      ),
      SearchFilter(
        nameFunction: (context) => "Ongoing",
        // Localize
        sortIndex: 10,
        filterSection: FilterSection.completion,
        id: _statusOngoingId,
        enabled: true,
      ),
      SearchFilter(
        nameFunction: (context) => "Temporally Finished",
        // Localize
        sortIndex: 11,
        filterSection: FilterSection.completion,
        id: _statusTemporallyFinishedId,
        enabled: true,
      ),
      SearchFilter(
        nameFunction: (context) => "Finished",
        // Localize
        sortIndex: 12,
        filterSection: FilterSection.completion,
        id: _statusFinishedId,
        enabled: false,
      ),
      SearchFilter(
        nameFunction: (context) => localizedText(context).importanceMaxFem(2),
        sortIndex: 13,
        filterSection: FilterSection.importance,
        enabled: false,
        filterMax: 1.25,
        filterMin: 0.75,
        id: _importanceMaxId,
      ),
      SearchFilter(
        nameFunction: (context) => localizedText(context).importanceMidFem(2),
        sortIndex: 14,
        filterSection: FilterSection.importance,
        enabled: false,
        filterMax: 0.75,
        filterMin: 0.5,
        id: _importanceMidId,
      ),
      SearchFilter(
        nameFunction: (context) => localizedText(context).importanceMinFem(2),
        sortIndex: 15,
        filterSection: FilterSection.importance,
        enabled: false,
        filterMax: 0.5,
        filterMin: 0.25,
        id: _importanceMinId,
      ),
      SearchFilter(
        nameFunction: (context) => localizedText(context).importanceNoneFem(2),
        sortIndex: 16,
        filterSection: FilterSection.importance,
        enabled: false,
        filterMax: 0.25,
        filterMin: -0.25,
        id: _importanceNoneId,
      ),
      SearchFilter(
        nameFunction: (context) => "Not Deleted",
        // Localize
        sortIndex: 17,
        filterSection: FilterSection.archive,
        id: _notDeletedId,
        enabled: true,
      ),
      SearchFilter(
        nameFunction: (context) => "Deleted",
        // Localize
        sortIndex: 18,
        filterSection: FilterSection.archive,
        id: _deletedId,
        enabled: false,
      ),
    };
  }

  /// Returns a set of filters with the matches updated only if the cache was invalidated, otherwise it returns the same matches
  static Future<Set<SearchFilter>> getAllFiltersWithUpdatedInvalidatedMatches({required Set<SearchFilter> filters}) async {
    Set<SearchFilter> matchesPerFilter = {};
    for (SearchFilter filter in filters) {
      matchesPerFilter.add(filter.invalidCachedMatches ? await filter._getUpdatedFilterWithMatchingThings() : filter);
    }
    return matchesPerFilter;
  }

  /// Returns a copy of the filter with the matches updated
  Future<SearchFilter> _getUpdatedFilterWithMatchingThings() async {
    Debug.logWarningIf(invalidCachedMatches == false, "The matches are being recalculated even though the cache has not been invalidated");

    UserFS user = LoggedUserService().userNotifier.value!;
    DateTime date = DateTime.now();
    Set<ThingFS> thingsToMatch = ThingRepository().rawData;
    Set<ThingFS>? matchingThings = {};

    switch (filterSection) {
      case FilterSection.duration:
        List<Set<ThingFS>> thingsByDuration = _getThingsByDuration(thingsToMatch);
        Set<ThingFS> t = {};
        if ((filterMin ?? 0) >= DurationEditor.minDurations[3] && (filterMax ?? double.infinity) <= DurationEditor.maxDurations[3]!) {
          t = thingsByDuration[3];
        } else if ((filterMin ?? 0) >= DurationEditor.minDurations[2] && (filterMax ?? double.infinity) <= DurationEditor.maxDurations[2]!) {
          t = thingsByDuration[2];
        } else if ((filterMin ?? 0) >= DurationEditor.minDurations[1] && (filterMax ?? double.infinity) <= DurationEditor.maxDurations[1]!) {
          t = thingsByDuration[1];
        } else if ((filterMin ?? 0) >= DurationEditor.minDurations[0] && (filterMax ?? double.infinity) <= DurationEditor.maxDurations[0]!) {
          t = thingsByDuration[0];
        }
        matchingThings = t;
        break;

      case FilterSection.readiness:
        Set<ThingFS> t = {};
        if (id == _statusToDoId) {
          t = thingsToMatch.where((element) => element.readyToDo(date: date, allThings: thingsToMatch)).toSet();
        } else if (id == _statusBlockedId) {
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

      case FilterSection.completion:
        Set<ThingFS> t = {};
        if (id == _statusTemporallyFinishedId) {
          t = thingsToMatch.where((element) => element.temporallyFinished(date: date)).toSet();
        } else if (id == _statusFinishedId) {
          t = thingsToMatch.where((element) => element.fullyFinished(date: date)).toSet();
        } else if (id == _statusNotStartedId) {
          t = thingsToMatch.where((element) => element.notStarted(date: date)).toSet();
        } else if (id == _statusOngoingId) {
          t = thingsToMatch.where((element) => element.ongoing(date: date)).toSet();
        }
        matchingThings = t;
        break;

      case FilterSection.archive:
        Set<ThingFS> t = {};
        if (id == _notDeletedId) {
          t = thingsToMatch.where((element) => !element.deleted(date: date)).toSet();
        } else if (id == _deletedId) {
          t = thingsToMatch.where((element) => element.deleted(date: date)).toSet();
        }
        matchingThings = t;
        break;

      case FilterSection.importance:
        List<Set<ThingFS>> thingsByImportance = _getThingsByImportance(thingsToMatch);
        Set<ThingFS> t = {};
        if ((filterMin ?? 0) >= -0.25 && (filterMax ?? double.infinity) <= 0.25) {
          t = thingsByImportance[0];
        } else if ((filterMin ?? 0) >= 0.25 && (filterMax ?? double.infinity) <= 0.75) {
          t = thingsByImportance[1];
        } else if ((filterMin ?? 0) >= 0.75 && (filterMax ?? double.infinity) <= 1.25) {
          t = thingsByImportance[2];
        }
        matchingThings = t;
        break;

      case FilterSection.total:
        matchingThings = thingsToMatch;
        break;

      case FilterSection.timeRequired:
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

  /// Returns a count of the Filter taking into account all the things that are being displayed
  /// Example, calculate the number of things that are "Finished" (out of the ones that will be displayed/filtered)
  /// or, calculate the time it takes to complete all the things (out of the ones that will be displayed/filtered)
  int? getDisplayedNumber({required Set<ThingFS> outOf}) {
    return matchingThings?.where((element) => outOf.contains(element)).length;
  }
}

@MappableEnum(mode: ValuesMode.indexed)
enum FilterSection {
  importance,
  duration,
  readiness,
  completion,
  archive,
  total,
  timeRequired,
}

String localizedFilterSection(BuildContext context, FilterSection section) {
  switch (section) {
    case FilterSection.importance:
      return localizedText(context).importance(1);
    case FilterSection.duration:
      return localizedText(context).duration;
    case FilterSection.readiness:
      return localizedText(context).readiness;
    case FilterSection.completion:
      return localizedText(context).completion;
    case FilterSection.archive:
      return localizedText(context).archive;
    case FilterSection.total:
      return localizedText(context).total;
    case FilterSection.timeRequired:
      return localizedText(context).timeRequired;
  }
}
