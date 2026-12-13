import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_core/things_core.dart";

/// The `--state` values of `things list`. They follow the app's own vocabulary (readiness, completion, deletion).
enum ThingStateFilter {
  ready("ready"),
  blocked("blocked"),
  notStarted("not-started"),
  ongoing("ongoing"),
  temporarilyFinished("temporarily-finished"),
  fullyFinished("fully-finished"),
  deleted("deleted"),
  all("all");

  const ThingStateFilter(this.option);

  final String option;

  static ThingStateFilter fromOption(String option) => values.firstWhere((ThingStateFilter filter) => filter.option == option);
}

/// The web-app link of a Thing. The app uses Flutter's default hash routing, so the route follows `/#`.
/// See the routes in `things/lib/router/app_router.dart`.
String? thingUrl(String? instanceUrl, String groupId, String thingId) => instanceUrl == null ? null : "$instanceUrl/#/thing/$groupId/$thingId";

/// The web-app link of a Group.
String? groupUrl(String? instanceUrl, String groupId) => instanceUrl == null ? null : "$instanceUrl/#/group/$groupId";

/// A duration in minutes: a whole number when it is exact, otherwise a fraction.
num minutesOf(Duration duration) =>
    duration.inMicroseconds % Duration.microsecondsPerMinute == 0 ? duration.inMinutes : duration.inMicroseconds / Duration.microsecondsPerMinute;

/// The state of one Thing at one moment, computed with the same core methods as the app.
class ThingState {
  ThingState(this.thing, {required this.library, required this.now, required this.endAvailableTime});

  final ThingFS thing;
  final ThingsLibrary library;
  final DateTime now;

  /// The end of the time that the person has. The app uses now + the remaining session time.
  final DateTime endAvailableTime;

  // The app's library and search screens pass no unmet Needs, so a Thing is ready exactly when it is not blocked.
  late final ThingBlockReason? blockReason = thing.blockReason(
    date: now,
    endAvailableTime: endAvailableTime,
    allThings: library.things,
    // A Thing with no dependencies reads no lookup, so it must not make the library build one.
    lookup: thing.dependencies.isEmpty ? null : library.lookup,
  );

  bool get ready => blockReason == null;

  bool get deleted => thing.deleted(date: now);

  /// The completion state, with the names of `completion_helper.dart` in the app.
  String get completion {
    if (thing.fullyFinished(date: now)) return "fullyFinished";
    if (thing.temporallyFinished(date: now)) return "temporarilyFinished";
    if (thing.ongoing(date: now)) return "ongoing";
    return "notStarted";
  }

  bool matches(ThingStateFilter? filter) {
    switch (filter) {
      case null:
        return !deleted;
      case ThingStateFilter.all:
        return true;
      case ThingStateFilter.deleted:
        return deleted;
      case ThingStateFilter.ready:
        return !deleted && ready;
      case ThingStateFilter.blocked:
        return !deleted && !ready;
      case ThingStateFilter.notStarted:
        return !deleted && completion == "notStarted";
      case ThingStateFilter.ongoing:
        return !deleted && completion == "ongoing";
      case ThingStateFilter.temporarilyFinished:
        return !deleted && completion == "temporarilyFinished";
      case ThingStateFilter.fullyFinished:
        return !deleted && completion == "fullyFinished";
    }
  }

  Map<String, Object?> toJson({required String? instanceUrl}) {
    final DateTime? nextExecution = thing.nextExecutionDate(date: now);
    return <String, Object?>{
      "id": thing.id,
      "groupId": thing.groupId,
      "groupName": library.groupName(thing.groupId),
      "name": thing.name,
      "description": thing.description,
      "importance": thing.importance,
      "importanceLevel": ImportanceLevel.of(thing.importance).name,
      "durationMinimumMinutes": minutesOf(thing.durationMin),
      "durationMaximumMinutes": minutesOf(thing.durationMax),
      "state": ready ? "ready" : "blocked",
      "blockReason": blockReason?.name,
      "completion": completion,
      "deleted": deleted,
      "dependencies": <Object?>[for (final Dependency dependency in thing.dependencies) _dependencyJson(dependency)],
      "needs": <Object?>[
        for (final String id in thing.needs) <String, Object?>{"id": id, "name": library.groupNeedName(thing.groupId, id)},
      ],
      "startDate": thing.startDate?.toUtc().toIso8601String(),
      "finishDate": thing.finishDate?.toUtc().toIso8601String(),
      "weeklySchedule": weeklyScheduleJson(thing.weeklySchedule),
      "frequency": <String, Object?>{
        "repetitions": thing.repetitions,
        "repetitionsUnit": timePeriodName(thing.repetitionsUnit),
        "wait": thing.wait,
        "waitUnit": timePeriodName(thing.waitUnit),
      },
      "completionDates": <Object?>[for (final DateTime date in thing.completionDates) date.toUtc().toIso8601String()],
      "lastRejection": thing.lastRejection?.toUtc().toIso8601String(),
      "nextExecutionDate": nextExecution != null && nextExecution.isAfter(now) ? nextExecution.toUtc().toIso8601String() : null,
      "url": ?thingUrl(instanceUrl, thing.groupId, thing.id!),
    };
  }

  Map<String, Object?> _dependencyJson(Dependency dependency) {
    final ThingFS? required = library.lookup.requiredBy(dependency);
    return <String, Object?>{
      "thingId": dependency.thingId,
      "groupId": dependency.groupId,
      "name": required?.name,
      "completionCriteria": dependency.completionCriteria.name,
      // The core counts a Thing that nobody can read as completed, so it never blocks the dependant.
      "completed": dependency.isCompleted(requiredThing: required, date: now),
    };
  }

  /// One short line for the human output.
  String toLine() =>
      "${ready ? "ready" : "blocked"}  ${thing.nameFormatted}  (${library.groupName(thing.groupId) ?? thing.groupId})  ${thing.groupId}/${thing.id}";
}
