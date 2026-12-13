import "dart:convert";

import "package:test/test.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_core/things_core.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

const String outPath = "/srv/dashboard/things.json";

/// A lookup walks the whole library, so a command must not build one per Thing that it shows (issue #110).
/// The output of a command cannot show how many lookups it built, so these tests read [ThingLookup.buildCount].
void main() {
  late FakeFirestore firestore;
  late MemoryFileSystem fileSystem;

  void removeThings() {
    firestore.documents.removeWhere(
      (String path, Map<String, Object?> _) => path.startsWith("groups/g1/things/") || path.startsWith("groups/g2/things/"),
    );
  }

  /// Replaces the Things of the person with a chain in `g1`: `c000`, and each next Thing waits for the Thing before it.
  void seedChain(int size) {
    removeThings();
    for (int i = 0; i < size; i++) {
      final String id = "c${i.toString().padLeft(3, "0")}";
      firestore.documents["groups/g1/things/$id"] = <String, Object?>{
        "creationId": "creation-$id",
        "name": "Step $id",
        "documentType": "Thing",
        if (i > 0)
          "dependencies": <Object?>[
            <String, Object?>{"thingId": "c${(i - 1).toString().padLeft(3, "0")}", "groupId": "g1", "dependantThingId": id, "completionCriteria": 1},
          ],
      };
    }
  }

  void seedThing(String groupId, String id, {bool finished = false, (String, String)? waitsFor}) {
    firestore.documents["groups/$groupId/things/$id"] = <String, Object?>{
      "creationId": "creation-$groupId-$id",
      "name": "Thing $groupId/$id",
      "documentType": "Thing",
      if (finished) "completionDates": <Object?>["2025-12-30T10:00:00.000Z"],
      if (waitsFor != null)
        "dependencies": <Object?>[
          <String, Object?>{"thingId": waitsFor.$2, "groupId": waitsFor.$1, "dependantThingId": id, "completionCriteria": 1},
        ],
    };
  }

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
    fileSystem = loggedInFileSystem();
  });

  Future<Map<String, Object?>> runJson(List<String> args) async {
    ThingLookup.buildCount = 0;
    final CliRun result = await runThings(args, server: firestore.server, fileSystem: fileSystem, clock: FakeClock(libraryNow));
    expect(result.exitCode, 0, reason: result.err);
    return jsonDecode(result.out) as Map<String, Object?>;
  }

  for (final int size in <int>[20, 200]) {
    group("a chain of $size Things", () {
      setUp(() => seedChain(size));

      test("list builds one lookup, and only the first Thing is ready", () async {
        final Map<String, Object?> out = await runJson(<String>["list", "--json"]);

        expect(ThingLookup.buildCount, 1);
        final List<Map<String, Object?>> things = (out["things"]! as List<Object?>).cast<Map<String, Object?>>();
        expect(things.map((Map<String, Object?> thing) => thing["id"]).toList(), <String>[
          for (int i = 0; i < size; i++) "c${i.toString().padLeft(3, "0")}",
        ]);
        expect(things.first["blockReason"], isNull);
        expect(things.first["dependencies"], isEmpty);
        expect(things.skip(1).map((Map<String, Object?> thing) => thing["blockReason"]).toSet(), <String>{"dependency"});
        expect(things[1]["dependencies"], <Object?>[
          <String, Object?>{"thingId": "c000", "groupId": "g1", "name": "Step c000", "completionCriteria": "temporallyFinished", "completed": false},
        ]);
      });

      test("list of the blocked Things builds one lookup", () async {
        final Map<String, Object?> out = await runJson(<String>["list", "--state", "blocked", "--json"]);

        expect(ThingLookup.buildCount, 1);
        expect(out["things"], hasLength(size - 1));
      });

      test("list builds one lookup for the text output", () async {
        ThingLookup.buildCount = 0;
        final CliRun result = await runThings(<String>["list"], server: firestore.server, fileSystem: fileSystem, clock: FakeClock(libraryNow));

        expect(result.exitCode, 0, reason: result.err);
        expect(ThingLookup.buildCount, 1);
        expect(result.out, contains("ready  Step c000"));
        expect("blocked  Step ".allMatches(result.out), hasLength(size - 1));
      });

      test("next picks the first Thing and builds one lookup", () async {
        final Map<String, Object?> out = await runJson(<String>["next", "--json"]);

        expect(ThingLookup.buildCount, 1);
        final Map<String, Object?> thing = out["thing"]! as Map<String, Object?>;
        expect(thing["id"], "c000");
        expect(thing["blockReason"], isNull);
      });

      test("snapshot builds one lookup for the pick and for all the Things that it shows", () async {
        await runJson(<String>["snapshot", "--out", outPath, "--json"]);

        expect(ThingLookup.buildCount, 1);
        final Map<String, Object?> file = jsonDecode(fileSystem.files[outPath]!) as Map<String, Object?>;
        expect((file["nextThing"]! as Map<String, Object?>)["id"], "c000");
        expect(file["readyThingCount"], 1);
        expect((file["readyThings"]! as List<Object?>).cast<Map<String, Object?>>().single["id"], "c000");
      });
    });
  }

  test("next builds one lookup when nothing is available, for the pick and for the Things that an unmet Need holds back", () async {
    seedChain(20);
    firestore.documents["groups/g1/things/c000"]!["needs"] = <Object?>["n1"];

    final Map<String, Object?> out = await runJson(<String>["next", "--json"]);

    expect(ThingLookup.buildCount, 1);
    expect(out["thing"], isNull);
    expect(out["reason"], "nothingAvailable");
    expect(out["heldBackByUnmetNeeds"], 1);
  });

  test("next builds one lookup when the Thing that it picks waits for a finished Thing", () async {
    removeThings();
    seedThing("g1", "done", finished: true);
    seedThing("g1", "pick", waitsFor: ("g1", "done"));

    final Map<String, Object?> out = await runJson(<String>["next", "--json"]);

    expect(ThingLookup.buildCount, 1);
    final Map<String, Object?> thing = out["thing"]! as Map<String, Object?>;
    expect(thing["id"], "pick");
    expect(thing["dependencies"], <Object?>[
      <String, Object?>{"thingId": "done", "groupId": "g1", "name": "Thing g1/done", "completionCriteria": "temporallyFinished", "completed": true},
    ]);
  });

  test("list builds one lookup for a missing Thing and for one id in two groups, and reads each dependency in its own group", () async {
    removeThings();
    seedThing("g1", "x", finished: true);
    seedThing("g2", "x");
    seedThing("g1", "waitsForHome", waitsFor: ("g1", "x"));
    seedThing("g1", "waitsForWork", waitsFor: ("g2", "x"));
    seedThing("g1", "waitsForMissing", waitsFor: ("g1", "missing"));

    final Map<String, Object?> out = await runJson(<String>["list", "--json"]);

    expect(ThingLookup.buildCount, 1);
    final Map<String, Map<String, Object?>> things = <String, Map<String, Object?>>{
      for (final Map<String, Object?> thing in (out["things"]! as List<Object?>).cast<Map<String, Object?>>())
        "${thing["groupId"]}/${thing["id"]}": thing,
    };
    expect(things.keys.toSet(), <String>{"g1/x", "g2/x", "g1/waitsForHome", "g1/waitsForWork", "g1/waitsForMissing"});
    expect(
      <String, Object?>{for (final MapEntry<String, Map<String, Object?>> entry in things.entries) entry.key: entry.value["blockReason"]},
      // A finished Thing is blocked by its own completion, not by a dependency.
      <String, Object?>{"g1/x": "completion", "g2/x": null, "g1/waitsForHome": null, "g1/waitsForWork": "dependency", "g1/waitsForMissing": null},
    );
    expect(things["g1/waitsForHome"]!["dependencies"], <Object?>[
      <String, Object?>{"thingId": "x", "groupId": "g1", "name": "Thing g1/x", "completionCriteria": "temporallyFinished", "completed": true},
    ]);
    expect(things["g1/waitsForWork"]!["dependencies"], <Object?>[
      <String, Object?>{"thingId": "x", "groupId": "g2", "name": "Thing g2/x", "completionCriteria": "temporallyFinished", "completed": false},
    ]);
    // The core counts a Thing that nobody can read as completed, so the dependant is ready.
    expect(things["g1/waitsForMissing"]!["dependencies"], <Object?>[
      <String, Object?>{"thingId": "missing", "groupId": "g1", "name": null, "completionCriteria": "temporallyFinished", "completed": true},
    ]);
  });

  test("the Things of a library refuse a change, so its lookup cannot go stale", () {
    final ThingFS thing = ThingFS(id: "t1", groupId: "g1", name: "Thing");
    final Set<ThingFS> loaded = <ThingFS>{thing};
    final ThingsLibrary library = ThingsLibrary(
      user: UserFS(id: "u1"),
      userExists: true,
      groups: <GroupFS>[],
      things: loaded,
    );

    expect(() => library.things.add(ThingFS(id: "t2", groupId: "g1", name: "Other")), throwsUnsupportedError);
    expect(() => library.things.remove(thing), throwsUnsupportedError);
    // The library keeps its own copy, so a change of the set that the caller passed does not reach it.
    loaded.add(ThingFS(id: "t3", groupId: "g1", name: "Late"));
    expect(library.things, <ThingFS>{thing});
    expect(library.lookup.isBuiltFrom(library.things), isTrue);
  });
}
