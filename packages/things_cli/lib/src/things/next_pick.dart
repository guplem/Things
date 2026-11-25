import "package:things_cli/src/things/library.dart";
import "package:things_core/things_core.dart";

/// The answer to "what should I do now?", computed like the app's `PrioritizationAlgorithm.updateActiveThing`.
class NextPick {
  NextPick._({required this.thing, required this.reason, required this.availableTime, required this.nextAvailableAt});

  /// Picks the best Thing of [allowedGroups] for [availableTime] from [now], with the person's settings.
  factory NextPick.compute({
    required ThingsLibrary library,
    required DateTime now,
    required Duration availableTime,
    required Set<String> allowedGroups,
  }) {
    // The app opens its session start flow instead of picking a Thing when no time is left.
    if (availableTime <= Duration.zero) {
      return NextPick._(thing: null, reason: "noAvailableTime", availableTime: Duration.zero, nextAvailableAt: null);
    }
    final UserFS user = library.user;
    final ThingFS? best = Prioritization.getBest(
      allThings: library.things,
      avoidSelecting: library.things.where((ThingFS thing) => !allowedGroups.contains(thing.groupId)).toSet(),
      date: now,
      availableTime: availableTime,
      avoidedGroups: user.avoidedGroups,
      groupAvoidanceType: user.groupAvoidanceType,
      // The app's PrioritizationAlgorithm.updateActiveThing passes no unmet Needs, so they do not block a Thing there either.
      unmetNeeds: null,
      minimumImportance: user.minimumImportanceRequired,
      validNeedIdsByGroup: Prioritization.validNeedIdsByGroup(library.groups),
    );
    if (best != null) return NextPick._(thing: best, reason: null, availableTime: availableTime, nextAvailableAt: null);
    return NextPick._(
      thing: null,
      reason: "nothingAvailable",
      availableTime: availableTime,
      nextAvailableAt: Prioritization.nextAvailabilityDate(
        things: library.things.where((ThingFS thing) => allowedGroups.contains(thing.groupId) && !thing.deleted(date: now)).toSet(),
        after: now,
      ),
    );
  }

  final ThingFS? thing;

  /// Why there is no [thing]: `noAvailableTime` or `nothingAvailable`. Null when there is a [thing].
  final String? reason;

  /// The time used for the pick, never negative.
  final Duration availableTime;

  /// When a repeating Thing becomes available again, if the core can tell. Only when [reason] is `nothingAvailable`.
  final DateTime? nextAvailableAt;
}
