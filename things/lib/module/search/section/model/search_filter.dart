// ignore_for_file: invalid_annotation_target

import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/duration/duration_editor.dart";
import "package:things/module/duration/duration_helper.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things_core/things_core.dart" show ThingLookup;

part "search_filter.mapper.dart";

@MappableClass()
class SearchFilter with SearchFilterMappable {
  final String? id;
  final bool enabled;
  final FilterSection filterSection;
  final double? filterMax;
  final double? filterMin;
  final int? displayedNumber; // includeToJson: false, includeFromJson: false
  final Set<ThingFS>? matchingThings; // includeToJson: false, includeFromJson: false
  final bool invalidCachedMatches; // includeToJson: false, includeFromJson: false
  final Widget Function(BuildContext context) nameBuildFunction;

  SearchFilter({
    required this.id,
    this.enabled = true,
    required this.filterSection,
    this.filterMax,
    this.filterMin,
    this.displayedNumber,
    this.matchingThings,
    this.invalidCachedMatches = true,
    required this.nameBuildFunction,
  });

  static const String statusToDoId = "statusToDoId";
  static const String statusBlockedId = "statusBlockedId";
  static const String statusNotStartedId = "statusNotStartedId";
  static const String statusOngoingId = "statusOngoingId";
  static const String statusTemporallyFinishedId = "statusTemporallyFinishedId";
  static const String statusFinishedId = "statusFinishedId";
  static const String deletedId = "deletedId";
  static const String notDeletedId = "notDeletedId";
  static const String durationVeryLongId = "durationVeryLongId";
  static const String durationLongId = "durationLongId";
  static const String durationMediumId = "durationMediumId";
  static const String durationShortId = "durationShortId";
  static const String importanceMaxId = "importanceMaxId";
  static const String importanceMidId = "importanceMidId";
  static const String importanceMinId = "importanceMinId";
  static const String importanceNoneId = "importanceNoneId";

  /// Returns a set of default filters that are used in the search screen
  static Set<SearchFilter> defaultFilters() {
    return {
      SearchFilter(
        nameBuildFunction: (context) => Text("Ready To do"),
        // Localize
        filterSection: FilterSection.readiness,
        id: statusToDoId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Blocked"),
        // Localize
        filterSection: FilterSection.readiness,
        id: statusBlockedId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Not Started"),
        // Localize
        filterSection: FilterSection.completion,
        id: statusNotStartedId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Ongoing"),
        // Localize
        filterSection: FilterSection.completion,
        id: statusOngoingId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Temporally Finished"),
        // Localize
        filterSection: FilterSection.completion,
        id: statusTemporallyFinishedId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Finished"),
        // Localize
        filterSection: FilterSection.completion,
        id: statusFinishedId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(localizedText(context).importanceMaxFem(2)),
        filterSection: FilterSection.importance,
        filterMax: 1.25,
        filterMin: 0.75,
        id: importanceMaxId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(localizedText(context).importanceMidFem(2)),
        filterSection: FilterSection.importance,
        filterMax: 0.75,
        filterMin: 0.5,
        id: importanceMidId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(localizedText(context).importanceMinFem(2)),
        filterSection: FilterSection.importance,
        filterMax: 0.5,
        filterMin: 0.25,
        id: importanceMinId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(localizedText(context).importanceNoneFem(2)),
        filterSection: FilterSection.importance,
        filterMax: 0.25,
        filterMin: -0.25,
        id: importanceNoneId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(
          getDurationText(
            context,
            Duration(minutes: DurationEditor.minDurations[3]),
            DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null,
          ),
        ),
        filterSection: FilterSection.duration,
        filterMax: DurationEditor.maxDurations[3]?.toDouble(),
        filterMin: DurationEditor.minDurations[3].toDouble(),
        id: durationVeryLongId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(
          getDurationText(
            context,
            Duration(minutes: DurationEditor.minDurations[2]),
            DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null,
          ),
        ),
        filterSection: FilterSection.duration,
        filterMax: DurationEditor.maxDurations[2]?.toDouble(),
        filterMin: DurationEditor.minDurations[2].toDouble(),
        id: durationLongId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(
          getDurationText(
            context,
            Duration(minutes: DurationEditor.minDurations[1]),
            DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null,
          ),
        ),
        filterSection: FilterSection.duration,
        filterMax: DurationEditor.maxDurations[1]?.toDouble(),
        filterMin: DurationEditor.minDurations[1].toDouble(),
        id: durationMediumId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text(
          getDurationText(
            context,
            Duration(minutes: DurationEditor.minDurations[0]),
            DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null,
          ),
        ),
        filterSection: FilterSection.duration,
        filterMax: DurationEditor.maxDurations[0]?.toDouble(),
        filterMin: DurationEditor.minDurations[0].toDouble(),
        id: durationShortId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Not Deleted"),
        // Localize
        filterSection: FilterSection.archive,
        id: notDeletedId,
      ),
      SearchFilter(
        nameBuildFunction: (context) => Text("Deleted"),
        // Localize
        filterSection: FilterSection.archive,
        id: deletedId,
      ),
    };
  }

