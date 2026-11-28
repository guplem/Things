import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

// The only collection-group query on `inviters` that firestore.rules allow: the person's own verified email.
const Map<String, Object?> inviterQuery = <String, Object?>{
  "from": <Object?>[
    <String, Object?>{"collectionId": "inviters", "allDescendants": true},
  ],
  "where": <String, Object?>{
    "fieldFilter": <String, Object?>{
      "field": <String, Object?>{"fieldPath": "email"},
      "op": "EQUAL",
      "value": <String, Object?>{"stringValue": "me@example.com"},
    },
  },
};

void main() {
  late FakeFirestore firestore;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
  });

  Future<CliRun> run(List<String> args, {bool emailVerified = true}) => runThings(
    args,
    server: firestore.server,
    fileSystem: loggedInFileSystem(emailVerified: emailVerified),
    clock: FakeClock(libraryNow),
  );

  FakeWrite onlyWrite() => firestore.commits.single.single;

  // The JSON body of the one commit request, as Firestore receives it.
  Map<String, Object?> commitBody() =>
      jsonDecode(firestore.requests.where((http.Request r) => r.url.path.endsWith(":commit")).single.body) as Map<String, Object?>;

  Map<String, Object?> resultGroup(CliRun result) => jsonOut(result)["group"]! as Map<String, Object?>;

  group("create", () {
    test("stores the group like the app: the person as the only member, no Needs, a creationId, and a new id", () async {
      final CliRun result = await run(<String>["group", "create", "--name", "  Garden 🌱 ", "--description", " Outside ", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().kind, "create");
      expect(firestore.documents["groups/new-doc-1"], <String, Object?>{
        "creationId": "creation-id-1",
        "documentType": "Group",
        "name": "Garden 🌱",
        "description": "Outside",
        "members": <Object?>[fakeUid],
        "needs": <Object?>[],
      });
      expect(jsonOut(result)["group"], <String, Object?>{
        "id": "new-doc-1",
        "name": "Garden 🌱",
        "description": "Outside",
        "memberCount": 1,
        "url": "https://things.example.com/#/group/new-doc-1",
      });
    });

    test("stores no description when none is given, like the app", () async {
      await run(<String>["group", "create", "--name", "Garden", "--json"]);
      expect(firestore.documents["groups/new-doc-1"]!["description"], isNull);
    });

    test("refuses a group without a name as a usage error", () async {
      expect((await run(<String>["group", "create", "--name", "  ", "--json"])).exitCode, 64);
      expect((await run(<String>["group", "create", "--json"])).exitCode, 64);
      expect(firestore.commits, isEmpty);
    });
  });

  group("edit", () {
    test("updates only the changed fields, trimmed", () async {
      final CliRun result = await run(<String>["group", "edit", "g2", "--name", " Office ", "--description", "Paid work", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().path, "groups/g2");
      expect(onlyWrite().mask, <String>["name", "description"]);
      expect(onlyWrite().fields, <String, Object?>{"name": "Office", "description": "Paid work"});
      expect(onlyWrite().mustExist, isTrue);
      expect((jsonOut(result)["group"]! as Map<String, Object?>)["name"], "Office");
    });

    test("stores an emptied description as an empty text, like the app's form", () async {
      firestore.documents["groups/g2"]!["description"] = "Old";
      await run(<String>["group", "edit", "g2", "--description", "", "--json"]);
      expect(onlyWrite().fields, <String, Object?>{"description": ""});
    });

    test("writes nothing when nothing changes", () async {
      final CliRun result = await run(<String>["group", "edit", "g2", "--name", "Work", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.commits, isEmpty);
      expect(jsonOut(result)["changed"], isFalse);
    });

    test("refuses an edit without --name or --description as a usage error", () async {
      expect((await run(<String>["group", "edit", "g2", "--json"])).exitCode, 64);
    });

    test("finds the group by a loose name, and fails with group_not_found for a group that is not the person's", () async {
      await run(<String>["group", "edit", "work", "--description", "x", "--json"]);
      expect(onlyWrite().path, "groups/g2");
      expect(jsonError(await run(<String>["group", "edit", "g3", "--name", "x", "--json"]))["code"], "group_not_found");
    });
  });

  group("delete", () {
    test("needs --yes: without it, fails with confirmation_required, says what is lost, and writes nothing", () async {
      firestore.documents["groups/g1/things/after-report"] = <String, Object?>{
        "name": "After the report",
        "documentType": "Thing",
        "dependencies": <Object?>[
          <String, Object?>{"thingId": "t5", "groupId": "g2", "completionCriteria": 0, "dependantThingId": "after-report"},
        ],
      };
      final CliRun result = await run(<String>["group", "delete", "g2", "--json"]);
      expect(result.exitCode, 64);
      expect(jsonError(result)["code"], "confirmation_required");
      expect(
        jsonError(result)["message"],
        allOf(contains("\"Work\" (g2)"), contains("its 2 Things"), contains("for good"), contains("1 Thing in other groups"), contains("dependenc")),
      );
      expect(firestore.commits, isEmpty);
    });

    test("accepts only the id or the exact name, never a loose name", () async {
      final CliRun result = await run(<String>["group", "delete", "work", "--yes", "--json"]);
      expect(jsonError(result)["code"], "group_not_found");
      expect(jsonError(result)["message"], contains("g2"));
      expect(firestore.commits, isEmpty);
    });

    test("deletes the Things of the group, then the group, and only if the group is unchanged since the load", () async {
      final String loaded = firestore.updateTimeOf("groups/g2");
      final CliRun result = await run(<String>["group", "delete", "g2", "--yes", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.documents.keys.where((String path) => path.startsWith("groups/g2")), isEmpty);
      final FakeWrite groupDelete = firestore.commits.last.last;
      expect(groupDelete.kind, "delete");
      expect(groupDelete.path, "groups/g2");
      expect(groupDelete.updateTime, loaded);
      // The Things go first, while the group exists: the rules read the group for every Thing write.
      for (final List<FakeWrite> commit in firestore.commits.take(firestore.commits.length - 1)) {
        expect(commit.every((FakeWrite w) => !w.path.startsWith("groups/g2/") || w.kind == "delete"), isTrue);
      }
      expect(jsonOut(result)["deleted"], "g2");
      expect(jsonOut(result)["thingsDeleted"], 2);
      expect(resultGroup(result)["id"], "g2");
      expect(result.err, isEmpty);
      expect((await run(<String>["group", "delete", "g1", "--yes"])).err, contains("(g1)"));
    });

    test("splits the Thing deletes into commits of at most 10 Thing writes", () async {
      for (int i = 0; i < 23; i++) {
        firestore.documents["groups/g2/things/bulk$i"] = <String, Object?>{"name": "Bulk $i", "documentType": "Thing"};
      }
      final CliRun result = await run(<String>["group", "delete", "g2", "--yes", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["thingsDeleted"], 25);
      expect(firestore.documents.keys.where((String path) => path.startsWith("groups/g2")), isEmpty);
      for (final List<FakeWrite> commit in firestore.commits) {
        expect(commit.where((FakeWrite w) => w.path.contains("/things/")).length, lessThanOrEqualTo(10));
      }
    });

    test("drops the dependencies on the group from Things in other groups, and clears the active Thing of the group", () async {
      firestore.documents["groups/g1/things/after-report"] = <String, Object?>{
        "name": "After the report",
        "documentType": "Thing",
        "dependencies": <Object?>[
          <String, Object?>{"thingId": "t5", "groupId": "g2", "completionCriteria": 0, "dependantThingId": "after-report"},
        ],
      };
      final CliRun result = await run(<String>["group", "delete", "g2", "--yes", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.documents["groups/g1/things/after-report"]!["dependencies"], isEmpty);
      expect(firestore.documents["users/$fakeUid"]!["activeThing"], isNull);
      expect(firestore.documents["users/$fakeUid"]!["activeThingGroup"], isNull);
      expect(jsonOut(result)["dependantsUpdated"], 1);
    });

    test("a failure halfway leaves the group and the rest reachable, and running the command again finishes the job", () async {
      for (int i = 0; i < 23; i++) {
        firestore.documents["groups/g2/things/bulk$i"] = <String, Object?>{"name": "Bulk $i", "documentType": "Thing"};
      }
      int commitCount = 0;
      firestore.beforeCommit = () {
        if (++commitCount == 2) throw StateError("network lost");
      };
      final CliRun failed = await run(<String>["group", "delete", "g2", "--yes", "--json"]);
      expect(failed.exitCode, isNot(0));
      expect(firestore.documents.containsKey("groups/g2"), isTrue);
      expect(firestore.documents.keys.where((String path) => path.startsWith("groups/g2/things/")), isNotEmpty);

      firestore.beforeCommit = null;
      final CliRun retried = await run(<String>["group", "delete", "g2", "--yes", "--json"]);
      expect(retried.exitCode, 0, reason: retried.err);
      expect(firestore.documents.keys.where((String path) => path.startsWith("groups/g2")), isEmpty);
    });

    test("refuses a group with other members, like the app, with group_has_members", () async {
      final CliRun result = await run(<String>["group", "delete", "g1", "--yes", "--json"]);
      expect(jsonError(result)["code"], "group_has_members");
      expect(firestore.commits, isEmpty);
    });

    test("a group changed in between fails with concurrent_change", () async {
      firestore.beforeCommit = () => firestore.touch("groups/g2");
      expect(jsonError(await run(<String>["group", "delete", "g2", "--yes", "--json"]))["code"], "concurrent_change");
      expect(firestore.documents.containsKey("groups/g2"), isTrue);
    });
  });

  group("leave", () {
    test("needs --yes, and names the group with its id", () async {
      final CliRun result = await run(<String>["group", "leave", "g1", "--json"]);
      expect(jsonError(result)["code"], "confirmation_required");
      expect(jsonError(result)["message"], contains("\"Home\" (g1)"));
      expect(firestore.commits, isEmpty);
    });

    test("accepts only the id or the exact name", () async {
      expect(jsonError(await run(<String>["group", "leave", "home", "--yes", "--json"]))["code"], "group_not_found");
      expect(firestore.commits, isEmpty);
    });

    test("writes only if the group is unchanged since the load, so two leaves at once cannot empty the group", () async {
      final String loaded = firestore.updateTimeOf("groups/g1");
      await run(<String>["group", "leave", "g1", "--yes", "--json"]);
      expect(onlyWrite().updateTime, loaded);
      expect(commitBody()["writes"], <Object?>[
        <String, Object?>{
          "update": <String, Object?>{"name": "$fakeDocumentsName/groups/g1", "fields": <String, Object?>{}},
          "updateMask": <String, Object?>{"fieldPaths": <Object?>[]},
          "updateTransforms": <Object?>[
            <String, Object?>{
              "fieldPath": "members",
              "removeAllFromArray": <String, Object?>{
                "values": <Object?>[
                  <String, Object?>{"stringValue": fakeUid},
                ],
              },
            },
          ],
          "currentDocument": <String, Object?>{"updateTime": loaded},
        },
      ]);
    });

    test("a group changed in between fails with concurrent_change and writes nothing", () async {
      firestore.beforeCommit = () => firestore.touch("groups/g1");
      expect(jsonError(await run(<String>["group", "leave", "g1", "--yes", "--json"]))["code"], "concurrent_change");
      expect(firestore.documents["groups/g1"]!["members"], <Object?>[fakeUid, "other"]);
    });

    test("removes the person from members with an array remove, like the app", () async {
      final CliRun result = await run(<String>["group", "leave", "g1", "--yes", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().kind, "remove");
      expect(onlyWrite().fields, <String, Object?>{
        "members": <Object?>[fakeUid],
      });
      expect(firestore.documents["groups/g1"]!["members"], <Object?>["other"]);
      expect(resultGroup(result)["id"], "g1");
    });

    test("refuses to leave a group where the person is the only member, with last_member", () async {
      expect(jsonError(await run(<String>["group", "leave", "g2", "--yes", "--json"]))["code"], "last_member");
      expect(firestore.commits, isEmpty);
    });
  });

  group("members", () {
    test("lists the members from their public profiles, with the app's placeholder for a member without one", () async {
      firestore.documents["publicProfiles/$fakeUid"] = <String, Object?>{"displayName": "Me", "colorSelected": 3};
      final CliRun result = await run(<String>["group", "members", "g1", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["members"], <Object?>[
        <String, Object?>{"uid": fakeUid, "displayName": "Me", "hasProfile": true, "you": true},
        <String, Object?>{"uid": "other", "displayName": null, "hasProfile": false, "you": false},
      ]);
      final CliRun text = await run(<String>["group", "members", "g1"]);
      expect(text.out, contains("Has not opened the app since the last update"));
    });
  });

  group("add-member", () {
    void allow(String ownerUid, String ownerEmail, {String email = "me@example.com"}) =>
        firestore.documents["users/$ownerUid/inviters/$email"] = <String, Object?>{"email": email, "ownerEmail": ownerEmail};

    test("adds the people who allowed the person, by email, with one array union", () async {
      allow("ann", "ann@example.com");
      allow("bob", "bob@example.com");
      final CliRun result = await run(<String>["group", "add-member", "g2", "--email", "Ann@Example.com ", "--email", "bob@example.com", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().kind, "union");
      expect(onlyWrite().fields, <String, Object?>{
        "members": <Object?>["ann", "bob"],
      });
      expect(firestore.documents["groups/g2"]!["members"], <Object?>[fakeUid, "ann", "bob"]);
      expect(firestore.queries.last, inviterQuery);
    });

    test("fails with not_allowed for an email that did not allow the person, and writes nothing", () async {
      allow("ann", "ann@example.com");
      allow("eve", "eve@example.com", email: "someone@example.com");
      final CliRun result = await run(<String>["group", "add-member", "g2", "--email", "ann@example.com", "--email", "eve@example.com", "--json"]);
      expect(jsonError(result)["code"], "not_allowed");
      expect(jsonError(result)["message"], contains("eve@example.com"));
      expect(firestore.commits, isEmpty);
    });

    test("fails with too_many_members for more than 5 new people at once", () async {
      final List<String> args = <String>["group", "add-member", "g2", "--json"];
      for (int i = 0; i < 6; i++) {
        allow("u$i", "p$i@example.com");
        args.addAll(<String>["--email", "p$i@example.com"]);
      }
      expect(jsonError(await run(args))["code"], "too_many_members");
      expect(firestore.commits, isEmpty);
    });

    test("fails with email_not_verified when the person's email is not verified, before any query", () async {
      allow("ann", "ann@example.com");
      final CliRun result = await run(<String>["group", "add-member", "g2", "--email", "ann@example.com", "--json"], emailVerified: false);
      expect(jsonError(result)["code"], "email_not_verified");
      expect(firestore.queries.where((Map<String, Object?> q) => q.toString().contains("inviters")), isEmpty);
      expect(firestore.commits, isEmpty);
    });

    test("writes nothing for people who are already members", () async {
      allow("other", "other@example.com");
      final CliRun result = await run(<String>["group", "add-member", "g1", "--email", "other@example.com", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.commits, isEmpty);
      expect(jsonOut(result)["added"], isEmpty);
    });
  });

  group("remove-member", () {
    test("needs --yes, then removes the member with an array remove, only if the group is unchanged since the load", () async {
      final CliRun refused = await run(<String>["group", "remove-member", "g1", "--member", "other", "--json"]);
      expect(jsonError(refused)["code"], "confirmation_required");
      expect(jsonError(refused)["message"], contains("\"Home\" (g1)"));
      final String loaded = firestore.updateTimeOf("groups/g1");
      final CliRun result = await run(<String>["group", "remove-member", "g1", "--member", "other", "--yes", "--json"]);
      expect(onlyWrite().updateTime, loaded);
      expect(resultGroup(result)["id"], "g1");

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().kind, "remove");
      expect(onlyWrite().fields, <String, Object?>{
        "members": <Object?>["other"],
      });
    });

    test("fails with member_not_found for a uid that is not a member, and refuses the person's own uid", () async {
      expect(jsonError(await run(<String>["group", "remove-member", "g1", "--member", "nobody", "--yes", "--json"]))["code"], "member_not_found");
      expect((await run(<String>["group", "remove-member", "g1", "--member", fakeUid, "--yes", "--json"])).exitCode, 64);
      expect(jsonError(await run(<String>["group", "remove-member", "HOME", "--member", "other", "--yes", "--json"]))["code"], "group_not_found");
      expect(firestore.commits, isEmpty);
    });
  });

  group("allowed-me", () {
    test("lists the people who allowed the person to add them", () async {
      firestore.documents["users/ann/inviters/me@example.com"] = <String, Object?>{"email": "me@example.com", "ownerEmail": "ann@example.com"};
      firestore.documents["users/bob/inviters/x@example.com"] = <String, Object?>{"email": "x@example.com", "ownerEmail": "bob@example.com"};
      final CliRun result = await run(<String>["group", "allowed-me", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.queries.single, inviterQuery);
      expect(jsonOut(result)["people"], <Object?>[
        <String, Object?>{"uid": "ann", "email": "ann@example.com"},
      ]);
    });
  });

  group("needs", () {
    test("lists the Needs of the group", () async {
      final CliRun result = await run(<String>["group", "needs", "g1", "--json"]);
      expect(resultGroup(result)["id"], "g1");
      expect(jsonOut(result)["needs"], <Object?>[
        <String, Object?>{"id": "n1", "name": "Car"},
      ]);
    });

    test("add-need appends a new Need with an array union", () async {
      final CliRun result = await run(<String>["group", "add-need", "g1", "--name", " Tools ", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().kind, "union");
      final Map<String, Object?> need = (onlyWrite().fields["needs"]! as List<Object?>).single! as Map<String, Object?>;
      expect(need["name"], "Tools");
      expect(need["id"], isA<String>());
      expect(jsonOut(result)["need"], need);
      expect(jsonOut(result)["existing"], isFalse);
      expect(resultGroup(result)["id"], "g1");
      expect(commitBody()["writes"], <Object?>[
        <String, Object?>{
          "update": <String, Object?>{"name": "$fakeDocumentsName/groups/g1", "fields": <String, Object?>{}},
          "updateMask": <String, Object?>{"fieldPaths": <Object?>[]},
          "updateTransforms": <Object?>[
            <String, Object?>{
              "fieldPath": "needs",
              "appendMissingElements": <String, Object?>{
                "values": <Object?>[
                  <String, Object?>{
                    "mapValue": <String, Object?>{
                      "fields": <String, Object?>{
                        "id": <String, Object?>{"stringValue": need["id"]},
                        "name": <String, Object?>{"stringValue": "Tools"},
                      },
                    },
                  },
                ],
              },
            },
          ],
          "currentDocument": <String, Object?>{"exists": true},
        },
      ]);
    });

    test("add-need reuses a Need with the same name and writes nothing, like the app", () async {
      final CliRun result = await run(<String>["group", "add-need", "g1", "--name", "Car", "--json"]);
      expect(firestore.commits, isEmpty);
      expect(jsonOut(result)["existing"], isTrue);
      expect(jsonOut(result)["need"], <String, Object?>{"id": "n1", "name": "Car"});
    });

    test("remove-need needs --yes, then writes the whole Needs list only if the group is unchanged since the load", () async {
      expect(jsonError(await run(<String>["group", "remove-need", "g1", "--need", "Car", "--json"]))["code"], "confirmation_required");
      final String loaded = firestore.updateTimeOf("groups/g1");
      final CliRun result = await run(<String>["group", "remove-need", "g1", "--need", "n1", "--yes", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(onlyWrite().mask, <String>["needs"]);
      expect(onlyWrite().fields, <String, Object?>{"needs": <Object?>[]});
      expect(onlyWrite().updateTime, loaded);
      expect(jsonOut(result)["thingsUsingIt"], 1);
      expect(resultGroup(result)["id"], "g1");
    });

    test("remove-need counts only the Things that the app counts: not deleted and not fully finished", () async {
      firestore.documents["groups/g1/things/t4"]!["needs"] = <Object?>["n1"];
      firestore.documents["groups/g1/things/done"] = <String, Object?>{
        "name": "Done once",
        "documentType": "Thing",
        "needs": <Object?>["n1"],
        "completionDates": <Object?>["2025-12-31T00:00:00.000Z"],
      };
      final CliRun result = await run(<String>["group", "remove-need", "g1", "--need", "n1", "--json"]);
      expect(jsonError(result)["message"], contains("1 Thing "));
    });

    test("remove-need finds a Need by its id or its exact name only", () async {
      expect(jsonError(await run(<String>["group", "remove-need", "g1", "--need", "car", "--yes", "--json"]))["code"], "need_not_found");
      expect(firestore.commits, isEmpty);
      expect(jsonError(await run(<String>["group", "remove-need", "HOME", "--need", "Car", "--yes", "--json"]))["code"], "group_not_found");
    });

    test("remove-need fails with need_not_found for an unknown Need", () async {
      expect(jsonError(await run(<String>["group", "remove-need", "g1", "--need", "Boat", "--yes", "--json"]))["code"], "need_not_found");
    });
  });

  test("things groups keeps working and prints the same groups", () async {
    final CliRun result = await run(<String>["groups", "--json"]);
    expect((jsonOut(result)["groups"]! as List<Object?>).length, 2);
  });
}
