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

  Map<String, Object?> thingOf(CliRun result) => jsonOut(result)["thing"]! as Map<String, Object?>;

  FakeWrite writeTo(String path) => firestore.commits.single.singleWhere((FakeWrite w) => w.path == path);

  group("complete --at", () {
    test("records a completion at a past date, keeps the dates sorted, with the precondition", () async {
      final String loaded = firestore.updateTimeOf("groups/g1/things/t3");
      final CliRun result = await run(<String>["complete", "g1/t3", "--at", "2025-12-01T08:00:00Z", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      final FakeWrite write = writeTo("groups/g1/things/t3");
      expect(write.fields, <String, Object?>{
        "completionDates": <Object?>["2025-12-01T08:00:00.000Z", "2025-12-30T10:00:00.000Z"],
        "updateDate": nowStored,
      });
      expect(write.updateTime, loaded);
      expect(thingOf(result)["completionDates"], <Object?>["2025-12-01T08:00:00.000Z", "2025-12-30T10:00:00.000Z"]);
    });

    test("refuses a moment that is already a completion, so no date is stored twice", () async {
      expect(jsonError(await run(<String>["complete", "g1/t3", "--at", "2025-12-30T11:00:00+01:00", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a date in the future", () async {
      expect(jsonError(await run(<String>["complete", "g1/t1", "--at", "2026-02-01", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });
  });

  group("uncomplete", () {
    setUp(() {
      firestore.documents["groups/g1/things/t3"]!["completionDates"] = <Object?>["2025-12-01T08:00:00.000Z", "2025-12-30T10:00:00.000Z"];
    });

    test("removes the last completion by default, like the app's removeCompleted, with the precondition", () async {
      final String loaded = firestore.updateTimeOf("groups/g1/things/t3");
      final CliRun result = await run(<String>["uncomplete", "g1/t3", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      final FakeWrite write = writeTo("groups/g1/things/t3");
      expect(write.fields, <String, Object?>{
        "completionDates": <Object?>["2025-12-01T08:00:00.000Z"],
        "updateDate": nowStored,
      });
      expect(write.updateTime, loaded);
      expect(jsonOut(result)["removedCompletion"], "2025-12-30T10:00:00.000Z");
    });

    test("without --at it removes the latest completion by date, also from an unsorted legacy list", () async {
      firestore.documents["groups/g1/things/t3"]!["completionDates"] = <Object?>["2025-12-30T10:00:00.000Z", "2025-12-01T08:00:00.000Z"];
      final CliRun result = await run(<String>["uncomplete", "g1/t3", "--json"]);
      expect(jsonOut(result)["removedCompletion"], "2025-12-30T10:00:00.000Z");
      expect(writeTo("groups/g1/things/t3").fields["completionDates"], <Object?>["2025-12-01T08:00:00.000Z"]);
    });

    test("--at removes the completion at that moment, in any time zone", () async {
      await run(<String>["uncomplete", "g1/t3", "--at", "2025-12-01T09:00:00+01:00", "--json"]);
      expect(writeTo("groups/g1/things/t3").fields["completionDates"], <Object?>["2025-12-30T10:00:00.000Z"]);
    });

    test("fails with completion_not_found for a date that is not a completion, or a Thing never completed", () async {
      expect(jsonError(await run(<String>["uncomplete", "g1/t3", "--at", "2025-12-02", "--json"]))["code"], "completion_not_found");
      expect(jsonError(await run(<String>["uncomplete", "g1/t1", "--json"]))["code"], "completion_not_found");
      expect(firestore.commits, isEmpty);
    });
  });

  group("restore", () {
    test("restores a deleted Thing, like the app's restore button", () async {
      final CliRun result = await run(<String>["restore", "g1/t4", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(writeTo("groups/g1/things/t4").fields, <String, Object?>{"deletionDate": null, "updateDate": nowStored});
      expect(thingOf(result)["deleted"], isFalse);
      expect(jsonOut(result)["restored"], isTrue);
    });

    test("a Thing that is not deleted stays as it is", () async {
      final CliRun result = await run(<String>["restore", "g1/t1", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(firestore.commits, isEmpty);
      expect(jsonOut(result)["restored"], isFalse);
    });
  });

  group("purge", () {
    setUp(() {
      firestore.documents["groups/g2/things/t5"]!["dependencies"] = <Object?>[
        <String, Object?>{"thingId": "t4", "groupId": "g1", "dependantThingId": "t5", "completionCriteria": 1},
        <String, Object?>{"thingId": "t1", "groupId": "g1", "dependantThingId": "t5", "completionCriteria": 1},
      ];
    });

    test("without --yes it fails with confirmation_required, says what is lost, and writes nothing", () async {
      final Map<String, Object?> error = jsonError(await run(<String>["purge", "g1/t4", "--json"]));
      expect(error["code"], "confirmation_required");
      expect(error["message"], contains("1 Thing"));
      expect(firestore.commits, isEmpty);
    });

    test("with --yes it erases the deleted Thing and removes the dependencies on it, in one commit", () async {
      final String loaded = firestore.updateTimeOf("groups/g2/things/t5");
      final String purgedLoaded = firestore.updateTimeOf("groups/g1/things/t4");
      final CliRun result = await run(<String>["purge", "g1/t4", "--yes", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(writeTo("groups/g1/things/t4").kind, "delete");
      expect(writeTo("groups/g1/things/t4").updateTime, purgedLoaded);
      final FakeWrite dependant = writeTo("groups/g2/things/t5");
      expect(dependant.fields, <String, Object?>{
        "dependencies": <Object?>[
          <String, Object?>{"thingId": "t1", "groupId": "g1", "dependantThingId": "t5", "completionCriteria": 1},
        ],
        "updateDate": nowStored,
      });
      expect(dependant.updateTime, loaded);
      expect(firestore.documents.containsKey("groups/g1/things/t4"), isFalse);
      expect(jsonOut(result)["updatedDependants"], 1);
    });

    test("a Thing restored in the app meanwhile fails with concurrent_change, and nothing is erased", () async {
      firestore.beforeCommit = () => firestore.touch("groups/g1/things/t4");
      expect(jsonError(await run(<String>["purge", "g1/t4", "--yes", "--json"]))["code"], "concurrent_change");
      expect(firestore.documents.containsKey("groups/g1/things/t4"), isTrue);
    });

    test("refuses a Thing that is not deleted with thing_not_deleted, like the app", () async {
      expect(jsonError(await run(<String>["purge", "g1/t1", "--yes", "--json"]))["code"], "thing_not_deleted");
      expect(firestore.commits, isEmpty);
    });
  });

  group("reject with a reason of the rejection page", () {
    test("--need adds the Need and marks it unmet for you, then clears the active Thing, in one commit", () async {
      final String thingLoaded = firestore.updateTimeOf("groups/g2/things/t5");
      final String userLoaded = firestore.updateTimeOf("users/$fakeUid");
      final CliRun result = await run(<String>["reject", "g2/t5", "--need", "Car", "--json"]);
      expect(writeTo("groups/g2/things/t5").updateTime, thingLoaded);
      expect(writeTo("users/$fakeUid").updateTime, userLoaded);
      expect(result.exitCode, 0, reason: result.err);
      expect(writeTo("groups/g2/things/t5").fields, <String, Object?>{
        "needs": <Object?>["n1"],
        "updateDate": nowStored,
        "lastRejection": nowStored,
      });
      expect(writeTo("users/$fakeUid").fields, <String, Object?>{
        "unmetGroupNeeds": <String, Object?>{
          "g1": <Object?>["n1"],
          "g2": <Object?>["n1"],
        },
        "activeThing": null,
        "activeThingGroup": null,
        "activeThingSetDate": nowStored,
      });
      expect(jsonOut(result)["changedFields"], <Object?>["needs"]);
    });

    test("--importance raises your minimum importance to it", () async {
      await run(<String>["reject", "g1/t1", "--importance", "critical", "--json"]);
      expect(writeTo("groups/g1/things/t1").fields, <String, Object?>{
        "importance": 1.0,
        "priority": null,
        "updateDate": nowStored,
        "lastRejection": nowStored,
      });
      expect(writeTo("users/$fakeUid").fields, <String, Object?>{"minimumImportanceRequired": 1.0});
    });

    test("--duration-max shortens a longer session to the new expected duration", () async {
      await run(<String>["reject", "g1/t1", "--duration-min", "1", "--duration-max", "4", "--json"]);
      final Map<String, Object?> user = writeTo("users/$fakeUid").fields;
      expect(user["sessionStart"], nowStored);
      expect(user["sessionDuration"], isA<int>());
    });

    test("--schedule and a repeating frequency change the Thing like edit, keep its deadline, and count it as done now", () async {
      firestore.documents["groups/g1/things/t1"]!["finishDate"] = "2026-06-30T00:00:00.000Z";
      final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
      final CliRun result = await run(<String>["reject", "g1/t1", "--schedule", "weekends 10:00-12:00", "--repetitions-unit", "week", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      final FakeWrite write = writeTo("groups/g1/things/t1");
      expect(write.fields["finishDate"], "2026-06-30T00:00:00.000Z");
      expect(write.fields["repetitionsUnit"], 3);
      expect((write.fields["weeklySchedule"]! as Map<String, Object?>)["list"], hasLength(1));
      // Like the rejection page: a Thing that repeats was done recently, so the reason records a completion now.
      expect(write.fields["completionDates"], <Object?>[nowStored]);
      expect(write.fields["lastRejection"], nowStored);
      expect(write.updateTime, loaded);
      expect(firestore.commits.single.where((FakeWrite w) => w.path == "users/$fakeUid"), isEmpty);
    });

    test("a frequency that does not repeat records no completion, and a Thing already done for now gets no second one", () async {
      await run(<String>["reject", "g1/t1", "--repetitions-unit", "any-time", "--json"]);
      expect(writeTo("groups/g1/things/t1").fields.containsKey("completionDates"), isFalse);

      firestore.commits.clear();
      firestore.documents["groups/g2/things/t5"]!["completionDates"] = <Object?>["2026-01-01T11:00:00.000Z"];
      firestore.documents["groups/g2/things/t5"]!["repetitionsUnit"] = 2;
      await run(<String>["reject", "g2/t5", "--repetitions", "2", "--json"]);
      expect(writeTo("groups/g2/things/t5").fields["completionDates"], isNull);
    });

    test("a new frequency alone also writes under the precondition, because the five frequency fields come from the loaded copy", () async {
      final String loaded = firestore.updateTimeOf("groups/g1/things/t1");
      await run(<String>["reject", "g1/t1", "--repetitions-unit", "week", "--json"]);
      expect(writeTo("groups/g1/things/t1").updateTime, loaded);
    });

    test("refuses two rules for one dependency", () async {
      final CliRun result = await run(<String>["reject", "g1/t1", "--depends-on", "g2/t5", "--depends-on-fully", "g2/t5", "--json"]);
      expect(jsonError(result)["code"], "usage");
      expect(firestore.commits, isEmpty);
    });

    test("refuses a reason together with --delete", () async {
      expect(jsonError(await run(<String>["reject", "g1/t1", "--delete", "--importance", "critical", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });
  });

  group("active --set and --clear", () {
    test("--set makes that Thing your active Thing, like the app's Thing preview", () async {
      final CliRun result = await run(<String>["active", "--set", "g1/t1", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(writeTo("users/$fakeUid").fields, <String, Object?>{"activeThing": "t1", "activeThingGroup": "g1", "activeThingSetDate": nowStored});
      expect(thingOf(result)["id"], "t1");
    });

    test("--clear stops your active Thing, like the app's hub", () async {
      final CliRun result = await run(<String>["active", "--clear", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(writeTo("users/$fakeUid").fields, <String, Object?>{"activeThing": null, "activeThingGroup": null, "activeThingSetDate": nowStored});
      expect(jsonOut(result)["thing"], isNull);
    });

    test("refuses a deleted Thing, and --set with --clear", () async {
      expect(jsonError(await run(<String>["active", "--set", "g1/t4", "--json"]))["code"], "usage");
      expect(jsonError(await run(<String>["active", "--set", "g1/t1", "--clear", "--json"]))["code"], "usage");
      expect(firestore.commits, isEmpty);
    });
  });
}