  /// Returns a set of filters with the matches updated only if the cache was invalidated.
  ///
  /// **Performance optimizations:**
  /// - Shares common data (things, date, user) across all filter computations via [_FilterComputationContext]
  /// - Pre-computes expensive readiness states (blocked/readyToDo) only when needed
  /// - Skips readiness computation entirely if no readiness filters need updating
  /// - Each filter that doesn't need updating is returned as-is without recomputation
  static Future<Set<SearchFilter>> getAllFiltersWithUpdatedInvalidatedMatches({required Set<SearchFilter> filters}) async {
    // Pre-compute shared data once for all filters
    final DateTime date = DateTime.now();
    final Set<ThingFS> allThings = ThingRepository().rawData;
    final UserFS? user = LoggedUserService().userNotifier.value;
    final DateTime endAvailableTime = date.add(user?.getRemainingSessionTime(date: date) ?? Duration.zero);

    // Optimization: only compute readiness if at least one readiness filter needs updating
    final bool needsReadinessComputation = filters.any((f) => f.invalidCachedMatches && f.filterSection == FilterSection.readiness);

    // Pre-compute readiness states for all things (expensive operation, do once)
    final ({Map<ThingFS, bool> blocked, Map<ThingFS, bool> readyToDo}) readiness = needsReadinessComputation
        ? computeReadiness(allThings: allThings, date: date, endAvailableTime: endAvailableTime)
        : (blocked: <ThingFS, bool>{}, readyToDo: <ThingFS, bool>{});

    // Create a context object to pass shared data
    final _FilterComputationContext ctx = _FilterComputationContext(
      date: date,
      allThings: allThings,
      endAvailableTime: endAvailableTime,
      readyToDoCache: readiness.readyToDo,
      blockedCache: readiness.blocked,
    );

    final Set<SearchFilter> matchesPerFilter = {};
    for (final SearchFilter filter in filters) {
      matchesPerFilter.add(filter.invalidCachedMatches ? await filter._getUpdatedFilterWithMatchingThings(ctx) : filter);
    }
    return matchesPerFilter;
  }

  /// Which Things of [allThings] are blocked and which are ready to do at [date], for the readiness filters.
  ///
  /// It takes every input as an argument, so a test can call it without the repositories.
  @visibleForTesting
  static ({Map<ThingFS, bool> blocked, Map<ThingFS, bool> readyToDo}) computeReadiness({
    required Set<ThingFS> allThings,
    required DateTime date,
    required DateTime endAvailableTime,
  }) {
    final Map<ThingFS, bool> blocked = {};
    final Map<ThingFS, bool> readyToDo = {};
    // One lookup for the whole loop. A lookup per Thing made the cost grow with the square of the library.
    final ThingLookup lookup = ThingLookup(allThings);
    for (final ThingFS thing in allThings) {
      final bool isBlocked = thing.blocked(date: date, endAvailableTime: endAvailableTime, allThings: allThings, lookup: lookup);
      blocked[thing] = isBlocked;
      readyToDo[thing] = !isBlocked && !thing.impossibleToDo();
    }
    return (blocked: blocked, readyToDo: readyToDo);
  }

