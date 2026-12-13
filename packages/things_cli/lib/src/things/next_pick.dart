import "package:things_cli/src/things/library.dart";
import "package:things_core/things_core.dart";

/// The answer to "what should I do now?", computed like the app's `PrioritizationAlgorithm.updateActiveThing`.
class NextPick {
  NextPick._({required this.thing, required this.reason, required this.availableTime, required this.nextAvailableAt, this.heldBackByUnmetNeeds = 0});

  /// Picks the best Thing of [allowedGroups] for [availableTime] from [now], with the person's settings.
  factory NextPick.compute({
    required ThingsLibrary library,
    required DateTime now,
    required Duration availableTime,
    required Set<String> allowedGroups,
    bool sessionStart = false,
  }) {
    // The app opens its session start flow instead of picking a Thing when no time is left.
    if (availableTime <= Duration.zero) {
      return NextPick._(thing: null, reason: "noAvailableTime", availableTime: Duration.zero, nextAvailableAt: null);
    }
    final Set<ThingFS> otherGroups = library.things.where((ThingFS thing) => !allowedGroups.contains(thing.groupId)).toSet();
    // The same core call as the app's PrioritizationAlgorithm.updateActiveThing, so both pick the same Thing.
    final ThingFS? best = Prioritization.pickActiveThing(
      user: library.user,
      allThings: library.things,
      lookup: library.lookup,
      groups: library.groups,
      date: now,
      availableTime: availableTime,
      avoidSelecting: otherGroups,
      // Like the app's first pick after the person sets a session, with the "start the session with a short task" setting.
      preferShortDuration: sessionStart && library.user.startSessionWithShortTask,
    );
    if (best != null) return NextPick._(thing: best, reason: null, availableTime: availableTime, nextAvailableAt: null);
    return NextPick._(
      thing: null,
      reason: "nothingAvailable",
      availableTime: availableTime,
      heldBackByUnmetNeeds: Prioritization.heldBackByUnmetNeeds(
        user: library.user,
        allThings: library.things,
        lookup: library.lookup,
        groups: library.groups,
        date: now,
        availableTime: availableTime,
        avoidSelecting: otherGroups,
      ).length,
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

  /// How many Things only a Need marked as unmet holds back. Only when [reason] is `nothingAvailable`.
  final int heldBackByUnmetNeeds;
}
