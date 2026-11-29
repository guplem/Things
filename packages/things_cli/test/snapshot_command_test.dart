import "dart:convert";

import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

const String outPath = "/srv/dashboard/things.json";

void main() {
  late FakeFirestore firestore;
  late MemoryFileSystem fileSystem;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
    fileSystem = loggedInFileSystem();
  });

  Future<CliRun> run(List<String> args) => runThings(args, server: firestore.server, fileSystem: fileSystem, clock: FakeClock(libraryNow));

  Map<String, Object?> snapshot() => jsonDecode(fileSystem.files[outPath]!) as Map<String, Object?>;

  List<String> refs(Object? things) =>
      (things! as List<Object?>).cast<Map<String, Object?>>().map((Map<String, Object?> t) => "${t["groupId"]}/${t["id"]}").toList();

  test("writes one versioned JSON file with the active Thing, the next Thing, the groups, and the Things ready to do", () async {
    final CliRun result = await run(<String>["snapshot", "--out", outPath, "--json"]);

    expect(result.exitCode, 0, reason: result.err);
    final Map<String, Object?> file = snapshot();
    expect(file.keys, <String>[
      "version",
      "generatedAt",
      "timeZone",
      "utcOffsetMinutes",
      "instanceUrl",
      "availableMinutes",
      "activeThing",
      "activeThingSince",
      "nextThing",
      "nextThingReason",
      "nextAvailableAt",
      "groups",
      "readyThingCount",
      "readyThingsTruncated",
      "readyThings",
    ]);
    expect(file["version"], 1);
    expect(file["generatedAt"], "2026-01-01T12:00:00.000Z");
    expect(file["timeZone"], "UTC");
    expect(file["utcOffsetMinutes"], 0);
    expect(file["instanceUrl"], "https://things.example.com");
    expect(file["availableMinutes"], 50);
    expect((file["activeThing"]! as Map<String, Object?>)["id"], "t5");
    expect(file["activeThingSince"], "2026-01-01T11:00:00.000Z");
    // Like the app's pick, not t1: the seeded user marks t1's Need as unmet (issue #73).
    expect((file["nextThing"]! as Map<String, Object?>)["id"], "t5");
    expect(file["nextThingReason"], isNull);
    expect(file["groups"], <Object?>[
      <String, Object?>{"id": "g1", "name": "Home", "url": "https://things.example.com/#/group/g1", "readyThingCount": 2},
      <String, Object?>{"id": "g2", "name": "Work", "url": "https://things.example.com/#/group/g2", "readyThingCount": 2},
    ]);
    expect(file["readyThingCount"], 4);
    expect(file["readyThingsTruncated"], isFalse);
    expect(refs(file["readyThings"]), <String>["g1/dup", "g1/t1", "g2/dup", "g2/t5"]);
    expect(jsonOut(result), <String, Object?>{"path": outPath, "version": 1, "readyThingCount": 4, "readyThingsWritten": 4});
    expect(firestore.writes, isEmpty);
  });

  test("describes each Thing exactly like `things list --state ready`", () async {
    await run(<String>["snapshot", "--out", outPath]);
    final CliRun list = await run(<String>["list", "--state", "ready", "--json"]);
    expect(snapshot()["readyThings"], jsonOut(list)["things"]);
  });

  test("--limit bounds the Things ready to do, and says that it did", () async {
    await run(<String>["snapshot", "--out", outPath, "--limit", "3"]);
    expect(refs(snapshot()["readyThings"]), <String>["g1/dup", "g1/t1", "g2/dup"]);
    expect(snapshot()["readyThingCount"], 4);
    expect(snapshot()["readyThingsTruncated"], isTrue);
  });

  test("contains no secret", () async {
    await run(<String>["snapshot", "--out", outPath]);
    for (final String secret in <String>["refresh-secret", "id-secret", "web-api-key", "me@example.com"]) {
      expect(fileSystem.files[outPath], isNot(contains(secret)));
    }
  });

  test("writes the file atomically, readable by a web server (not owner-only)", () async {
    await run(<String>["snapshot", "--out", outPath]);
    expect(fileSystem.publicPaths, contains(outPath));
    expect(fileSystem.privatePaths, isNot(contains(outPath)));
  });

  test("keeps the next Thing empty with its reason when the session has no time left", () async {
    firestore.documents["users/$fakeUid"]!["sessionDuration"] = null;
    await run(<String>["snapshot", "--out", outPath]);
    expect(snapshot()["nextThing"], isNull);
    expect(snapshot()["nextThingReason"], "noAvailableTime");
    expect(snapshot()["availableMinutes"], 0);
  });

  test("needs --out, and a --limit of 0 or more", () async {
    expect(jsonError(await run(<String>["snapshot", "--json"]))["code"], "usage");
    expect(jsonError(await run(<String>["snapshot", "--out", outPath, "--limit", "-1", "--json"]))["code"], "usage");
    expect(fileSystem.files.containsKey(outPath), isFalse);
  });

  group("--out -", () {
    test("prints exactly the content of the file on stdout and writes no file", () async {
      final CliRun toFile = await run(<String>["snapshot", "--out", outPath]);
      expect(toFile.exitCode, 0, reason: toFile.err);
      final String fileContent = fileSystem.files[outPath]!;
      fileSystem.files.remove(outPath);
      final int filesBefore = fileSystem.files.length;

      for (final List<String> args in <List<String>>[
        <String>["snapshot", "--out", "-"],
        <String>["snapshot", "--out", "-", "--json"],
      ]) {
        final CliRun result = await run(args);
        expect(result.exitCode, 0, reason: result.err);
        expect(result.out.trimRight(), fileContent, reason: args.join(" "));
        expect(fileSystem.files.length, filesBefore);
        expect(fileSystem.files.containsKey("-"), isFalse);
      }
    });
  });
}