  /// Returns a copy of the filter with the matches updated
  /// Optimized to use pre-computed context data
  Future<SearchFilter> _getUpdatedFilterWithMatchingThings(_FilterComputationContext ctx) async {
    Debug.logWarningIf(invalidCachedMatches == false, "The matches are being recalculated even though the cache has not been invalidated");

    final Set<ThingFS> thingsToMatch = ctx.allThings;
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
        // Use pre-computed readiness cache from context
        Set<ThingFS> t = {};
        if (id == statusToDoId) {
          t = thingsToMatch.where((element) => ctx.readyToDoCache[element] ?? false).toSet();
        } else if (id == statusBlockedId) {
          t = thingsToMatch.where((element) => ctx.blockedCache[element] ?? false).toSet();
        }
        matchingThings = t;
        break;

      case FilterSection.completion:
        Set<ThingFS> t = {};
        if (id == statusTemporallyFinishedId) {
          t = thingsToMatch.where((element) => element.temporallyFinished(date: ctx.date)).toSet();
        } else if (id == statusFinishedId) {
          t = thingsToMatch.where((element) => element.fullyFinished(date: ctx.date)).toSet();
        } else if (id == statusNotStartedId) {
          t = thingsToMatch.where((element) => element.notStarted(date: ctx.date)).toSet();
        } else if (id == statusOngoingId) {
          t = thingsToMatch.where((element) => element.ongoing(date: ctx.date)).toSet();
        }
        matchingThings = t;
        break;

      case FilterSection.archive:
        Set<ThingFS> t = {};
        if (id == notDeletedId) {
          t = thingsToMatch.where((element) => !element.deleted(date: ctx.date)).toSet();
        } else if (id == deletedId) {
          t = thingsToMatch.where((element) => element.deleted(date: ctx.date)).toSet();
        }
        matchingThings = t;
        break;

      case FilterSection.importance:
        List<Set<ThingFS>> thingsByImportance = _getThingsByImportance(thingsToMatch);
        Set<ThingFS> t = {};
        // thingsByImportance: [negligible, desirable, mandatory, critical]
        if ((filterMin ?? 0) >= -0.25 && (filterMax ?? double.infinity) <= 0.25) {
          t = thingsByImportance[0];
        } else if ((filterMin ?? 0) >= 0.25 && (filterMax ?? double.infinity) <= 0.5) {
          t = thingsByImportance[1];
        } else if ((filterMin ?? 0) >= 0.5 && (filterMax ?? double.infinity) <= 0.75) {
          t = thingsByImportance[2];
        } else if ((filterMin ?? 0) >= 0.75 && (filterMax ?? double.infinity) <= 1.25) {
          t = thingsByImportance[3];
        }
        matchingThings = t;
        break;

      case FilterSection.total:
        matchingThings = thingsToMatch;
        break;

      case FilterSection.timeRequired:
        matchingThings = thingsToMatch;
        break;

      case FilterSection.group:
        matchingThings = thingsToMatch.where((element) => element.groupId == id).toSet();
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

  /// Returns things categorized by importance level.
  /// Returns [negligible, desirable, mandatory, critical] where:
  /// - negligible: importance < 0.25
  /// - desirable: 0.25 <= importance < 0.5
  /// - mandatory: 0.5 <= importance < 0.75
  /// - critical: importance >= 0.75
  List<Set<ThingFS>> _getThingsByImportance(Set<ThingFS> thingsToDo) {
    Set<ThingFS> negligible = {}, desirable = {}, mandatory = {}, critical = {};
    for (var thing in thingsToDo) {
      if (thing.importance >= 0.75) {
        critical.add(thing);
      } else if (thing.importance >= 0.5) {
        mandatory.add(thing);
      } else if (thing.importance >= 0.25) {
        desirable.add(thing);
      } else {
        negligible.add(thing);
      }
    }

    return [negligible, desirable, mandatory, critical];
  }

  /// Returns a count of the Filter taking into account all the things that are being displayed
  /// Example, calculate the number of things that are "Finished" (out of the ones that will be displayed/filtered)
  /// or, calculate the time it takes to complete all the things (out of the ones that will be displayed/filtered)
  int? getDisplayedNumber({required Set<ThingFS?> outOf}) {
    return matchingThings?.where((element) => outOf.contains(element)).length;
  }
}

@MappableEnum(mode: ValuesMode.indexed)
enum FilterSection { importance, duration, readiness, completion, archive, total, timeRequired, group }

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
    case FilterSection.group:
      return localizedText(context).group(1);
  }
}

/// Context object to share pre-computed data across filter computations.
///
/// **Performance optimization:**
/// Instead of each filter independently fetching repository data and computing
/// expensive state checks (blocked, readyToDo), this context is computed once
/// and passed to all filter update operations.
///
/// Key benefits:
/// - Single repository access instead of N accesses (one per filter)
/// - Readiness states (blocked/readyToDo) computed once for all Things
/// - DateTime.now() called once instead of per-filter
class _FilterComputationContext {
  final DateTime date;
  final Set<ThingFS> allThings;
  final DateTime endAvailableTime;

  /// Pre-computed cache of `thing.readyToDo()` results for O(1) lookup
  final Map<ThingFS, bool> readyToDoCache;

  /// Pre-computed cache of `thing.blocked()` results for O(1) lookup
  final Map<ThingFS, bool> blockedCache;

  const _FilterComputationContext({
    required this.date,
    required this.allThings,
    required this.endAvailableTime,
    required this.readyToDoCache,
    required this.blockedCache,
  });
}
