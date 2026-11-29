import "dart:convert";

import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

const String nowStored = "2026-01-01T12:00:00.000Z";

/// One stored window of a weekly schedule, as the app writes it.
Map<String, Object?> window(String id, String start, String end, Set<String> days) => <String, Object?>{
  "id": id,
  "timeFrame": <String, Object?>{"start": start, "end": end},
  for (final String day in <String>["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]) day: days.contains(day),
};

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args) => runThings(args, server: firestore.server, fileSystem: loggedInFileSystem(), clock: FakeClock(libraryNow));

  Map<String, Object?> thingOf(CliRun result) => jsonOut(result)["thing"]! as Map<String, Object?>;

  FakeWrite onlyWrite() => firestore.commits.single.single;

  group("frequency", () {
    test("add stores the frequency in the app's stored form", () async {
      final CliRun result = await run(<String>[
        "add",
        "--group",
        "Home",
        "--name",
        "Run",
        "--repetitions",
        "3",
        "--repetitions-unit",
        "week",
        "--wait",
        "1",
        "--wait-unit",
        "day",
        "--json",
      ]);
      expect(result.exitCode, 0, reason: result.err);
      final Map<String, Object?> stored = firestore.documents["groups/g1/things/new-doc-1"]!;
      expect(stored["repetitions"], 3);
      expect(stored["repetitionsUnit"], 3);
      expect(stored["wait"], 1);
      expect(stored["waitUnit"], 2);
      expect(thingOf(result)["frequency"], <String, Object?>{"repetitions": 3, "repetitionsUnit": "week", "wait": 1, "waitUnit": "day"});
    });

    test("edit writes the four frequency fields and finishDate together, like the app's frequencyChange", () async {
      firestore.documents["groups/g1/things/t1"]!["finishDate"] = "2026-03-01T00:00:00.000Z";
      final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
      final CliRun result = await run(<String>["edit", "g1/t1", "--repetitions-unit", "any-time", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().fields, <String, Object?>{
        "repetitions": 1,
        "repetitionsUnit": -2,
        "wait": 0,
        "waitUnit": 2,
        "finishDate": "2026-03-01T00:00:00.000Z",
        "updateDate": nowStored,
      });
      expect(jsonOut(result)["changedFields"], <Object?>["repetitionsUnit"]);
      // The five fields come from the loaded copy, so a frequency saved in the app in between must fail the write, not be reverted.
      expect(onlyWrite().updateTime, loaded);
    });

    test("refuses repetitions below 1 and a negative wait, like the app's editor", () async {
      expect(jsonError(await run(<String>["edit", "g1/t1", "--repetitions", "0", "--json"]))["code"], "usage");
      expect(jsonError(await run(<String>["edit", "g1/t1", "--wait", "-1", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });

    test("warns when a dependant that needs this Thing fully finished can never start", () async {
      firestore.documents["groups/g2/things/t5"]!["dependencies"] = <Object?>[
        <String, Object?>{"thingId": "t1", "groupId": "g1", "dependantThingId": "t5", "completionCriteria": 0},
      ];
      final CliRun result = await run(<String>["edit", "g1/t1", "--repetitions-unit", "day", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect((jsonOut(result)["warnings"]! as List<Object?>).single, contains("Write the report"));
    });
  });

  group("weekly schedule", () {
    test("add stores each window like the app's editor", () async {
      final CliRun result = await run(<String>[
        "add",
        "--group",
        "Home",
        "--name",
        "Gym",
        "--schedule",
        "mon-wed,fri 18:00-20:30",
        "--schedule",
        "weekends 9:00-12:00",
        "--json",
      ]);
      expect(result.exitCode, 0, reason: result.err);
      final List<Object?> list =
          (firestore.documents["groups/g1/things/new-doc-1"]!["weeklySchedule"]! as Map<String, Object?>)["list"]! as List<Object?>;
      expect(list, hasLength(2));
      final Map<String, Object?> first = list.first! as Map<String, Object?>;
      expect(first["timeFrame"], <String, Object?>{"start": "18:00", "end": "20:30"});
      expect(
        <String>[
          for (final String d in <String>["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"])
            if (first[d] == true) d,
        ],
        <String>["monday", "tuesday", "wednesday", "friday"],
      );
      expect(first["id"], isA<String>());
      expect((thingOf(result)["weeklySchedule"]! as List<Object?>).last, <String, Object?>{
        "id": (list.last! as Map<String, Object?>)["id"],
        "days": <Object?>["sat", "sun"],
        "start": "09:00",
        "end": "12:00",
      });
    });

    test("edit --schedule replaces the windows and keeps the id of a window that stays the same", () async {
      firestore.documents["groups/g1/things/t1"]!["weeklySchedule"] = <String, Object?>{
        "list": <Object?>[
          window("w1", "09:00", "17:00", <String>{"monday", "tuesday", "wednesday", "thursday", "friday"}),
          window("w2", "10:00", "11:00", <String>{"sunday"}),
        ],
      };
      final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
      final CliRun result = await run(<String>["edit", "g1/t1", "--schedule", "weekdays 09:00-17:00", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().fields, <String, Object?>{
        "weeklySchedule": <String, Object?>{
          "list": <Object?>[
            window("w1", "09:00", "17:00", <String>{"monday", "tuesday", "wednesday", "thursday", "friday"}),
          ],
        },
        "updateDate": nowStored,
      });
      expect(onlyWrite().updateTime, loaded);
    });

    test("edit --clear schedule removes the weekly schedule", () async {
      firestore.documents["groups/g1/things/t1"]!["weeklySchedule"] = <String, Object?>{
        "list": <Object?>[
          window("w1", "09:00", "17:00", <String>{"monday"}),
        ],
      };
      await run(<String>["edit", "g1/t1", "--clear", "schedule", "--json"]);
      expect(onlyWrite().fields, <String, Object?>{"weeklySchedule": null, "updateDate": nowStored});
    });

    test("refuses a window that is not \"<days> <HH:MM>-<HH:MM>\", or that ends before it starts", () async {
      for (final String bad in <String>["mon 9-17", "someday 09:00-10:00", "mon 18:00-09:00", "mon 25:00-26:00", "09:00-10:00"]) {
        final CliRun result = await run(<String>["edit", "g1/t1", "--schedule", bad, "--json"]);
        expect(jsonError(result)["code"], "usage", reason: bad);
      }
      expect(firestore.commits, isEmpty);
    });
  });

  group("dependency rule", () {
    Map<String, Object?> stored(String thingId, String groupId, int criteria) => <String, Object?>{
      "thingId": thingId,
      "groupId": groupId,
      "dependantThingId": "t1",
      "completionCriteria": criteria,
    };

    test("edit --depends-on-fully adds a dependency that needs the other Thing fully finished", () async {
      final CliRun result = await run(<String>["edit", "g1/t1", "--depends-on-fully", "g2/t5", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().fields["dependencies"], <Object?>[stored("t5", "g2", 0)]);
      expect(((thingOf(result)["dependencies"]! as List<Object?>).single! as Map<String, Object?>)["completionCriteria"], "fullyFinished");
    });

    test("edit --depends-on-fully on an existing dependency changes its rule", () async {
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t5", "g2", 1)];
      await run(<String>["edit", "g1/t1", "--depends-on-fully", "t5", "--json"]);
      expect(onlyWrite().fields["dependencies"], <Object?>[stored("t5", "g2", 0)]);
    });

    test("edit --dependency-rule sets the rule back to temporarily finished, also for a Thing that no longer exists", () async {
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t5", "g2", 0), stored("gone", "g9", 0)];
      final CliRun result = await run(<String>[
        "edit",
        "g1/t1",
        "--dependency-rule",
        "g2/t5=temporarily-finished",
        "--dependency-rule",
        "g9/gone=temporarily-finished",
        "--json",
      ]);
      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().fields["dependencies"], <Object?>[stored("t5", "g2", 1), stored("gone", "g9", 1)]);
    });

    test("edit --dependency-rule fails for a Thing that is not a dependency, or for an unknown rule", () async {
      expect(jsonError(await run(<String>["edit", "g1/t1", "--dependency-rule", "g2/t5=fully-finished", "--json"]))["code"], "dependency_not_found");
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t5", "g2", 1)];
      expect(jsonError(await run(<String>["edit", "g1/t1", "--dependency-rule", "g2/t5=done", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a rule that needs a Thing that never ends to be fully finished", () async {
      firestore.documents["groups/g2/things/t5"]!["repetitionsUnit"] = 2;
      expect(jsonError(await run(<String>["edit", "g1/t1", "--depends-on-fully", "g2/t5", "--json"]))["code"], "dependency_incompatible");
      expect(firestore.commits, isEmpty);
    });
  });

  test("refuses contradictory dependency options for the same Thing with usage", () async {
    firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[
      <String, Object?>{"thingId": "t5", "groupId": "g2", "dependantThingId": "t1", "completionCriteria": 1},
    ];
    for (final List<String> args in <List<String>>[
      <String>["--depends-on", "g2/t5", "--depends-on-fully", "g2/t5"],
      <String>["--dependency-rule", "g2/t5=temporarily-finished", "--depends-on-fully", "g2/t5"],
    ]) {
      expect(jsonError(await run(<String>["edit", "g1/t1", ...args, "--json"]))["code"], "usage", reason: args.join(" "));
    }
    expect(
      jsonError(await run(<String>["add", "--group", "g1", "--name", "X", "--depends-on", "g2/t5", "--depends-on-fully", "g2/t5", "--json"]))["code"],
      "usage",
    );
    expect(firestore.commits, isEmpty);
  });

  test("show gives the dates, the frequency, the schedule and the completion dates", () async {
    firestore.documents["groups/g1/things/t3"]!["finishDate"] = "2026-03-01T00:00:00.000Z";
    final Map<String, Object?> thing = thingOf(await run(<String>["show", "g1/t3", "--json"]));
    expect(thing["startDate"], isNull);
    expect(thing["finishDate"], "2026-03-01T00:00:00.000Z");
    expect(thing["weeklySchedule"], isEmpty);
    expect(thing["frequency"], <String, Object?>{"repetitions": 1, "repetitionsUnit": "total", "wait": 0, "waitUnit": "day"});
    expect(thing["completionDates"], <Object?>["2025-12-30T10:00:00.000Z"]);
    expect(thing["lastRejection"], isNull);
  });
}
