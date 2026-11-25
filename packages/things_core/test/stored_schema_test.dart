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

  // Older documents lack the keys of later fields. `*_minimal` holds only the
  // keys that the path and an early version wrote. Each missing key must decode
  // to the constructor default, which is what the app shows today.
  group("Documents without later keys", () {
    test("a minimal Thing decodes every missing key to its default", () {
      final ThingFS thing = ThingFSMapper.fromMap(fixture("thing_minimal"));
      expect(thing.toMap(), ThingFS(id: "t1", groupId: "g1", name: "Old Thing").toMap());
      expect(thing.creationId, "");
      expect(thing.completionDates, isEmpty);
      expect(thing.importance, 2 / 3);
      expect(thing.needs, isEmpty);
      expect(thing.durationMin, Duration.zero);
      expect(thing.durationMax, const Duration(minutes: 5));
      expect(thing.repetitions, 1);
      expect(thing.repetitionsUnit, TimePeriod.total);
      expect(thing.wait, 0);
      expect(thing.waitUnit, TimePeriod.day);
      expect(thing.dependencies, isEmpty);
      expect(thing.weeklySchedule, isNull);
      expect(thing.deletionDate, isNull);
    });

    test("a minimal user decodes every missing key to its default", () {
      final UserFS user = UserFSMapper.fromMap(fixture("user_minimal"));
      expect(user.toMap(), UserFS(id: "u1").toMap());
      expect(user.sessionDuration, isNull);
      expect(user.avoidedGroups, isEmpty);
      expect(user.unmetNeeds, isEmpty);
      expect(user.groupAvoidanceType, GroupAvoidanceType.deprioritize);
      expect(user.minimumImportanceRequired, 0.0);
      expect(user.startSessionWithShortTask, isTrue);
      expect(user.daysUntilAutomaticDeletionOfFinalizedThings, 7);
      expect(user.daysUntilPermanentDeletionOfDeletedThings, 30);
    });

    test("a minimal group decodes every missing key to its default", () {
      final GroupFS group = GroupFSMapper.fromMap(fixture("group_minimal"));
      expect(group.toMap(), GroupFS(id: "g1", name: "Old Group").toMap());
      expect(group.members, isEmpty);
      expect(group.needs, isEmpty);
    });
  });

  group("Dates", () {
    test("a stored UTC text decodes to a UTC DateTime and writes the same text back", () {
      final ThingFS thing = ThingFSMapper.fromMap({"groupId": "g", "startDate": "2024-03-05T06:07:08.009Z"});
      expect(thing.startDate, DateTime.utc(2024, 3, 5, 6, 7, 8, 9));
      expect(thing.startDate!.isUtc, isTrue);
      expect(thing.toMap()["startDate"], "2024-03-05T06:07:08.009Z");
    });

    test("a stored text without a time zone decodes as local time and writes back as UTC", () {
      final ThingFS thing = ThingFSMapper.fromMap({"groupId": "g", "startDate": "2024-03-05T06:07:08.009"});
      final DateTime local = DateTime(2024, 3, 5, 6, 7, 8, 9);
      expect(thing.startDate, local);
      expect(thing.startDate!.isUtc, isFalse);
      expect(thing.toMap()["startDate"], local.toUtc().toIso8601String());
    });

    test("a local DateTime (like DateTime.now()) is written as UTC text with a Z", () {
      final DateTime local = DateTime(2024, 3, 5, 6, 7, 8, 9);
      final String stored = ThingFS(groupId: "g", startDate: local).toMap()["startDate"] as String;
      expect(stored, local.toUtc().toIso8601String());
      expect(stored.endsWith("Z"), isTrue);
      expect(DateTime.parse(stored).isAtSameMomentAs(local), isTrue);
    });
  });

  group("Enum values", () {
    test("TimePeriod stores every value as its integer", () {
      const Map<TimePeriod, int> stored = {
        TimePeriod.minute: 0,
        TimePeriod.hour: 1,
        TimePeriod.day: 2,
        TimePeriod.week: 3,
        TimePeriod.month: 4,
        TimePeriod.year: 5,
        TimePeriod.total: -1,
        TimePeriod.anyTime: -2,
      };
      expect(stored.keys.toSet(), TimePeriod.values.toSet());
      stored.forEach((TimePeriod value, int number) {
        expect(value.toValue(), number, reason: value.name);
        expect(TimePeriodMapper.fromValue(number), value, reason: value.name);
      });
    });

    test("GroupAvoidanceType stores every value as its integer", () {
      const Map<GroupAvoidanceType, int> stored = {
        GroupAvoidanceType.deprioritize: 0,
        GroupAvoidanceType.avoid: 1,
        GroupAvoidanceType.completelyAvoid: 2,
      };
      expect(stored.keys.toSet(), GroupAvoidanceType.values.toSet());
      stored.forEach((GroupAvoidanceType value, int number) {
        expect(value.toValue(), number, reason: value.name);
        expect(GroupAvoidanceTypeMapper.fromValue(number), value, reason: value.name);
      });
    });

    test("FinishedStatus stores every value as its integer", () {
      const Map<FinishedStatus, int> stored = {FinishedStatus.fullyFinished: 0, FinishedStatus.temporallyFinished: 1};
      expect(stored.keys.toSet(), FinishedStatus.values.toSet());
      stored.forEach((FinishedStatus value, int number) {
        expect(value.toValue(), number, reason: value.name);
        expect(FinishedStatusMapper.fromValue(number), value, reason: value.name);
      });
    });
  });

  group("Document type discriminator", () {
    test("FirestoreDocument reads each document type to its model", () {
      expect(FirestoreDocumentMapper.fromMap(fixture("thing_full")), isA<ThingFS>());
      expect(FirestoreDocumentMapper.fromMap(fixture("user_full")), isA<UserFS>());
      expect(FirestoreDocumentMapper.fromMap(fixture("group_full")), isA<GroupFS>());
    });
  });

  group("ThingRef", () {
    test("writes and reads its stored form", () {
      final Map<String, dynamic> stored = {"thingId": "t1", "groupId": "g1"};
      expect(ThingRef(thingId: "t1", groupId: "g1").toMap(), stored);
      expect(ThingRefMapper.fromMap(stored), ThingRef(thingId: "t1", groupId: "g1"));
    });
  });
}
