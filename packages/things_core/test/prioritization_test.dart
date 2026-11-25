// Tests for the core prioritization functions with every input explicit.
//
// The app tests (`things/test/algorithm_test.dart`, `schedule_generation_test.dart`)
// cover the ranking rules through the app wrapper, which fills the user's
// defaults. These tests cover the inputs that the wrapper hides: the user's
// avoided groups, avoidance type, minimum importance, and the valid Need ids of
// each Group.

import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime(2000, 10, 10, 10);
  int counter = 0;
  String id() => "id${counter++}";
  const Duration hour = Duration(hours: 1);

  ThingFS? best(
    Set<ThingFS> things, {
    Set<String> avoidedGroups = const {},
    GroupAvoidanceType groupAvoidanceType = GroupAvoidanceType.deprioritize,
    double minimumImportance = 0.0,
    Map<String, Set<String>>? unmetNeeds,
    Map<String, Set<String>> validNeedIdsByGroup = const {},
    bool preferShortDuration = false,
  }) {
    return Prioritization.getBest(
      allThings: things,
      date: now,
      availableTime: hour,
      avoidedGroups: avoidedGroups,
      groupAvoidanceType: groupAvoidanceType,
      minimumImportance: minimumImportance,
      unmetNeeds: unmetNeeds,
      validNeedIdsByGroup: validNeedIdsByGroup,
      preferShortDuration: preferShortDuration,
    );
  }

  group("getBest", () {
    test("picks the most important Thing", () {
      final ThingFS low = ThingFS(id: id(), groupId: "g", importance: 0.3);
      final ThingFS high = ThingFS(id: id(), groupId: "g", importance: 0.9);
      expect(best({low, high}), high);
    });

    test("returns null when no Thing can be done", () {
      final ThingFS done = ThingFS(id: id(), groupId: "g", completionDates: [now.subtract(hour)]);
      expect(best({done}), isNull);
    });

    test("skips the Things in avoidSelecting", () {
      final ThingFS low = ThingFS(id: id(), groupId: "g", importance: 0.3);
      final ThingFS high = ThingFS(id: id(), groupId: "g", importance: 0.9);
      final ThingFS? result = Prioritization.getBest(
        allThings: {low, high},
        avoidSelecting: {high},
        date: now,
        availableTime: hour,
        avoidedGroups: const {},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
        minimumImportance: 0.0,
        validNeedIdsByGroup: const {},
      );
      expect(result, low);
    });

    test("an avoided group with the avoid type loses against a less important Thing", () {
      final ThingFS avoided = ThingFS(id: id(), groupId: "avoided", importance: 0.9);
      final ThingFS other = ThingFS(id: id(), groupId: "other", importance: 0.3);
      expect(best({avoided, other}, avoidedGroups: {"avoided"}, groupAvoidanceType: GroupAvoidanceType.avoid), other);
    });

    test("an avoided group with the completelyAvoid type is never picked", () {
      final ThingFS avoided = ThingFS(id: id(), groupId: "avoided", importance: 0.9);
      expect(best({avoided}, avoidedGroups: {"avoided"}, groupAvoidanceType: GroupAvoidanceType.completelyAvoid), isNull);
    });

    test("a Thing below the minimum importance is never picked", () {
      final ThingFS low = ThingFS(id: id(), groupId: "g", importance: 0.3);
      expect(best({low}, minimumImportance: 0.5), isNull);
    });

    test("an unmet Need blocks a Thing", () {
      final ThingFS needy = ThingFS(id: id(), groupId: "g", needs: {"n1"});
      expect(
        best(
          {needy},
          unmetNeeds: {
            "g": {"n1"},
          },
          validNeedIdsByGroup: {
            "g": {"n1"},
          },
        ),
        isNull,
      );
    });

    test("an unmet Need that the Group no longer defines (a ghost Need) does not block a Thing", () {
      final ThingFS needy = ThingFS(id: id(), groupId: "g", needs: {"ghost"});
      expect(
        best(
          {needy},
          unmetNeeds: {
            "g": {"ghost"},
          },
          validNeedIdsByGroup: {"g": <String>{}},
        ),
        needy,
      );
    });

    test("by default, picks the longer of two otherwise equal Things", () {
      final ThingFS short = ThingFS(id: id(), groupId: "g", durationMin: const Duration(minutes: 5), durationMax: const Duration(minutes: 5));
      final ThingFS long = ThingFS(id: id(), groupId: "g", durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 30));
      expect(best({short, long}), long);
    });

    test("preferShortDuration picks the shorter of two otherwise equal Things", () {
      final ThingFS short = ThingFS(id: id(), groupId: "g", durationMin: const Duration(minutes: 5), durationMax: const Duration(minutes: 5));
      final ThingFS long = ThingFS(id: id(), groupId: "g", durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 30));
      expect(best({short, long}, preferShortDuration: true), short);
    });
  });

  group("getThingsToDo", () {
    test("keeps only the Things that can be done when asked to", () {
      final ThingFS ready = ThingFS(id: id(), groupId: "g");
      final ThingFS notStartedYet = ThingFS(id: id(), groupId: "g", startDate: now.add(hour));
      final Set<ThingFS> result = Prioritization.getThingsToDo(
        allThings: {ready, notStartedYet},
        thingsToFilter: {ready, notStartedYet},
        date: now,
        endAvailableTime: now.add(hour),
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
        minimumImportance: 0.0,
        avoidedGroups: const {},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
        validNeedIdsByGroup: const {},
      );
      expect(result, {ready});
    });
  });

  group("getSchedule", () {
    test("orders the session by importance and stops when the time runs out", () {
      const Duration duration = Duration(minutes: 50);
      final ThingFS first = ThingFS(id: id(), groupId: "g", importance: 1.0, durationMin: duration, durationMax: duration);
      final ThingFS second = ThingFS(id: id(), groupId: "g", importance: 0.6, durationMin: duration, durationMax: duration);
      final ThingFS third = ThingFS(id: id(), groupId: "g", importance: 0.3, durationMin: duration, durationMax: duration);
      final List<ThingFS> result = Prioritization.getSchedule(
        thingsToSchedule: {first, second, third},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 2)),
        avoidedGroups: const {},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
        minimumImportance: 0.0,
        validNeedIdsByGroup: const {},
      );
      expect(result, [first, second]);
    });
  });

  group("getSorted", () {
    test("lists every doable Thing from best to worst", () {
      final ThingFS low = ThingFS(id: id(), groupId: "g", importance: 0.3);
      final ThingFS high = ThingFS(id: id(), groupId: "g", importance: 0.9);
      final List<ThingFS> result = Prioritization.getSorted(
        allThings: {low, high},
        date: now,
        endAvailableTime: now.add(hour),
        avoidedGroups: const {},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
        minimumImportance: 0.0,
        validNeedIdsByGroup: const {},
      );
      expect(result, [high, low]);
    });
  });

  group("nextAvailabilityDate", () {
    test("returns the earliest future execution among the given Things", () {
      final ThingFS daily = ThingFS(id: id(), groupId: "g", repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(hour)]);
      final ThingFS waits = ThingFS(
        id: id(),
        groupId: "g",
        repetitionsUnit: TimePeriod.anyTime,
        wait: 2,
        waitUnit: TimePeriod.hour,
        completionDates: [now.subtract(hour)],
      );
      expect(Prioritization.nextAvailabilityDate(things: {daily, waits}, after: now), now.add(hour));
    });

    test("returns null when no Thing has a future execution", () {
      final ThingFS once = ThingFS(id: id(), groupId: "g");
      expect(Prioritization.nextAvailabilityDate(things: {once}, after: now), isNull);
    });
  });

  group("validNeedIdsByGroup", () {
    test("maps each saved Group to the ids of its Needs", () {
      final GroupFS saved = GroupFS(
        id: "g1",
        needs: {NeedDefinition(id: "n1", name: "A")},
      );
      final GroupFS unsaved = GroupFS(
        needs: {NeedDefinition(id: "n2", name: "B")},
      );
      expect(Prioritization.validNeedIdsByGroup({saved, unsaved}), {
        "g1": {"n1"},
      });
    });
  });
}
