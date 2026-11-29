import "dart:convert";

import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

const String nowStored = "2026-01-01T12:00:00.000Z";

/// A dependency as the app stores it: the app's editor chooses "temporarily finished" (1) by default.
Map<String, Object?> stored(String thingId, String groupId, String dependantThingId, {int criteria = 1}) => <String, Object?>{
  "thingId": thingId,
  "groupId": groupId,
  "dependantThingId": dependantThingId,
  "completionCriteria": criteria,
};

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args) => runThings(args, server: firestore.server, fileSystem: loggedInFileSystem(), clock: FakeClock(libraryNow));

  Map<String, Object?> thingOf(CliRun result) => jsonOut(result)["thing"]! as Map<String, Object?>;

  group("add --depends-on", () {
    test("stores each dependency like the app's editor, with the new Thing's own id as dependantThingId", () async {
      final CliRun result = await run(<String>[
        "add",
        "--group",
        "Home",
        "--name",
        "Step 2",
        "--depends-on",
        "g1/t1",
        "--depends-on",
        "g2/t5",
        "--json",
      ]);

      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.documents["groups/g1/things/new-doc-1"]!["dependencies"], <Object?>[
        stored("t1", "g1", "new-doc-1"),
        stored("t5", "g2", "new-doc-1"),
      ]);
      expect(thingOf(result)["id"], "new-doc-1");
      expect(thingOf(result)["blockReason"], "dependency");
      expect(thingOf(result)["dependencies"], <Object?>[
        <String, Object?>{
          "thingId": "t1",
          "groupId": "g1",
          "name": "Water the plants",
          "completionCriteria": "temporallyFinished",
          "completed": false,
        },
        <String, Object?>{
          "thingId": "t5",
          "groupId": "g2",
          "name": "Write the report",
          "completionCriteria": "temporallyFinished",
          "completed": false,
        },
      ]);
    });

    test("fails with thing_not_found for a Thing that the person cannot open, and writes nothing", () async {
      expect(
        jsonError(await run(<String>["add", "--group", "Home", "--name", "Step", "--depends-on", "g3/t9", "--json"]))["code"],
        "thing_not_found",
      );
      expect(firestore.creates, isEmpty);
    });
  });

  test("add never overwrites an existing document: a taken id fails with already_exists", () async {
    firestore.documents["groups/g1/things/new-doc-1"] = <String, Object?>{"name": "Already here", "documentType": "Thing"};
    final CliRun result = await run(<String>["add", "--group", "Home", "--name", "Step", "--json"]);
    expect(jsonError(result)["code"], "already_exists");
    expect(firestore.documents["groups/g1/things/new-doc-1"]!["name"], "Already here");
  });

  group("edit", () {
    test("--depends-on adds a dependency, keeps the others, and writes dependencies and updateDate only if unchanged since the load", () async {
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t3", "g1", "t1")];
      final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
      final CliRun result = await run(<String>["edit", "g1/t1", "--depends-on", "g2/t5", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      final FakeWrite write = firestore.commits.single.single;
      expect(write.mask, <String>["dependencies", "updateDate"]);
      expect(write.fields, <String, Object?>{
        "dependencies": <Object?>[stored("t3", "g1", "t1"), stored("t5", "g2", "t1")],
        "updateDate": nowStored,
      });
      expect(write.updateTime, loaded);
      expect(jsonOut(result)["changedFields"], <Object?>["dependencies"]);
    });

    test("--depends-on a Thing that is already a dependency changes nothing", () async {
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t5", "g2", "t1", criteria: 0)];
      final CliRun result = await run(<String>["edit", "g1/t1", "--depends-on", "g2/t5", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.commits, isEmpty);
      expect(jsonOut(result)["changedFields"], isEmpty);
    });

    test("--remove-dependency removes it, also when the other Thing no longer exists", () async {
      firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t5", "g2", "t1"), stored("gone", "g9", "t1")];
      await run(<String>["edit", "g1/t1", "--remove-dependency", "g9/gone", "--remove-dependency", "t5", "--json"]);
      expect(firestore.commits.single.single.fields["dependencies"], isEmpty);
    });

    test("--remove-dependency of a Thing that is not a dependency fails with dependency_not_found", () async {
      expect(jsonError(await run(<String>["edit", "g1/t1", "--remove-dependency", "g2/t5", "--json"]))["code"], "dependency_not_found");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a dependency on the Thing itself with dependency_cycle", () async {
      final CliRun result = await run(<String>["edit", "g1/t1", "--depends-on", "g1/t1", "--json"]);
      expect(jsonError(result)["code"], "dependency_cycle");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a cycle, with the core's own check, and writes nothing", () async {
      firestore.documents["groups/g2/things/t5"]!["dependencies"] = <Object?>[stored("t1", "g1", "t5")];
      final CliRun result = await run(<String>["edit", "g1/t1", "--depends-on", "g2/t5", "--json"]);
      expect(jsonError(result)["code"], "dependency_cycle");
      expect(firestore.commits, isEmpty);
    });

    test("a Thing changed by someone else in between fails with concurrent_change", () async {
      firestore.beforeCommit = () => firestore.touch("groups/g1/things/t1");
      expect(jsonError(await run(<String>["edit", "g1/t1", "--depends-on", "g2/t5", "--json"]))["code"], "concurrent_change");
    });

    test("refuses to add and remove the same dependency", () async {
      expect((await run(<String>["edit", "g1/t1", "--depends-on", "g2/t5", "--remove-dependency", "g2/t5", "--json"])).exitCode, 64);
    });
  });

  group("Needs", () {
    test("add --need sets the Needs of the group by id or exact name", () async {
      final CliRun result = await run(<String>["add", "--group", "Home", "--name", "Drive", "--need", "Car", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.documents["groups/g1/things/new-doc-1"]!["needs"], <Object?>["n1"]);
      expect(thingOf(result)["needs"], <Object?>[
        <String, Object?>{"id": "n1", "name": "Car"},
      ]);
    });

    test("--need that the group does not define fails with need_not_found", () async {
      expect(jsonError(await run(<String>["add", "--group", "Home", "--name", "Drive", "--need", "Boat", "--json"]))["code"], "need_not_found");
      expect(firestore.creates, isEmpty);
    });

    test("a Need name that two Needs of the group share fails with need_ambiguous and lists their ids", () async {
      firestore.documents["groups/g1"]!["needs"] = <Object?>[
        <String, Object?>{"id": "n1", "name": "Car"},
        <String, Object?>{"id": "n2", "name": "Car"},
      ];
      final CliRun result = await run(<String>["add", "--group", "Home", "--name", "Drive", "--need", "Car", "--json"]);
      expect(jsonError(result)["code"], "need_ambiguous");
      expect(jsonError(result)["message"], allOf(contains("n1"), contains("n2")));
      expect(firestore.creates, isEmpty);
    });

    test("--remove-need removes a Need id that the Thing holds but the group no longer defines", () async {
      firestore.documents["groups/g2/things/t5"]!["needs"] = <Object?>["old-need"];
      await run(<String>["edit", "g2/t5", "--remove-need", "old-need", "--json"]);
      expect(firestore.commits.single.single.fields["needs"], isEmpty);
    });

    test("--remove-need of a Need that the Thing does not have fails with need_not_found", () async {
      expect(jsonError(await run(<String>["edit", "g2/t5", "--remove-need", "Car", "--json"]))["code"], "need_not_found");
      expect(firestore.commits, isEmpty);
    });

    test("edit --need adds and --remove-need removes, with the precondition, like the app's needsChange", () async {
      final String loaded = firestore.updateTimeOf("groups/g2/things/t5");
      await run(<String>["edit", "g2/t5", "--need", "n1", "--json"]);
      final FakeWrite write = firestore.commits.single.single;
      expect(write.mask, <String>["needs", "updateDate"]);
      expect(write.fields, <String, Object?>{
        "needs": <Object?>["n1"],
        "updateDate": nowStored,
      });
      expect(write.updateTime, loaded);

      await run(<String>["edit", "g2/t5", "--remove-need", "Car", "--json"]);
      expect(firestore.documents["groups/g2/things/t5"]!["needs"], isEmpty);
    });
  });

  test("show and list give the dependencies, with their names and whether each one is completed", () async {
    firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[stored("t3", "g1", "t1"), stored("gone", "g9", "t1")];
    final Map<String, Object?> shown = thingOf(await run(<String>["show", "g1/t1", "--json"]));
    final List<Object?> listed = jsonOut(await run(<String>["list", "--json"]))["things"]! as List<Object?>;
    final Map<String, Object?> fromList = listed.cast<Map<String, Object?>>().firstWhere((Map<String, Object?> t) => t["id"] == "t1");

    for (final Map<String, Object?> thing in <Map<String, Object?>>[shown, fromList]) {
      expect(thing["dependencies"], <Object?>[
        <String, Object?>{"thingId": "t3", "groupId": "g1", "name": "Old task", "completionCriteria": "temporallyFinished", "completed": true},
        // The core counts a Thing that nobody can read as completed, so it never blocks.
        <String, Object?>{"thingId": "gone", "groupId": "g9", "name": null, "completionCriteria": "temporallyFinished", "completed": true},
      ]);
    }
  });

  test("next follows a chain of three steps: it proposes each step only after the one before it is done", () async {
    firestore.documents["groups/g4"] = <String, Object?>{
      "creationId": "",
      "name": "Matter",
      "members": <Object?>[fakeUid],
      "needs": <Object?>[],
      "documentType": "Group",
    };
    Map<String, Object?> step(String name, List<Object?> dependencies) => <String, Object?>{
      "creationId": "c-$name",
      "name": name,
      "documentType": "Thing",
      "dependencies": dependencies,
    };
    firestore.documents["groups/g4/things/s1"] = step("Step 1", <Object?>[]);
    firestore.documents["groups/g4/things/s2"] = step("Step 2", <Object?>[stored("s1", "g4", "s2")]);
    firestore.documents["groups/g4/things/s3"] = step("Step 3", <Object?>[stored("s2", "g4", "s3")]);

    Future<String?> next() async {
      final Object? thing = jsonOut(await run(<String>["next", "--groups", "g4", "--minutes", "60", "--json"]))["thing"];
      return thing == null ? null : (thing as Map<String, Object?>)["id"] as String?;
    }

    expect(await next(), "s1");
    await run(<String>["complete", "g4/s1", "--json"]);
    expect(await next(), "s2");
    await run(<String>["complete", "g4/s2", "--json"]);
    expect(await next(), "s3");
  });
}
