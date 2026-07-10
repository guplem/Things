// Characterization tests for `PrioritizationAlgorithm.getSchedule`, the function
// that builds a session plan by repeatedly picking the best Thing and simulating
// its completion (see `lib/module/prioritization_algorithm.dart`).
//
// These pin down the CURRENT behavior: they encode what the code DOES, not what
// an ideal scheduler might do. If a refactor changes this behavior on purpose,
// update the matching test in the same commit and say so in the PR.
//
// Structure mirrors `algorithm_test.dart`: a fixed `now`, a `uuid` id() helper,
// explicit Things and parameters, and `LoggedUserService()` initialized first so
// the singletons the algorithm reads resolve during tests.

import "package:flutter_test/flutter_test.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:uuid/uuid.dart";

void main() {
  const Uuid uuid = Uuid();
  final DateTime now = DateTime(2000, 10, 10, 10); // Fixed date to keep test runs deterministic
  String id() => uuid.v1();
  LoggedUserService(); // Initialize the logged-user singleton the algorithm relies on

  group("getSchedule characterization", () {
    test("Fills the available time and orders by importance", () {
      // Three 50-minute Things in a 2-hour window. Because `isThereEnoughTime`
      // compares durationMin with a strict `<`, only two fit (50 + 50 leaves
      // 20 minutes, which is not enough for a third 50-minute Thing).
      const Duration duration = Duration(minutes: 50);
      final ThingFS critical = ThingFS(id: id(), groupId: id(), importance: 1.0, durationMin: duration, durationMax: duration);
      final ThingFS mandatory = ThingFS(id: id(), groupId: id(), importance: 0.66, durationMin: duration, durationMax: duration);
      final ThingFS optional = ThingFS(id: id(), groupId: id(), importance: 0.33, durationMin: duration, durationMax: duration);

      final List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {critical, mandatory, optional},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 2)),
      );

      expect(result.length, 2);
      expect(result[0], critical);
      expect(result[1], mandatory);
    });

    test("Returns the original, unaltered objects (no simulated completion leaks out)", () {
      final ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0,
        durationMin: const Duration(minutes: 10),
        durationMax: const Duration(minutes: 10),
      );

      final List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {thing},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(result.length, 1);
      // The returned instance is the exact object passed in, not the internal
      // copy that carries the simulated completion date.
      expect(identical(result.single, thing), true);
      expect(result.single.completionDates, isEmpty);
    });

    test("Skips a Thing that does not fit in the available time", () {
      final ThingFS tooLong = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0,
        durationMin: const Duration(hours: 3),
        durationMax: const Duration(hours: 3),
      );

      final List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {tooLong},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 2)),
      );

      expect(result, isEmpty);
    });

    test("A repeating Thing is scheduled only once per its period", () {
      // Daily repetition, one repetition per day. After the first scheduling, the
      // simulated completion makes it temporally finished for that day, so it is
      // not selected again even though there is plenty of time left.
      final ThingFS daily = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0,
        repetitions: 1,
        repetitionsUnit: TimePeriod.day,
        durationMin: const Duration(minutes: 1),
        durationMax: const Duration(minutes: 1),
      );

      final List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {daily},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 5)),
      );

      expect(result.length, 1);
      expect(result.single, daily);
    });

    test("Empty input returns an empty schedule and terminates", () {
      final List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(result, isEmpty);
    });

    test("Iteration cap: hitting maxIterations stops the loop (throws in debug builds)", () {
      // 40 one-minute Things and a 10-day window: every Thing is schedulable and
      // fits, so the loop keeps going until the internal `maxIterations` cap.
      final Set<ThingFS> manyThings = {
        for (int i = 0; i < 40; i++)
          ThingFS(
            id: id(),
            groupId: id(),
            importance: 1.0,
            durationMin: const Duration(minutes: 1),
            durationMax: const Duration(minutes: 1),
          ),
      };

      // NOTE (characterization): the cap prevents an unbounded loop, but on the
      // cap it calls a "possible infinite loop" warning that is a Dart assert.
      // In debug/test builds asserts are ON, so this throws an AssertionError.
      // In release builds asserts are OFF: the function instead returns the
      // capped schedule (never more than `maxIterations` + 1 Things) and does
      // NOT hang. This test pins the debug-build behavior.
      expect(
        () => PrioritizationAlgorithm.getSchedule(
          thingsToSchedule: manyThings,
          start: now,
          endOfAvailableTime: now.add(const Duration(days: 10)),
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
