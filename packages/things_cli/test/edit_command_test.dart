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

  FakeWrite onlyWrite() => firestore.appliedWrites.single;

  test("writes only the changed field and updateDate, in one commit on an existing document", () async {
    final CliRun result = await run(<String>["edit", "g1/t1", "--description", "Step 2: wait for the lawyer", "--json"]);

    expect(result.exitCode, 0, reason: result.err);
    expect(firestore.commits, hasLength(1));
    final FakeWrite write = onlyWrite();
    expect(write.path, "groups/g1/things/t1");
    expect(write.mustExist, isTrue);
    expect(write.mask, <String>["description", "updateDate"]);
    expect(write.fields, <String, Object?>{"description": "Step 2: wait for the lawyer", "updateDate": nowStored});
    expect(firestore.documents["groups/g1/things/t1"]!["name"], "Water the plants");
    final Map<String, Object?> out = jsonOut(result);
    expect((out["thing"]! as Map<String, Object?>)["description"], "Step 2: wait for the lawyer");
    expect(out["changedFields"], <Object?>["description"]);
  });

  test("a new importance also clears the legacy priority, like the app", () async {
    await run(<String>["edit", "g1/t1", "--importance", "critical", "--json"]);
    expect(onlyWrite().mask, unorderedEquals(<String>["importance", "priority", "updateDate"]));
    expect(onlyWrite().fields, <String, Object?>{"importance": 1.0, "priority": null, "updateDate": nowStored});
  });

  test("moves the start date, and the new state shows it", () async {
    final CliRun result = await run(<String>["edit", "g1/t2", "--start", "2026-03-01T09:00:00Z", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{"startDate": "2026-03-01T09:00:00.000Z", "updateDate": nowStored});
    expect((jsonOut(result)["thing"]! as Map<String, Object?>)["blockReason"], "startDate");
  });

  test("--clear removes an optional value", () async {
    final CliRun result = await run(<String>["edit", "g1/t2", "--clear", "start", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{"startDate": null, "updateDate": nowStored});
    expect((jsonOut(result)["thing"]! as Map<String, Object?>)["state"], "ready");

    firestore.commits.clear();
    await run(<String>["edit", "g1/t1", "--clear", "description,finish", "--json"]);
    // The app's editor stores an emptied description as "", not null.
    expect(onlyWrite().fields, <String, Object?>{"description": "", "updateDate": nowStored});
  });

  test("stores an emptied name or description as the app's editor does: trimmed, and \"\" when empty", () async {
    await run(<String>["edit", "g1/t1", "--description", "   ", "--name", " Water ", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{"name": "Water", "description": "", "updateDate": nowStored});
  });

  test("changes several fields in one write, and a new finish date also writes the frequency, like the app's frequencyChange", () async {
    final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
    await run(<String>["edit", "g1/t1", "--name", "  Water all plants ", "--duration-max", "20", "--finish", "2026-01-31T18:00:00Z", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{
      "name": "Water all plants",
      "finishDate": "2026-01-31T18:00:00.000Z",
      "durationMax": 20 * minuteMicroseconds,
      "repetitionsUnit": -1,
      "waitUnit": 2,
      "repetitions": 1,
      "wait": 0,
      "updateDate": nowStored,
    });
    expect(onlyWrite().updateTime, loaded);
  });

  test("an old document with a legacy priority keeps it when the importance does not change", () async {
    firestore.documents["groups/g2/things/old"] = <String, Object?>{"name": "Legacy", "priority": 0.9, "documentType": "Thing"};
    await run(<String>["edit", "g2/old", "--description", "New", "--json"]);
    expect(onlyWrite().mask, <String>["description", "updateDate"]);
  });

  test("writes nothing when the values are the same as the stored ones", () async {
    final CliRun result = await run(<String>["edit", "g1/t1", "--description", "Both balconies", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    expect(firestore.commits, isEmpty);
    expect(jsonOut(result)["changedFields"], <Object?>[]);
  });

  test("refuses to clear the description of a Thing that has no name, with invalid_thing", () async {
    firestore.documents["groups/g2/things/text"] = <String, Object?>{"description": "Only a description", "documentType": "Thing"};
    final CliRun result = await run(<String>["edit", "g2/text", "--clear", "description", "--json"]);
    expect(result.exitCode, 1);
    expect(jsonError(result)["code"], "invalid_thing");
    expect(firestore.commits, isEmpty);
  });

  test("a Thing deleted after the command read it fails with thing_not_found and writes nothing", () async {
    firestore.beforeCommit = () => firestore.documents.remove("groups/g1/things/t1");
    final CliRun result = await run(<String>["edit", "g1/t1", "--description", "x", "--json"]);
    expect(jsonError(result)["code"], "thing_not_found");
    expect(firestore.documents.containsKey("groups/g1/things/t1"), isFalse);
  });

  final Map<String, List<String>> usageErrors = <String, List<String>>{
    "no field to change": <String>["g1/t1"],
    "a field that is set and cleared": <String>["g1/t1", "--description", "x", "--clear", "description"],
    "a field that cannot be cleared": <String>["g1/t1", "--clear", "name"],
    "a duration, which the app cannot clear": <String>["g1/t1", "--clear", "duration-min"],
    "a minimum above the stored maximum": <String>["g1/t1", "--duration-min", "15"],
    "a finish before the stored start": <String>["g1/t2", "--finish", "2026-01-15T00:00:00Z"],
    "a number as importance": <String>["g1/t1", "--importance", "1"],
    "no Thing": <String>["--description", "x"],
  };
  for (final MapEntry<String, List<String>> entry in usageErrors.entries) {
    test("refuses ${entry.key} as a usage error, without a write", () async {
      final CliRun result = await run(<String>["edit", ...entry.value, "--json"]);
      expect(result.exitCode, 64, reason: result.err);
      expect(firestore.commits, isEmpty);
    });
  }
}
