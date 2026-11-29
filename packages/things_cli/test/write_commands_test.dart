import "dart:convert";

import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

const String nowStored = "2026-01-01T12:00:00.000Z";

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args) => runThings(args, server: firestore.server, fileSystem: loggedInFileSystem(), clock: FakeClock(libraryNow));

  List<FakeWrite> writes() => firestore.appliedWrites;

  final Map<String, Object?> clearedActiveThing = <String, Object?>{"activeThing": null, "activeThingGroup": null, "activeThingSetDate": nowStored};
  const List<String> activeThingMask = <String>["activeThing", "activeThingGroup", "activeThingSetDate"];

  group("next --set-active", () {
    test("stores the picked Thing as the active Thing with the app's three fields", () async {
      final CliRun result = await run(<String>["next", "--set-active", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["activeThingSet"], isTrue);
      final FakeWrite write = writes().single;
      expect(write.path, "users/$fakeUid");
      expect(write.mustExist, isTrue);
      expect(write.mask, activeThingMask);
      // t5, not t1: the seeded user marks t1's Need as unmet, and the pick respects it (issue #73).
      expect(write.fields, <String, Object?>{"activeThing": "t5", "activeThingGroup": "g2", "activeThingSetDate": nowStored});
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
      final FakeWrite write = writes().single;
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

      expect(firestore.commits, hasLength(1), reason: "both writes go in one atomic commit");
      expect(writes().map((FakeWrite w) => w.path), <String>["users/$fakeUid", "groups/g2/things/t5"]);
      expect(writes().every((FakeWrite w) => w.mustExist), isTrue);
      expect(writes().first.mask, activeThingMask);
      expect(writes().first.fields, clearedActiveThing);
      expect(jsonOut(result)["clearedActiveThing"], isTrue);
    });
  });

  group("reject", () {
    test("records the rejection time with a partial update", () async {
      final CliRun result = await run(<String>["reject", "g1/t1", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final FakeWrite write = writes().single;
      expect(write.path, "groups/g1/things/t1");
      expect(write.mask, <String>["lastRejection", "updateDate"]);
      expect(write.fields, <String, Object?>{"lastRejection": nowStored, "updateDate": nowStored});
      expect((jsonOut(result)["thing"]! as Map<String, Object?>)["blockReason"], "recentRejection");
    });

    test("then clears the active Thing when it rejects it, like the app", () async {
      final CliRun result = await run(<String>["reject", "t5", "--json"]);
      expect(firestore.commits, hasLength(1), reason: "both writes go in one atomic commit");
      expect(writes().map((FakeWrite w) => w.path), <String>["groups/g2/things/t5", "users/$fakeUid"]);
      expect(writes().last.fields, clearedActiveThing);
      expect(jsonOut(result)["clearedActiveThing"], isTrue);
    });

    test("--delete deletes the Thing instead, like the delete choice of the app's rejection page", () async {
      final CliRun result = await run(<String>["reject", "t5", "--delete", "--json"]);

      expect(firestore.commits, hasLength(1), reason: "both writes go in one atomic commit");
      expect(writes().map((FakeWrite w) => w.path), <String>["users/$fakeUid", "groups/g2/things/t5"]);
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
        "critical",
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
      final FakeWrite write = writes().single;
      expect(firestore.creates, hasLength(1));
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
      expect(thing["id"], "new-doc-1");
      expect(thing["url"], "https://things.example.com/#/thing/g1/new-doc-1");
    });

    test("uses the app's defaults for the options that are not given", () async {
      await run(<String>["add", "--group", "g2", "--name", "Call Ana", "--json"]);
      final Map<String, Object?> fields = writes().single.fields;
      expect(fields["importance"], 2 / 3);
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
      "a number as importance": <String>["--group", "Home", "--name", "A", "--importance", "0.33"],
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

  group("preconditions", () {
    test("every partial update requires the document to exist, so a write never creates a document", () async {
      await run(<String>["complete", "g1/t1", "--json"]);
      await run(<String>["reject", "t5", "--json"]);
      await run(<String>["next", "--set-active", "--json"]);
      expect(writes(), isNotEmpty);
      expect(writes().every((FakeWrite w) => w.mustExist), isTrue);
    });

    test("a Thing deleted between the load and the write fails with thing_not_found and writes nothing", () async {
      firestore.beforeCommit = () => firestore.documents.remove("groups/g2/things/t5");
      final CliRun result = await run(<String>["complete", "t5", "--json"]);

      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "thing_not_found");
      expect(firestore.commits, isEmpty);
      expect(firestore.documents["users/$fakeUid"]!["activeThing"], "t5", reason: "the user write is in the same failed commit");
      expect(firestore.documents.containsKey("groups/g2/things/t5"), isFalse, reason: "no stub document");
    });

    test("next --set-active refuses to write when the user document does not exist, and never creates it", () async {
      firestore.documents.remove("users/$fakeUid");
      final CliRun result = await run(<String>["next", "--minutes", "30", "--set-active", "--json"]);

      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "user_not_found");
      expect(writes(), isEmpty);
      expect(firestore.documents.containsKey("users/$fakeUid"), isFalse);
    });
  });

  group("stored dates", () {
    test("a clock in local time stores the same UTC text as the app, with Z", () async {
      final CliRun result = await runThings(
        <String>["reject", "g1/t1", "--json"],
        server: firestore.server,
        fileSystem: loggedInFileSystem(),
        clock: FakeClock(libraryNow.toLocal()),
      );
      expect(result.exitCode, 0, reason: result.err);
      expect(writes().single.fields, <String, Object?>{"lastRejection": nowStored, "updateDate": nowStored});
    });

    test("add stores --start and --finish with an offset as UTC text", () async {
      await run(<String>[
        "add",
        "--group",
        "Home",
        "--name",
        "A",
        "--start",
        "2026-01-05T09:00:00+01:00",
        "--finish",
        "2026-01-06T10:00:00-05:00",
        "--json",
      ]);
      expect(writes().single.fields["startDate"], "2026-01-05T08:00:00.000Z");
      expect(writes().single.fields["finishDate"], "2026-01-06T15:00:00.000Z");
    });
  });

  group("complete and lost updates", () {
    test("rewrites the completion dates only if the Thing is unchanged since the load", () async {
      final String loaded = firestore.updateTimeOf("groups/g1/things/t3");
      await run(<String>["complete", "g1/t3", "--json"]);
      expect(writes().single.updateTime, loaded);
    });

    test("a completion recorded by someone else in between fails with concurrent_change and writes nothing", () async {
      firestore.beforeCommit = () => firestore.touch("groups/g1/things/t3");
      final CliRun result = await run(<String>["complete", "g1/t3", "--json"]);
      expect(jsonError(result)["code"], "concurrent_change");
      expect(firestore.commits, isEmpty);
    });
  });
}
