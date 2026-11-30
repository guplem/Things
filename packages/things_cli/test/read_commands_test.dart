import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

List<String> refsOf(Object? things) =>
    (things! as List<Object?>).map((Object? t) => "${(t! as Map<String, Object?>)["groupId"]}/${(t as Map<String, Object?>)["id"]}").toList();

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args, {String? instanceUrl = "https://things.example.com"}) => runThings(
    args,
    server: firestore.server,
    fileSystem: loggedInFileSystem(instanceUrl: instanceUrl),
    clock: FakeClock(libraryNow),
  );

  group("list", () {
    test("lists the Things of every group of the person, without deleted Things, sorted by group and name", () async {
      final CliRun result = await run(<String>["list", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(refsOf(jsonOut(result)["things"]), <String>["g1/t3", "g1/t2", "g1/dup", "g1/t1", "g2/dup", "g2/t5"]);
      expect(firestore.writes, isEmpty);
    });

    test("describes each Thing with its state, durations in minutes and web-app link", () async {
      final CliRun result = await run(<String>["list", "--json"]);
      final List<Object?> things = jsonOut(result)["things"]! as List<Object?>;
      Map<String, Object?> item(String id) =>
          things.cast<Map<String, Object?>>().firstWhere((Map<String, Object?> t) => t["groupId"] == "g1" && t["id"] == id);

      expect(item("t1"), <String, Object?>{
        "id": "t1",
        "groupId": "g1",
        "groupName": "Home",
        "name": "Water the plants",
        "description": "Both balconies",
        "importance": 0.6666666666666666,
        "importanceLevel": "mandatory",
        "durationMinimumMinutes": 5,
        "durationMaximumMinutes": 10,
        "state": "ready",
        "blockReason": null,
        "completion": "notStarted",
        "deleted": false,
        "dependencies": <Object?>[],
        "needs": <Object?>[
          <String, Object?>{"id": "n1", "name": "Car"},
        ],
        "startDate": null,
        "finishDate": null,
        "weeklySchedule": <Object?>[],
        "frequency": <String, Object?>{"repetitions": 1, "repetitionsUnit": "total", "wait": 0, "waitUnit": "day"},
        "completionDates": <Object?>[],
        "lastRejection": null,
        "nextExecutionDate": null,
        "url": "https://things.example.com/#/thing/g1/t1",
      });
      expect(item("t2")["importance"], 1.0);
      expect(item("t2")["state"], "blocked");
      expect(item("t2")["blockReason"], "startDate");
      expect(item("t3")["blockReason"], "completion");
      expect(item("t3")["completion"], "fullyFinished");
    });

    test("loads the user, the groups, and the Things of each group with one request each", () async {
      await run(<String>["list", "--json"]);
      expect(firestore.requests.map((http.Request r) => "${r.method} ${Uri.decodeComponent(r.url.path).split("documents").last}"), <String>[
        "GET /users/$fakeUid",
        "POST :runQuery",
        "GET /groups/g1/things",
        "GET /groups/g2/things",
      ]);
    });

    final Map<String, List<String>> byState = <String, List<String>>{
      "ready": <String>["g1/dup", "g1/t1", "g2/dup", "g2/t5"],
      "blocked": <String>["g1/t3", "g1/t2"],
      "not-started": <String>["g1/t2", "g1/dup", "g1/t1", "g2/dup", "g2/t5"],
      "fully-finished": <String>["g1/t3"],
      "deleted": <String>["g1/t4"],
      "all": <String>["g1/t4", "g1/t3", "g1/t2", "g1/dup", "g1/t1", "g2/dup", "g2/t5"],
    };
    for (final MapEntry<String, List<String>> entry in byState.entries) {
      test("--state ${entry.key} keeps the matching Things", () async {
        final CliRun result = await run(<String>["list", "--state", entry.key, "--json"]);
        expect(refsOf(jsonOut(result)["things"]), entry.value);
      });
    }

    test("--group accepts a group id or an exact group name", () async {
      expect(refsOf(jsonOut(await run(<String>["list", "--group", "g2", "--json"]))["things"]), <String>["g2/dup", "g2/t5"]);
      expect(refsOf(jsonOut(await run(<String>["list", "--group", "Work", "--json"]))["things"]), <String>["g2/dup", "g2/t5"]);
    });

    test("--group fails with group_not_found for a group that is not the person's", () async {
      final CliRun result = await run(<String>["list", "--group", "g3", "--json"]);
      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "group_not_found");
    });

    test("--groups keeps the Things of every listed group, by id or name", () async {
      expect(refsOf(jsonOut(await run(<String>["list", "--groups", "g1,Work", "--json"]))["things"]), <String>[
        "g1/t3",
        "g1/t2",
        "g1/dup",
        "g1/t1",
        "g2/dup",
        "g2/t5",
      ]);
      expect(refsOf(jsonOut(await run(<String>["list", "--groups", " Work ", "--json"]))["things"]), <String>["g2/dup", "g2/t5"]);
    });

    test("--exclude-groups leaves out the Things of the listed groups", () async {
      expect(refsOf(jsonOut(await run(<String>["list", "--exclude-groups", "Home", "--json"]))["things"]), <String>["g2/dup", "g2/t5"]);
    });

    test("--group and --groups add up, and --exclude-groups wins over both", () async {
      expect(refsOf(jsonOut(await run(<String>["list", "--group", "g1", "--groups", "g2", "--json"]))["things"]), <String>[
        "g1/t3",
        "g1/t2",
        "g1/dup",
        "g1/t1",
        "g2/dup",
        "g2/t5",
      ]);
      expect(
        refsOf(jsonOut(await run(<String>["list", "--groups", "g1,g2", "--exclude-groups", "g1", "--state", "ready", "--json"]))["things"]),
        <String>["g2/dup", "g2/t5"],
      );
      expect(refsOf(jsonOut(await run(<String>["list", "--group", "g2", "--exclude-groups", "g2", "--json"]))["things"]), isEmpty);
    });

    test("--groups and --exclude-groups fail with group_not_found for a group that is not the person's", () async {
      for (final String option in <String>["--groups", "--exclude-groups"]) {
        final CliRun result = await run(<String>["list", option, "g1,g3", "--json"]);
        expect(result.exitCode, 1, reason: option);
        expect(jsonError(result)["code"], "group_not_found", reason: option);
      }
    });

    test("an unknown --state is a usage error", () async {
      final CliRun result = await run(<String>["list", "--state", "sleeping", "--json"]);
      expect(result.exitCode, 64);
    });

    test("reads an old document with the legacy priority and completionDate fields like the app", () async {
      firestore.documents["groups/g2/things/old"] = <String, Object?>{
        "name": "Legacy",
        "priority": 0.9,
        "importance": 0.1,
        "completionDate": "2025-12-31T09:00:00.000Z",
        "documentType": "Thing",
      };
      final List<Object?> things = jsonOut(await run(<String>["list", "--state", "all", "--json"]))["things"]! as List<Object?>;
      final Map<String, Object?> old = things.cast<Map<String, Object?>>().firstWhere((Map<String, Object?> t) => t["id"] == "old");
      expect(old["importance"], 0.9);
      expect(old["completion"], "fullyFinished");
    });

    test("leaves out url when no instance URL is stored", () async {
      final CliRun result = await run(<String>["list", "--json"], instanceUrl: null);
      expect(
        (jsonOut(result)["things"]! as List<Object?>).cast<Map<String, Object?>>().every((Map<String, Object?> t) => !t.containsKey("url")),
        isTrue,
      );
    });

    test("prints one short line per Thing without --json", () async {
      final CliRun result = await run(<String>["list", "--group", "Work"]);
      expect(result.out.trim().split("\n"), <String>["ready  Same id at work  (Work)  g2/dup", "ready  Write the report  (Work)  g2/t5"]);
    });
  });

  group("show", () {
    test("prints the computed state and every stored field of a Thing", () async {
      final CliRun result = await run(<String>["show", "g1/t2", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final Map<String, Object?> out = jsonOut(result);
      expect((out["thing"]! as Map<String, Object?>)["blockReason"], "startDate");
      final Map<String, Object?> stored = out["stored"]! as Map<String, Object?>;
      expect(stored["startDate"], "2026-02-01T00:00:00.000Z");
      expect(stored["durationMax"], 5 * minuteMicroseconds);
      expect(stored["repetitionsUnit"], -1);
      expect(stored.keys, isNot(contains("groupId")));
    });

    test("accepts a bare Thing id that is unique among the person's groups", () async {
      final CliRun result = await run(<String>["show", "t5", "--json"]);
      expect((jsonOut(result)["thing"]! as Map<String, Object?>)["groupId"], "g2");
    });

    test("fails with thing_ambiguous for a bare id that exists in two groups, and names both", () async {
      final CliRun result = await run(<String>["show", "dup", "--json"]);
      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "thing_ambiguous");
      expect(jsonError(result)["message"], allOf(contains("g1/dup"), contains("g2/dup")));
    });

    test("fails with thing_not_found for an unknown id and for a Thing in a group of somebody else", () async {
      expect(jsonError(await run(<String>["show", "nope", "--json"]))["code"], "thing_not_found");
      expect(jsonError(await run(<String>["show", "g3/t9", "--json"]))["code"], "thing_not_found");
    });

    test("needs exactly one Thing argument", () async {
      expect((await run(<String>["show", "--json"])).exitCode, 64);
    });
  });

  group("next", () {
    test("picks like the app: from the person's session time, without writing", () async {
      firestore.documents["users/$fakeUid"]!["unmetGroupNeeds"] = <String, Object?>{};
      final CliRun result = await run(<String>["next", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final Map<String, Object?> out = jsonOut(result);
      expect((out["thing"]! as Map<String, Object?>)["id"], "t1");
      expect(out["reason"], isNull);
      expect(out["availableMinutes"], 50);
      expect(firestore.writes, isEmpty);
    });

    test("never picks a Thing that needs a Need marked as unmet, like the app's session schedule (issue #73)", () async {
      // The seeded user marks the Need n1 of g1 as unmet, and t1 needs it.
      final Map<String, Object?> out = jsonOut(await run(<String>["next", "--json"]));
      expect((out["thing"]! as Map<String, Object?>)["id"], "t5");
    });

    test("says how many Things only an unmet Need holds back when nothing is available", () async {
      firestore.documents.remove("groups/g1/things/dup");
      final CliRun result = await run(<String>["next", "--groups", "g1", "--minutes", "30", "--json"]);
      final Map<String, Object?> out = jsonOut(result);
      expect(out["thing"], isNull);
      expect(out["reason"], "nothingAvailable");
      expect(out["heldBackByUnmetNeeds"], 1);
      final CliRun text = await run(<String>["next", "--groups", "g1", "--minutes", "30"]);
      expect(text.out, contains("1 Thing waits for a Need that you marked as unmet"));
    });

    test("--minutes replaces the session time for this call", () async {
      // t1 needs at least 5 minutes, so it does not fit in 3.
      final Map<String, Object?> out = jsonOut(await run(<String>["next", "--minutes", "3", "--json"]));
      expect((out["thing"]! as Map<String, Object?>)["id"], "t5");
      expect(out["availableMinutes"], 3);
    });

    test("--groups and --exclude-groups limit the groups for this call", () async {
      expect(((jsonOut(await run(<String>["next", "--groups", "Work", "--json"])))["thing"]! as Map<String, Object?>)["id"], "t5");
      expect(((jsonOut(await run(<String>["next", "--exclude-groups", "g1", "--json"])))["thing"]! as Map<String, Object?>)["id"], "t5");
    });

    test("says noAvailableTime when the session has ended and there is no --minutes", () async {
      firestore.documents["users/$fakeUid"]!["sessionDuration"] = null;
      final CliRun result = await run(<String>["next", "--json"]);
      expect(result.exitCode, 0);
      expect(jsonOut(result), containsPair("thing", null));
      expect(jsonOut(result), containsPair("reason", "noAvailableTime"));
    });

    test("says nothingAvailable, and when the next Thing becomes available", () async {
      firestore.documents.removeWhere((String path, _) => path.contains("/things/"));
      firestore.documents["groups/g1/things/w1"] = <String, Object?>{
        "name": "Stretch",
        "documentType": "Thing",
        "repetitionsUnit": -2,
        "wait": 2,
        "waitUnit": 1,
        "completionDates": <Object?>["2026-01-01T11:00:00.000Z"],
      };
      final Map<String, Object?> out = jsonOut(await run(<String>["next", "--json"]));
      expect(out["thing"], isNull);
      expect(out["reason"], "nothingAvailable");
      expect(out["nextAvailableAt"], "2026-01-01T13:00:00.000Z");
    });

    test("--minutes must be a positive whole number", () async {
      expect((await run(<String>["next", "--minutes", "0", "--json"])).exitCode, 64);
      expect((await run(<String>["next", "--minutes", "abc", "--json"])).exitCode, 64);
    });
  });

  group("active", () {
    test("prints the stored active Thing and since when it is active", () async {
      final Map<String, Object?> out = jsonOut(await run(<String>["active", "--json"]));
      expect((out["thing"]! as Map<String, Object?>)["id"], "t5");
      expect(out["activeSince"], "2026-01-01T11:00:00.000Z");
    });

    test("prints null when there is no active Thing", () async {
      firestore.documents["users/$fakeUid"]!["activeThing"] = null;
      final CliRun result = await run(<String>["active", "--json"]);
      expect(jsonOut(result)["thing"], isNull);
      expect((await run(<String>["active"])).out, contains("No active Thing"));
    });

    test("prints null, writes nothing, and next still works when the active Thing's group is gone or was left", () async {
      firestore.documents.remove("groups/g2");
      final CliRun active = await run(<String>["active", "--json"]);
      expect(active.exitCode, 0, reason: active.err);
      expect(jsonOut(active), <String, Object?>{"thing": null, "activeSince": null});
      final CliRun next = await run(<String>["next", "--minutes", "60", "--json"]);
      expect(next.exitCode, 0, reason: next.err);
      expect((jsonOut(next)["thing"]! as Map<String, Object?>)["groupId"], "g1");
      expect(firestore.commits, isEmpty);
    });
  });
}
