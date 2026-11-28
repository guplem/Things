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

  List<String> writeSummary() => firestore.commits.single.map((FakeWrite w) => "${w.kind} ${w.path}").toList();

  test("creates the Thing in the target group with a new id and deletes the original, in one commit", () async {
    final Map<String, Object?> original = Map<String, Object?>.of(firestore.documents["groups/g1/things/t1"]!);
    final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);

    expect(result.exitCode, 0, reason: result.err);
    expect(writeSummary(), <String>["create groups/g2/things/new-doc-1", "delete groups/g1/things/t1"]);
    expect(firestore.commits.single.last.mustExist, isTrue);
    // The same stored Thing, with a new creationId and the Need of the target group that has the same name.
    expect(firestore.documents["groups/g2/things/new-doc-1"], <String, Object?>{
      ...firestore.documents["groups/g2/things/new-doc-1"]!,
      "name": original["name"],
      "description": original["description"],
      "importance": original["importance"],
      "durationMin": original["durationMin"],
      "creationId": "creation-id-1",
      "needs": <Object?>["n1"],
    });
    expect(firestore.documents.containsKey("groups/g1/things/t1"), isFalse);
    final Map<String, Object?> out = jsonOut(result);
    expect((out["thing"]! as Map<String, Object?>)["groupId"], "g2");
    expect((out["thing"]! as Map<String, Object?>)["id"], "new-doc-1");
    expect(out["previous"], "g1/t1");
  });

  test("adds a Need that the target group lacks, as the app does, and gives the Thing its new id", () async {
    firestore.documents["groups/g2"]!["needs"] = <Object?>[];
    await run(<String>["move", "g1/t1", "--to", "g2", "--json"]);

    final FakeWrite groupWrite = firestore.commits.single.first;
    expect(groupWrite.path, "groups/g2");
    expect(groupWrite.mask, <String>["needs"]);
    final List<Object?> needs = groupWrite.fields["needs"]! as List<Object?>;
    final Map<String, Object?> created = needs.single! as Map<String, Object?>;
    expect(created["name"], "Car");
    expect(created["id"], isNot("n1"));
    expect(firestore.documents["groups/g2/things/new-doc-1"]!["needs"], <Object?>[created["id"]]);
  });

  test("points the dependants to the new place, and gives the moved Thing's own dependencies its new id", () async {
    firestore.documents["groups/g1/things/dep"] = <String, Object?>{
      "name": "After watering",
      "documentType": "Thing",
      "dependencies": <Object?>[
        <String, Object?>{"thingId": "t1", "groupId": "g1", "completionCriteria": 0, "dependantThingId": "dep"},
      ],
    };
    firestore.documents["groups/g1/things/t1"]!["dependencies"] = <Object?>[
      <String, Object?>{"thingId": "t3", "groupId": "g1", "completionCriteria": 0, "dependantThingId": "t1"},
    ];

    await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);

    expect(writeSummary(), <String>["create groups/g2/things/new-doc-1", "update groups/g1/things/dep", "delete groups/g1/things/t1"]);
    final FakeWrite dependantWrite = firestore.commits.single[1];
    expect(dependantWrite.mask, <String>["dependencies", "updateDate"]);
    expect(dependantWrite.fields, <String, Object?>{
      "dependencies": <Object?>[
        <String, Object?>{"thingId": "new-doc-1", "groupId": "g2", "completionCriteria": 0, "dependantThingId": "dep"},
      ],
      "updateDate": nowStored,
    });
    final Map<String, Object?> moved = firestore.documents["groups/g2/things/new-doc-1"]!;
    expect((moved["dependencies"]! as List<Object?>).single, containsPair("dependantThingId", "new-doc-1"));
    expect(moved["updateDate"], nowStored);
  });

  test("makes the moved Thing the active Thing when the original was active", () async {
    final CliRun result = await run(<String>["move", "g2/t5", "--to", "Home", "--json"]);

    expect(writeSummary(), <String>["create groups/g1/things/new-doc-1", "update users/$fakeUid", "delete groups/g2/things/t5"]);
    expect(firestore.commits.single[1].fields, <String, Object?>{
      "activeThing": "new-doc-1",
      "activeThingGroup": "g1",
      "activeThingSetDate": nowStored,
    });
    expect(jsonOut(result)["activeThingMoved"], isTrue);
  });

  test("a Thing deleted after the command read it fails with not_found and writes nothing", () async {
    firestore.beforeCommit = () => firestore.documents.remove("groups/g1/things/t1");
    final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);
    expect(jsonError(result)["code"], "not_found");
    expect(firestore.commits, isEmpty);
    expect(firestore.documents.containsKey("groups/g2/things/new-doc-1"), isFalse);
  });

  test("fails with group_not_found for a group that is not the person's", () async {
    expect(jsonError(await run(<String>["move", "g1/t1", "--to", "g3", "--json"]))["code"], "group_not_found");
    expect(firestore.commits, isEmpty);
  });

  test("--to accepts only the id or the exact name, never a loose name, because the move deletes the original", () async {
    final CliRun result = await run(<String>["move", "g1/t1", "--to", "WORK", "--json"]);
    expect(jsonError(result)["code"], "group_not_found");
    expect(jsonError(result)["message"], contains("g2"));
    expect(firestore.commits, isEmpty);
  });

  test("refuses a move without --to, or to the same group, as a usage error", () async {
    expect((await run(<String>["move", "g1/t1", "--json"])).exitCode, 64);
    expect((await run(<String>["move", "g1/t1", "--to", "Home", "--json"])).exitCode, 64);
    expect(firestore.commits, isEmpty);
  });

  group("lost updates and errors", () {
    test("rewrites the group's Needs, the dependants and deletes the original only if they are unchanged since the load", () async {
      firestore.documents["groups/g2"]!["needs"] = <Object?>[];
      firestore.documents["groups/g1/things/dep"] = <String, Object?>{
        "name": "After watering",
        "documentType": "Thing",
        "dependencies": <Object?>[
          <String, Object?>{"thingId": "t1", "groupId": "g1", "completionCriteria": 0, "dependantThingId": "dep"},
        ],
      };
      final Map<String, String> loaded = <String, String>{
        for (final String path in <String>["groups/g2", "groups/g1/things/dep", "groups/g1/things/t1"]) path: firestore.updateTimeOf(path),
      };

      await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);

      final Map<String, String?> preconditions = <String, String?>{for (final FakeWrite w in firestore.commits.single) w.path: w.updateTime};
      expect(preconditions["groups/g2"], loaded["groups/g2"]);
      expect(preconditions["groups/g1/things/dep"], loaded["groups/g1/things/dep"]);
      expect(preconditions["groups/g1/things/t1"], loaded["groups/g1/things/t1"]);
    });

    test("a group changed by someone else in between fails with concurrent_change, asks to retry, and writes nothing", () async {
      firestore.documents["groups/g2"]!["needs"] = <Object?>[];
      firestore.beforeCommit = () => firestore.touch("groups/g2");
      final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);

      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "concurrent_change");
      expect(jsonError(result)["message"], contains("again"));
      expect(firestore.commits, isEmpty);
    });

    test("a missing document gives not_found with a message that does not guess which one", () async {
      firestore.beforeCommit = () => firestore.documents.remove("groups/g1/things/t1");
      final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);
      expect(jsonError(result)["code"], "not_found");
      expect(jsonError(result)["message"], isNot(contains("The Thing no longer exists")));
    });

    test("an id that is already taken gives already_exists and writes nothing", () async {
      firestore.beforeCommit = () => firestore.documents["groups/g2/things/new-doc-1"] = <String, Object?>{"documentType": "Thing"};
      final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);
      expect(jsonError(result)["code"], "already_exists");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a move that needs more writes than one commit allows, before any write", () async {
      for (int i = 0; i < 500; i++) {
        firestore.documents["groups/g1/things/dep$i"] = <String, Object?>{
          "name": "Dependant $i",
          "documentType": "Thing",
          "dependencies": <Object?>[
            <String, Object?>{"thingId": "t1", "groupId": "g1", "completionCriteria": 0, "dependantThingId": "dep$i"},
          ],
        };
      }
      final CliRun result = await run(<String>["move", "g1/t1", "--to", "Work", "--json"]);
      expect(jsonError(result)["code"], "too_many_writes");
      expect(firestore.commits, isEmpty);
    });
  });
}
