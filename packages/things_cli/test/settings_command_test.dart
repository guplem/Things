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

  FakeWrite onlyWrite() => firestore.commits.single.single;

  test("without options it shows the settings that the pick of the next Thing reads, and writes nothing", () async {
    final CliRun result = await run(<String>["settings", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    expect(firestore.commits, isEmpty);
    expect(jsonOut(result)["settings"], <String, Object?>{
      "session": <String, Object?>{"start": "2026-01-01T11:50:00.000Z", "durationMinutes": 60, "remainingMinutes": 50},
      "avoidedGroups": <Object?>[],
      "groupAvoidance": "deprioritize",
      "unmetNeeds": <Object?>[
        <String, Object?>{
          "groupId": "g1",
          "groupName": "Home",
          "needs": <Object?>[
            <String, Object?>{"id": "n1", "name": "Car"},
          ],
        },
      ],
      "minimumImportance": "negligible",
      "startSessionWithShortTask": true,
    });
  });

  test("--session starts a session of that length now, like the app's session duration", () async {
    final CliRun result = await run(<String>["settings", "--session", "90", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    final FakeWrite write = onlyWrite();
    expect(write.path, "users/$fakeUid");
    expect(write.mustExist, isTrue);
    expect(write.fields, <String, Object?>{"sessionDuration": 90 * minuteMicroseconds, "sessionStart": nowStored});
    expect((jsonOut(result)["settings"]! as Map<String, Object?>)["session"], <String, Object?>{
      "start": nowStored,
      "durationMinutes": 90,
      "remainingMinutes": 90,
    });
    expect(jsonOut(result)["changedFields"], <Object?>["sessionDuration", "sessionStart"]);
  });

  test("--avoid-group and --prefer-group change the avoided groups, with a precondition on the loaded copy", () async {
    firestore.documents["users/$fakeUid"]!["avoidedGroups"] = <Object?>["g2"];
    final String loaded = firestore.updateTimeOf("users/$fakeUid");
    final CliRun result = await run(<String>[
      "settings",
      "--avoid-group",
      "Home",
      "--prefer-group",
      "Work",
      "--avoidance",
      "completely-avoid",
      "--json",
    ]);
    expect(result.exitCode, 0, reason: result.err);
    expect(onlyWrite().fields, <String, Object?>{
      "avoidedGroups": <Object?>["g1"],
      "groupAvoidanceType": 2,
    });
    expect(onlyWrite().updateTime, loaded);
  });

  test("--unmet-need and --met-need change the unmet Needs of one group, like the app's needs covered", () async {
    firestore.documents["groups/g2"]!["needs"] = <Object?>[
      <String, Object?>{"id": "n1", "name": "Car"},
      <String, Object?>{"id": "n2", "name": "Laptop"},
    ];
    final String loaded = firestore.updateTimeOf("users/$fakeUid");
    final CliRun result = await run(<String>["settings", "--group", "Work", "--unmet-need", "Laptop", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    expect(onlyWrite().updateTime, loaded);
    expect(onlyWrite().fields, <String, Object?>{
      "unmetGroupNeeds": <String, Object?>{
        "g1": <Object?>["n1"],
        "g2": <Object?>["n2"],
      },
    });

    firestore.commits.clear();
    final String reloaded = firestore.updateTimeOf("users/$fakeUid");
    await run(<String>["settings", "--group", "g1", "--met-need", "Car", "--json"]);
    expect(onlyWrite().updateTime, reloaded);
    // A group without unmet Needs leaves the map, like the app.
    expect(onlyWrite().fields, <String, Object?>{
      "unmetGroupNeeds": <String, Object?>{
        "g2": <Object?>["n2"],
      },
    });
  });

  test("--clear-unmet-needs marks every Need as met, like the app's session start", () async {
    final String loaded = firestore.updateTimeOf("users/$fakeUid");
    await run(<String>["settings", "--clear-unmet-needs", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{"unmetGroupNeeds": <String, Object?>{}});
    expect(onlyWrite().updateTime, loaded);
  });

  test("--prefer-group fails for an unknown group, and removes a stored id whose group is gone", () async {
    expect(jsonError(await run(<String>["settings", "--prefer-group", "Wrok", "--json"]))["code"], "group_not_found");
    expect(firestore.commits, isEmpty);

    firestore.documents["users/$fakeUid"]!["avoidedGroups"] = <Object?>["left-group", "g2"];
    final CliRun result = await run(<String>["settings", "--prefer-group", "left-group", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    expect(onlyWrite().fields, <String, Object?>{
      "avoidedGroups": <Object?>["g2"],
    });
  });

  test("--minimum-importance and --no-start-with-short-task write one field each", () async {
    await run(<String>["settings", "--minimum-importance", "desirable", "--no-start-with-short-task", "--json"]);
    expect(onlyWrite().fields, <String, Object?>{"minimumImportanceRequired": 1 / 3, "startSessionWithShortTask": false});
  });

  test("a value equal to the stored one writes nothing", () async {
    final CliRun result = await run(<String>["settings", "--avoidance", "deprioritize", "--start-with-short-task", "--json"]);
    expect(result.exitCode, 0, reason: result.err);
    expect(firestore.commits, isEmpty);
    expect(jsonOut(result)["changedFields"], isEmpty);
  });

  test("refuses bad values and wrong combinations with usage, and a Need without --group", () async {
    for (final List<String> args in <List<String>>[
      <String>["--session", "-5"],
      <String>["--unmet-need", "Car"],
      <String>["--avoid-group", "Home", "--prefer-group", "Home"],
      <String>["--group", "Home"],
    ]) {
      final CliRun result = await run(<String>["settings", ...args, "--json"]);
      expect(jsonError(result)["code"], "usage", reason: args.join(" "));
    }
    expect(jsonError(await run(<String>["settings", "--group", "Home", "--unmet-need", "Boat", "--json"]))["code"], "need_not_found");
    expect(firestore.commits, isEmpty);
  });

  test("fails with user_not_found before the app has created the user document", () async {
    firestore.documents.remove("users/$fakeUid");
    expect(jsonError(await run(<String>["settings", "--session", "30", "--json"]))["code"], "user_not_found");
  });

  group("next --session-start", () {
    setUp(() {
      Map<String, Object?> task(String name, int minutes) => <String, Object?>{
        "name": name,
        "documentType": "Thing",
        "importance": 1,
        "durationMin": minutes * minuteMicroseconds,
        "durationMax": minutes * minuteMicroseconds,
      };
      firestore.documents["groups/g2/things/long"] = task("Long", 30);
      firestore.documents["groups/g2/things/short"] = task("Short", 5);
    });

    String picked(CliRun result) => ((jsonOut(result)["thing"]! as Map<String, Object?>)["id"]! as String);

    test("prefers a short Thing when the person's setting asks for it, like the app's first pick of a session", () async {
      expect(picked(await run(<String>["next", "--groups", "Work", "--json"])), "long");
      expect(picked(await run(<String>["next", "--groups", "Work", "--session-start", "--json"])), "short");
    });

    test("ignores --session-start when the setting is off", () async {
      firestore.documents["users/$fakeUid"]!["startSessionWithShortTask"] = false;
      expect(picked(await run(<String>["next", "--groups", "Work", "--session-start", "--json"])), "long");
    });
  });
}
