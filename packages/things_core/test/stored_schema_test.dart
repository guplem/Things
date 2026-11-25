// Pins the stored (Firestore) JSON form of the models.
//
// `fixtures/stored_documents.json` holds the exact `toMap()` output of the app
// before the models moved into this package. Each test builds the model from
// plain decoded JSON (no custom mapper registered by hand, like a CLI that
// reads the Firestore REST API) and checks it writes the same JSON back.

import "dart:convert";
import "dart:io";

import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final Map<String, dynamic> fixtures = jsonDecode(File("test/fixtures/stored_documents.json").readAsStringSync()) as Map<String, dynamic>;
  Map<String, dynamic> fixture(String name) => fixtures[name] as Map<String, dynamic>;
  final DateTime d = DateTime.utc(2024, 3, 5, 6, 7, 8, 9);

  group("ThingFS", () {
    test("writes the stored form of a Thing with every field set", () {
      final ThingFS thing = ThingFS(
        id: "t1",
        creationId: "c1",
        groupId: "g1",
        name: "N",
        description: "D",
        completionDates: [d, d.add(const Duration(days: 1))],
        deletionDate: d,
        startDate: d,
        finishDate: d,
        weeklySchedule: WeeklySchedule([
          WeekSchedule(
            const DayTimeFrame(start: DayTime(hour: 8, minute: 5), end: DayTime(hour: 17, minute: 30)),
            monday: true,
            sunday: true,
            id: "w1",
          ),
        ]),
        importance: 0.5,
        needs: {"n1"},
        lastRejection: d,
        durationMin: const Duration(minutes: 3),
        durationMax: const Duration(minutes: 9),
        repetitions: 2,
        repetitionsUnit: TimePeriod.week,
        wait: 1,
        waitUnit: TimePeriod.hour,
        dependencies: {Dependency(thingId: "t0", groupId: "g0", completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: "t1")},
        lastUpdateOfDependants: d,
        updateDate: d,
      );
      expect(thing.toMap(), fixture("thing_full"));
    });

    test("writes the stored form of a Thing with default values", () {
      expect(ThingFS(groupId: "g1").toMap(), fixture("thing_defaults"));
    });

    test("reads the stored form back to an equal JSON", () {
      for (final String name in ["thing_full", "thing_defaults"]) {
        expect(ThingFSMapper.fromMap(fixture(name)).toMap(), fixture(name), reason: name);
      }
    });

    test("reads a polymorphic document through FirestoreDocument", () {
      expect(FirestoreDocumentMapper.fromMap(fixture("thing_full")), isA<ThingFS>());
    });
  });

  group("UserFS", () {
    test("writes the stored form of a user with every field set", () {
      final UserFS user = UserFS(
        id: "u1",
        activeThing: "t1",
        activeThingGroup: "g1",
        displayName: "U",
        email: "e",
        photoURL: "p",
        useLightMode: true,
        sessionStart: d,
        activeThingSetDate: d,
        sessionDuration: const Duration(minutes: 45),
        avoidedGroups: {"g2"},
        calendarStartDate: d,
        unmetNeeds: {
          "g1": {"n1"},
        },
        groupAvoidanceType: GroupAvoidanceType.avoid,
        minimumImportanceRequired: 0.3,
        startSessionWithShortTask: false,
      );
      expect(user.toMap(), fixture("user_full"));
    });

    test("writes the stored form of a user with default values", () {
      expect(UserFS().toMap(), fixture("user_defaults"));
    });

    test("reads the stored form back to an equal JSON", () {
      for (final String name in ["user_full", "user_defaults"]) {
        expect(UserFSMapper.fromMap(fixture(name)).toMap(), fixture(name), reason: name);
      }
    });
  });

  group("GroupFS", () {
    test("writes the stored form of a group with every field set", () {
      final GroupFS group = GroupFS(
        id: "g1",
        name: "G",
        description: "GD",
        members: {"u1"},
        needs: {NeedDefinition(id: "n1", name: "Need")},
      );
      expect(group.toMap(), fixture("group_full"));
    });

    test("writes the stored form of a group with default values", () {
      expect(GroupFS().toMap(), fixture("group_defaults"));
    });

    test("reads the stored form back to an equal JSON", () {
      for (final String name in ["group_full", "group_defaults"]) {
        expect(GroupFSMapper.fromMap(fixture(name)).toMap(), fixture(name), reason: name);
      }
    });
  });
}
