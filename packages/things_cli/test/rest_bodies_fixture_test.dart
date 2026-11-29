import "dart:convert";
import "dart:io";

import "package:http/http.dart" as http;
import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

/// Writes test/fixtures/rest_bodies.json: the exact REST request bodies that the group and allow-list commands send.
/// things/firestore_rules_test/write_shapes.test.js replays them against the Firestore emulator through its REST endpoint,
/// so the transforms, the preconditions and the query are proven against the real rules, not only against the fake.
/// The test fails when the file is stale; to refresh it, run `UPDATE_FIXTURES=1 dart test test/rest_bodies_fixture_test.dart`.
void main() {
  test("test/fixtures/rest_bodies.json matches what the commands send", () async {
    final Map<String, Object?> scenarios = <String, Object?>{};
    Map<String, Object?>? seed;

    Future<void> record(String name, List<String> args) async {
      final FakeFirestore firestore = FakeFirestore();
      seedLibrary(firestore);
      firestore.documents["users/ann/inviters/me@example.com"] = <String, Object?>{"email": "me@example.com", "ownerEmail": "ann@example.com"};
      firestore.documents["users/$fakeUid/inviters/old@example.com"] = <String, Object?>{"email": "old@example.com", "ownerEmail": "me@example.com"};
      // `group delete g2` updates a dependant in g1, in a legacy shape (no newer keys, the old key `priority`), and
      // prunes g2 from the user document with an array remove and the delete of one nested key.
      firestore.documents["groups/g1/things/legacy-dependant"] = <String, Object?>{
        "name": "Old dependant",
        "priority": 0.9,
        "dependencies": <Object?>[
          <String, Object?>{"thingId": "t5", "groupId": "g2", "completionCriteria": 0, "dependantThingId": "legacy-dependant"},
        ],
      };
      firestore.documents["users/$fakeUid"]!
        ..["avoidedGroups"] = <Object?>["g2"]
        ..["unmetGroupNeeds"] = <String, Object?>{
          "g1": <Object?>["n1"],
          "g2": <Object?>["n2"],
        };
      seed ??= <String, Object?>{
        for (final String path in firestore.documents.keys)
          // The groups, their Things (`group delete` deletes them) and the user document (`group delete` updates it).
          if (path.startsWith("groups/") || path == "users/$fakeUid" || path.contains("/inviters/")) path: firestore.documents[path],
      };
      final Map<String, String> updateTimes = <String, String>{
        for (final String path in firestore.documents.keys) firestore.updateTimeOf(path): path,
      };
      final CliRun result = await runThings(
        <String>[...args, "--json"],
        server: firestore.server,
        fileSystem: loggedInFileSystem(),
        clock: FakeClock(libraryNow),
      );
      expect(result.exitCode, 0, reason: "$name: ${result.err}");
      final List<Map<String, Object?>> requests = <Map<String, Object?>>[
        for (final http.Request request in firestore.requests)
          if (request.url.path.endsWith(":commit") || request.url.path.endsWith(":runQuery"))
            <String, Object?>{
              "endpoint": request.url.path.endsWith(":commit") ? "commit" : "runQuery",
              "body": _placeholders(jsonDecode(request.body), updateTimes),
            }
          // A POST to a collection creates one document (`things add`); the path and the chosen id go with it.
          else if (request.method == "POST")
            <String, Object?>{
              "endpoint": "create",
              "path": Uri.decodeComponent(request.url.path).split("/documents/").last,
              "documentId": request.url.queryParameters["documentId"],
              "body": _placeholders(jsonDecode(request.body), updateTimes),
            },
      ];
      scenarios[name] = requests;
    }

    await record("group create", <String>["group", "create", "--name", "Garden", "--description", "Outside"]);
    await record("group edit", <String>["group", "edit", "g2", "--name", "Office", "--description", ""]);
    await record("group delete", <String>["group", "delete", "g2", "--yes"]);
    await record("group leave", <String>["group", "leave", "g1", "--yes"]);
    await record("group remove-member", <String>["group", "remove-member", "g1", "--member", "other", "--yes"]);
    await record("group allowed-me", <String>["group", "allowed-me"]);
    await record("group add-member", <String>["group", "add-member", "g2", "--email", "ann@example.com"]);
    await record("group add-need", <String>["group", "add-need", "g1", "--name", "Tools"]);
    await record("group remove-need", <String>["group", "remove-need", "g1", "--need", "n1", "--yes"]);
    await record("allow-list add", <String>["allow-list", "add", "Friend@Example.com"]);
    await record("allow-list remove", <String>["allow-list", "remove", "old@example.com"]);
    await record("allow-list remove (already gone)", <String>["allow-list", "remove", "gone@example.com"]);
    await record("add --depends-on --need", <String>[
      "add",
      "--group",
      "g1",
      "--name",
      "Step 2",
      "--depends-on",
      "g1/t1",
      "--depends-on",
      "g2/t5",
      "--need",
      "Car",
    ]);
    await record("edit --depends-on --need", <String>["edit", "g2/t5", "--depends-on", "g1/t1", "--need", "n1"]);
    await record("edit --remove-dependency", <String>["edit", "g1/legacy-dependant", "--remove-dependency", "g2/t5"]);
    await record("add --schedule --repetitions --depends-on-fully", <String>[
      "add",
      "--group",
      "g1",
      "--name",
      "Gym",
      "--schedule",
      "mon-fri 18:00-20:30",
      "--repetitions",
      "3",
      "--repetitions-unit",
      "week",
      "--wait",
      "1",
      "--wait-unit",
      "day",
      "--depends-on-fully",
      "g1/t1",
    ]);
    await record("edit --schedule --repetitions-unit --dependency-rule", <String>[
      "edit",
      "g1/legacy-dependant",
      "--schedule",
      "weekends 10:00-12:00",
      "--repetitions-unit",
      "any-time",
      "--finish",
      "2026-06-30T18:00:00Z",
      "--dependency-rule",
      "g2/t5=temporarily-finished",
    ]);
    await record("settings (pick settings)", <String>[
      "settings",
      "--session",
      "90",
      "--avoid-group",
      "g1",
      "--prefer-group",
      "g2",
      "--avoidance",
      "avoid",
      "--group",
      "g1",
      "--met-need",
      "n1",
      "--minimum-importance",
      "desirable",
      "--no-start-with-short-task",
    ]);
    await record("settings --clear-unmet-needs", <String>["settings", "--clear-unmet-needs"]);
    await record("complete --at", <String>["complete", "g1/t3", "--at", "2025-12-01T08:00:00Z"]);
    await record("uncomplete", <String>["uncomplete", "g1/t3"]);
    await record("restore", <String>["restore", "g1/t4"]);
    await record("purge", <String>["purge", "g1/t4", "--yes"]);
    await record("active --set", <String>["active", "--set", "g1/t1"]);
    await record("active --clear", <String>["active", "--clear"]);
    await record("reject with reasons (Need, importance, durations)", <String>[
      "reject",
      "g2/t5",
      "--need",
      "Car",
      "--importance",
      "critical",
      "--duration-min",
      "1",
      "--duration-max",
      "4",
    ]);
    await record("reject with reasons (schedule, frequency, dependency)", <String>[
      "reject",
      "g1/t1",
      "--schedule",
      "weekends 10:00-12:00",
      "--repetitions-unit",
      "week",
      "--depends-on",
      "g2/t5",
    ]);

    final String generated = const JsonEncoder.withIndent("  ").convert(<String, Object?>{
      "_comment": "Generated by test/rest_bodies_fixture_test.dart. Do not edit by hand.",
      "uid": fakeUid,
      "email": "me@example.com",
      "seed": seed,
      "scenarios": scenarios,
    });
    final File file = File("test/fixtures/rest_bodies.json");
    if (Platform.environment["UPDATE_FIXTURES"] == "1") {
      file.parent.createSync(recursive: true);
      file.writeAsStringSync("$generated\n");
    }
    expect(
      file.existsSync() ? file.readAsStringSync().trim() : "",
      generated,
      reason: "run UPDATE_FIXTURES=1 dart test test/rest_bodies_fixture_test.dart",
    );
  });
}

// Replaces the values that differ between runs or between the fake and the emulator: the project id, the update times
// (the emulator gives its own), and the random id of a new Need.
Object? _placeholders(Object? value, Map<String, String> updateTimes) {
  if (value is String) {
    if (updateTimes.containsKey(value)) return "{{updateTime:${updateTimes[value]}}}";
    return value.replaceAll("projects/$fakeProjectId/", "projects/{{project}}/");
  }
  if (value is List<Object?>) return value.map((Object? v) => _placeholders(v, updateTimes)).toList();
  if (value is Map<String, Object?>) {
    final bool isNewNeed = value.length == 2 && value.containsKey("id") && value.containsKey("name");
    return <String, Object?>{
      for (final MapEntry<String, Object?> e in value.entries)
        e.key: isNewNeed && e.key == "id" && e.value is Map<String, Object?> && (e.value! as Map<String, Object?>)["stringValue"] != "n1"
            ? <String, Object?>{"stringValue": "{{newId}}"}
            : _placeholders(e.value, updateTimes),
    };
  }
  return value;
}
