import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 11, 29, 10);
  const String nowStored = "2026-11-29T10:00:00.000Z";

  group("ThingMutations.frequencyChange", () {
    test("writes the four frequency fields and finishDate together, like the app's frequencyChange", () {
      expect(
        ThingMutations.frequencyChange(
          frequency: FrequencyData(
            repetitions: 3,
            repetitionsUnit: TimePeriod.week,
            wait: 1,
            waitUnit: TimePeriod.day,
            finishDate: DateTime.utc(2026, 12, 31),
          ),
          now: now,
        ),
        <String, dynamic>{
          "repetitionsUnit": 3,
          "waitUnit": 2,
          "repetitions": 3,
          "wait": 1,
          "finishDate": "2026-12-31T00:00:00.000Z",
          "updateDate": nowStored,
        },
      );
    });

    test("writes a null finishDate when the frequency has none", () {
      final Map<String, dynamic> fields = ThingMutations.frequencyChange(frequency: const FrequencyData(), now: now);
      expect(fields.containsKey("finishDate"), isTrue);
      expect(fields["finishDate"], isNull);
    });
  });

  test("ThingMutations.scheduleChange writes startDate and weeklySchedule together, like the app's scheduleChange", () {
    final WeeklySchedule schedule = WeeklySchedule(<WeekSchedule>[
      WeekSchedule(
        const DayTimeFrame(start: DayTime(hour: 9, minute: 0), end: DayTime(hour: 17, minute: 30)),
        monday: true,
        tuesday: true,
        wednesday: true,
        thursday: true,
        friday: true,
        id: "w1",
      ),
    ]);
    expect(ThingMutations.scheduleChange(start: DateTime.utc(2026, 12, 1), weeklySchedule: schedule, now: now), <String, dynamic>{
      "startDate": "2026-12-01T00:00:00.000Z",
      "weeklySchedule": <String, dynamic>{
        "list": <Object?>[
          <String, dynamic>{
            "id": "w1",
            "timeFrame": <String, dynamic>{"start": "09:00", "end": "17:30"},
            "monday": true,
            "tuesday": true,
            "wednesday": true,
            "thursday": true,
            "friday": true,
            "saturday": false,
            "sunday": false,
          },
        ],
      },
      "updateDate": nowStored,
    });
    expect(ThingMutations.scheduleChange(start: null, weeklySchedule: null, now: now), <String, dynamic>{
      "startDate": null,
      "weeklySchedule": null,
      "updateDate": nowStored,
    });
  });

  group("ThingMutations.edit and the frequency", () {
    final ThingFS thing = ThingFS(id: "t1", groupId: "g1", name: "Run", repetitions: 2, repetitionsUnit: TimePeriod.week);

    test("a change of one frequency field writes all four and finishDate, like the app's frequencyChange", () {
      expect(ThingMutations.edit(thing: thing, edited: thing.copyWith(wait: 3), now: now), <String, dynamic>{
        "repetitions": 2,
        "repetitionsUnit": 3,
        "wait": 3,
        "waitUnit": 2,
        "finishDate": null,
        "updateDate": nowStored,
      });
    });

    test("a new finish date writes the frequency fields too", () {
      final Map<String, dynamic> fields = ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(finishDate: DateTime.utc(2027)),
        now: now,
      );
      expect(fields.keys, unorderedEquals(<String>["repetitions", "repetitionsUnit", "wait", "waitUnit", "finishDate", "updateDate"]));
      expect(fields["finishDate"], "2027-01-01T00:00:00.000Z");
    });

    test("a change of another field writes no frequency field", () {
      expect(
        ThingMutations.edit(
          thing: thing,
          edited: thing.copyWith(name: "Walk"),
          now: now,
        ).keys,
        unorderedEquals(<String>["name", "updateDate"]),
      );
    });
  });

  group("dependency rules", () {
    final ThingFS thing = ThingFS(id: "t1", groupId: "g1", name: "Step 2");
    final ThingFS required = ThingFS(id: "t0", groupId: "g2", name: "Step 1");

    test("withDependencyOn can require that the other Thing is fully finished", () {
      expect(ThingMutations.withDependencyOn(thing: thing, required: required, completionCriteria: FinishedStatus.fullyFinished), <Dependency>{
        Dependency(thingId: "t0", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "t1"),
      });
    });

    test("withDependencyCriterion changes the rule of the dependency on that Thing and keeps the others", () {
      final Dependency other = Dependency(
        thingId: "t9",
        groupId: "g1",
        completionCriteria: FinishedStatus.temporallyFinished,
        dependantThingId: "t1",
      );
      final ThingFS withTwo = thing.copyWith(
        dependencies: <Dependency>{
          Dependency.ofThing(required, FinishedStatus.temporallyFinished, dependantThingId: "t1"),
          other,
        },
      );
      expect(
        ThingMutations.withDependencyCriterion(
          thing: withTwo,
          reference: ThingRef(thingId: "t0", groupId: "g2"),
          completionCriteria: FinishedStatus.fullyFinished,
        ),
        <Dependency>{Dependency(thingId: "t0", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "t1"), other},
      );
    });
  });

  group("UserMutations of the session settings, like the app's UserRepository", () {
    test("sessionDuration writes the duration and starts the session now", () {
      expect(UserMutations.sessionDuration(sessionDuration: const Duration(minutes: 90), now: now), <String, dynamic>{
        "sessionDuration": const Duration(minutes: 90).inMicroseconds,
        "sessionStart": nowStored,
      });
    });

    test("avoidedGroups, groupAvoidanceType, minimumImportanceRequired and startSessionWithShortTask write one field each", () {
      expect(UserMutations.avoidedGroups(avoidedGroups: <String>{"g1"}), <String, dynamic>{
        "avoidedGroups": <String>["g1"],
      });
      expect(UserMutations.groupAvoidanceType(groupAvoidanceType: GroupAvoidanceType.completelyAvoid), <String, dynamic>{"groupAvoidanceType": 2});
      expect(UserMutations.minimumImportanceRequired(minimumImportance: 1 / 3), <String, dynamic>{"minimumImportanceRequired": 1 / 3});
      expect(UserMutations.startSessionWithShortTask(startSessionWithShortTask: false), <String, dynamic>{"startSessionWithShortTask": false});
    });

    test("unmetNeeds writes the whole map under its stored key", () {
      expect(
        UserMutations.unmetNeeds(
          unmetNeeds: <String, Set<String>>{
            "g1": <String>{"n1"},
          },
        ),
        <String, dynamic>{
          "unmetGroupNeeds": <String, dynamic>{
            "g1": <String>["n1"],
          },
        },
      );
    });

    test("unmetNeedsForGroup replaces the unmet Needs of one group, and drops the group when none are left", () {
      final UserFS user = UserFS(
        id: "u1",
        unmetNeeds: <String, Set<String>>{
          "g1": <String>{"n1"},
          "g2": <String>{"n2"},
        },
      );
      expect(UserMutations.unmetNeedsForGroup(user: user, groupId: "g1", unmetNeedIds: <String>{"n3"}), <String, Set<String>>{
        "g1": <String>{"n3"},
        "g2": <String>{"n2"},
      });
      expect(UserMutations.unmetNeedsForGroup(user: user, groupId: "g2", unmetNeedIds: <String>{}), <String, Set<String>>{
        "g1": <String>{"n1"},
      });
    });
  });
}
