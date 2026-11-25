import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/firestore/firestore_values.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

/// One write as the server received it: method, document path, update mask, and the plain fields of the body.
class Write {
  Write(http.Request request)
    : method = request.method,
      path = Uri.decodeComponent(request.url.path).split("/documents/").last,
      mask = request.url.queryParametersAll["updateMask.fieldPaths"],
      fields = fromFirestoreFields(((jsonDecode(request.body) as Map<String, Object?>)["fields"] as Map<String, Object?>?) ?? <String, Object?>{});

  final String method;
  final String path;
  final List<String>? mask;
  final Map<String, Object?> fields;
}

const String nowStored = "2026-01-01T12:00:00.000Z";

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args) => runThings(args, server: firestore.server, fileSystem: loggedInFileSystem(), clock: FakeClock(libraryNow));

  List<Write> writes() => firestore.writes.map(Write.new).toList();

  final Map<String, Object?> clearedActiveThing = <String, Object?>{"activeThing": null, "activeThingGroup": null, "activeThingSetDate": nowStored};
  const List<String> activeThingMask = <String>["activeThing", "activeThingGroup", "activeThingSetDate"];

  group("next --set-active", () {
    test("stores the picked Thing as the active Thing with the app's three fields", () async {
      final CliRun result = await run(<String>["next", "--set-active", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["activeThingSet"], isTrue);
      final Write write = writes().single;
      expect(write.method, "PATCH");
      expect(write.path, "users/$fakeUid");
      expect(write.mask, activeThingMask);
      expect(write.fields, <String, Object?>{"activeThing": "t1", "activeThingGroup": "g1", "activeThingSetDate": nowStored});
      // The other fields of the user document stay as they were.
      expect(firestore.documents["users/$fakeUid"]!["minimumImportanceRequired"], 0);
    });

    test("writes nothing when no Thing fits", () async {
      firestore.documents["users/$fakeUid"]!["sessionDuration"] = null;
      final CliRun result = await run(<String>["next", "--set-active", "--json"]);
      expect(jsonOut(result)["activeThingSet"], isFalse);
      expect(writes(), isEmpty);
    });

    test("without --set-active, next reports activeThingSet false and writes nothing", () async {
      expect(jsonOut(await run(<String>["next", "--json"]))["activeThingSet"], isFalse);
      expect(writes(), isEmpty);
    });
  });

  group("complete", () {
    test("adds now to the sorted completion dates with a partial update", () async {
      final CliRun result = await run(<String>["complete", "g1/t3", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final Write write = writes().single;
      expect(write.path, "groups/g1/things/t3");
      expect(write.mask, <String>["completionDates", "updateDate"]);
      expect(write.fields, <String, Object?>{
        "completionDates": <Object?>["2025-12-30T10:00:00.000Z", nowStored],
        "updateDate": nowStored,
      });
      expect(firestore.documents["groups/g1/things/t3"]!["name"], "Old task");
      expect(jsonOut(result)["clearedActiveThing"], isFalse);
    });

    test("prints the Thing with its new state", () async {
      final Map<String, Object?> out = jsonOut(await run(<String>["complete", "t1", "--json"]));
      expect((out["thing"]! as Map<String, Object?>)["completion"], "fullyFinished");
    });

    test("first clears the active Thing when it completes it, like the app", () async {
      final CliRun result = await run(<String>["complete", "t5", "--json"]);

      expect(writes().map((Write w) => w.path), <String>["users/$fakeUid", "groups/g2/things/t5"]);
      expect(writes().first.mask, activeThingMask);
      expect(writes().first.fields, clearedActiveThing);
      expect(jsonOut(result)["clearedActiveThing"], isTrue);
    });
  });

  group("reject", () {
    test("records the rejection time with a partial update", () async {
      final CliRun result = await run(<String>["reject", "g1/t1", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final Write write = writes().single;
      expect(write.path, "groups/g1/things/t1");
      expect(write.mask, <String>["lastRejection", "updateDate"]);
      expect(write.fields, <String, Object?>{"lastRejection": nowStored, "updateDate": nowStored});
      expect((jsonOut(result)["thing"]! as Map<String, Object?>)["blockReason"], "recentRejection");
    });

    test("then clears the active Thing when it rejects it, like the app", () async {
      final CliRun result = await run(<String>["reject", "t5", "--json"]);
      expect(writes().map((Write w) => w.path), <String>["groups/g2/things/t5", "users/$fakeUid"]);
      expect(writes().last.fields, clearedActiveThing);
      expect(jsonOut(result)["clearedActiveThing"], isTrue);
    });

    test("--delete deletes the Thing instead, like the delete choice of the app's rejection page", () async {
      final CliRun result = await run(<String>["reject", "t5", "--delete", "--json"]);

      expect(writes().map((Write w) => w.path), <String>["users/$fakeUid", "groups/g2/things/t5"]);
      expect(writes().last.mask, <String>["deletionDate", "updateDate"]);
      expect(writes().last.fields, <String, Object?>{"deletionDate": nowStored, "updateDate": nowStored});
      expect(jsonOut(result)["deleted"], isTrue);
    });
  });

  group("add", () {
    test("creates the Thing like the app: core defaults, a creation id, and no id or group id in the fields", () async {
      final CliRun result = await run(<String>[
        "add",
        "--group",
        "Home",
        "--name",
        "  Buy milk ",
        "--description",
        "Oat milk",
        "--importance",
        "1",
        "--duration-min",
        "10",
        "--duration-max",
        "20",
        "--start",
        "2026-01-05T08:00:00Z",
        "--finish",
        "2026-01-31T18:00:00Z",
        "--json",
      ]);

      expect(result.exitCode, 0, reason: result.err);
      final Write write = writes().single;
      expect(write.method, "POST");
      expect(write.path, "groups/g1/things");
      expect(write.mask, isNull);
      expect(write.fields, <String, Object?>{
        "creationId": "creation-id-1",
        "name": "Buy milk",
        "description": "Oat milk",
        "completionDates": <Object?>[],
        "deletionDate": null,
        "startDate": "2026-01-05T08:00:00.000Z",
        "finishDate": "2026-01-31T18:00:00.000Z",
        "weeklySchedule": null,
        "importance": 1.0,
        "needs": <Object?>[],
        "lastRejection": null,
        "durationMin": 10 * minuteMicroseconds,
        "durationMax": 20 * minuteMicroseconds,
        "repetitions": 1,
        "repetitionsUnit": -1,
        "wait": 0,
        "waitUnit": 2,
        "dependencies": <Object?>[],
        "lastUpdateOfDependants": null,
        "updateDate": nowStored,
        "documentType": "Thing",
      });
      final Map<String, Object?> thing = jsonOut(result)["thing"]! as Map<String, Object?>;
      expect(thing["id"], "auto-1");
      expect(thing["url"], "https://things.example.com/#/thing/g1/auto-1");
    });

    test("uses the app's defaults for the options that are not given", () async {
      await run(<String>["add", "--group", "g2", "--name", "Call Ana", "--json"]);
      final Map<String, Object?> fields = writes().single.fields;
      expect(fields["importance"], 0.6666666666666666);
      expect(fields["durationMin"], 0);
      expect(fields["durationMax"], 5 * minuteMicroseconds);
      expect(fields["description"], isNull);
    });

    test("refuses a name of only spaces with invalid_thing, the core rule of the app editor", () async {
      final CliRun result = await run(<String>["add", "--group", "Home", "--name", "   ", "--json"]);
      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "invalid_thing");
      expect(writes(), isEmpty);
    });

    final Map<String, List<String>> usageErrors = <String, List<String>>{
      "no --name": <String>["--group", "Home"],
      "no --group": <String>["--name", "A"],
      "importance above 1": <String>["--group", "Home", "--name", "A", "--importance", "1.5"],
      "minimum above maximum": <String>["--group", "Home", "--name", "A", "--duration-min", "30", "--duration-max", "10"],
      "a date that is not a date": <String>["--group", "Home", "--name", "A", "--start", "tomorrow"],
      "finish before start": <String>["--group", "Home", "--name", "A", "--start", "2026-02-01", "--finish", "2026-01-01"],
    };
    for (final MapEntry<String, List<String>> entry in usageErrors.entries) {
      test("refuses ${entry.key} as a usage error, without a write", () async {
        final CliRun result = await run(<String>["add", ...entry.value, "--json"]);
        expect(result.exitCode, 64);
        expect(jsonError(result)["code"], "usage");
        expect(writes(), isEmpty);
      });
    }

    test("fails with group_not_found for a group that is not the person's", () async {
      final CliRun result = await run(<String>["add", "--group", "g3", "--name", "A", "--json"]);
      expect(jsonError(result)["code"], "group_not_found");
      expect(writes(), isEmpty);
    });
  });
}
