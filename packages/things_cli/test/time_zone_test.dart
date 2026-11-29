import "dart:convert";

import "package:dart_mappable/dart_mappable.dart";
import "package:test/test.dart";
import "package:things_cli/src/time/run_zone.dart";
import "package:things_core/things_core.dart";

import "support/fake_firestore.dart";
import "support/fakes.dart";
import "support/library_fixture.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

/// An environment that sets THINGS_TZ, which the CLI must ignore: `--tz` is the only source of the zone.
const Map<String, String> withThingsTz = <String, String>{"HOME": "/home/test", "THINGS_TZ": "Europe/Madrid", "TZ": "Europe/Madrid"};

// The test clock, libraryNow, is Thursday 2026-01-01 12:00 UTC: 13:00 in Madrid (UTC+1) and 21:00 in Tokyo (UTC+9).
// The CLI never reads the zone of the machine, so these tests pass on a machine in any zone (run them with TZ=Asia/Tokyo).
void main() {
  late FakeFirestore firestore;
  late MemoryFileSystem fileSystem;

  setUp(() {
    firestore = FakeFirestore();
    seedLibrary(firestore);
    fileSystem = loggedInFileSystem();
  });

  // No default --tz from the test support: each test passes the zone that it means, or none.
  Future<CliRun> run(List<String> args) =>
      runThings(args, server: firestore.server, fileSystem: fileSystem, clock: FakeClock(libraryNow), environment: withThingsTz, tz: null);

  Map<String, Object?> thingOf(CliRun result) => jsonOut(result)["thing"]! as Map<String, Object?>;

  Future<String> addThing(List<String> options) async {
    final CliRun result = await run(<String>["add", "--group", "g1", "--json", "--tz", "UTC", ...options]);
    expect(result.exitCode, 0, reason: result.err);
    final Map<String, Object?> thing = thingOf(result);
    return "${thing["groupId"]}/${thing["id"]}";
  }

  group("the zone of a run", () {
    test("a command that needs a zone fails with time_zone_required before any read or write, and names --tz", () async {
      final CliRun result = await run(<String>["list", "--json"]);
      expect(result.exitCode, 64);
      final Map<String, Object?> error = jsonError(result);
      expect(error["code"], "time_zone_required");
      expect(error["message"], allOf(contains("--tz <zone>"), contains("Europe/Madrid")));
      expect(firestore.requests, isEmpty);
    });

    test("every command that reads or writes a date, a schedule, or a Thing's state needs a zone", () async {
      for (final List<String> args in <List<String>>[
        <String>["list"],
        <String>["show", "g1/t1"],
        <String>["next"],
        <String>["active"],
        <String>["add", "--name", "Thing", "--group", "g1"],
        <String>["edit", "g1/t1", "--name", "New"],
        <String>["move", "g1/t1", "--to", "g2"],
        <String>["complete", "g1/t1"],
        <String>["uncomplete", "g1/t1"],
        <String>["restore", "g1/t4"],
        <String>["reject", "g1/t1"],
        <String>["snapshot", "--out", "-"],
      ]) {
        final CliRun result = await run(<String>[...args, "--json"]);
        expect(jsonError(result)["code"], "time_zone_required", reason: args.join(" "));
      }
      expect(firestore.requests, isEmpty);
    });

    test("the commands that only read or write moments work without a zone", () async {
      for (final List<String> args in <List<String>>[
        <String>["groups"],
        <String>["settings"],
        <String>["group", "members", "g1"],
      ]) {
        final CliRun result = await run(<String>[...args, "--json"]);
        expect(result.exitCode, 0, reason: "${args.join(" ")}: ${result.err}");
      }
    });

    test("only --tz gives the zone: THINGS_TZ, TZ and the machine do not count, and there is no stored default", () async {
      expect(jsonError(await run(<String>["list", "--json"]))["code"], "time_zone_required");
      expect(jsonOut(await run(<String>["whoami", "--json"]))["timeZone"], isNull);
      expect(jsonOut(await run(<String>["whoami", "--json", "--tz", "Asia/Tokyo"]))["timeZone"], "Asia/Tokyo");
      // No command stores a default zone.
      expect(jsonError(await run(<String>["time-zone", "set", "Europe/Madrid", "--json"]))["code"], "usage");
    });

    test("an unknown zone fails with time_zone_unknown before any read or write", () async {
      final CliRun list = await run(<String>["list", "--json", "--tz", "Mars/Olympus"]);
      expect(jsonError(list)["code"], "time_zone_unknown");
      expect(jsonError(list)["message"], contains("Mars/Olympus"));
      expect(firestore.requests, isEmpty);
    });

    test("a fixed offset or UTC is a zone too", () async {
      Future<Map<String, Object?>> whoami(String zone) async => jsonOut(await run(<String>["whoami", "--json", "--tz", zone]));
      expect(await whoami("+05:30"), containsPair("utcOffsetMinutes", 330));
      expect(await whoami("-03:00"), allOf(containsPair("timeZone", "-03:00"), containsPair("utcOffsetMinutes", -180)));
      expect(await whoami("Z"), allOf(containsPair("timeZone", "UTC"), containsPair("utcOffsetMinutes", 0)));
      expect(await whoami("UTC"), allOf(containsPair("timeZone", "UTC"), containsPair("utcOffsetMinutes", 0)));
    });

    test("whoami works with no zone and says so", () async {
      final Map<String, Object?> json = jsonOut(await run(<String>["whoami", "--json"]));
      expect(json["timeZone"], isNull);
      expect(json["utcOffsetMinutes"], isNull);
      expect((await run(<String>["whoami"])).out, contains("no time zone set"));
    });

    test("whoami names the zone and its offset now", () async {
      expect((await run(<String>["whoami", "--tz", "Europe/Madrid"])).out, contains("Time zone: Europe/Madrid (UTC+01:00)"));
    });
  });

  group("dates in the zone of the run", () {
    Map<String, Object?> storedThing(String reference) => firestore.documents["groups/${reference.replaceFirst("/", "/things/")}"]!;

    test("a date without an offset is read in the zone of the run, a date with one is that moment", () async {
      final String ref = await addThing(<String>["--name", "Plan", "--start", "2026-12-01", "--finish", "2026-12-24T18:00"]);
      expect(storedThing(ref)["startDate"], "2026-12-01T00:00:00.000Z");

      expect(
        (await run(<String>["edit", ref, "--start", "2026-12-01", "--finish", "2026-12-24T18:00", "--tz", "Europe/Madrid", "--json"])).exitCode,
        0,
      );
      expect(storedThing(ref)["startDate"], "2026-11-30T23:00:00.000Z");
      expect(storedThing(ref)["finishDate"], "2026-12-24T17:00:00.000Z");

      expect((await run(<String>["edit", ref, "--start", "2026-12-01T09:00+05:00", "--tz", "Europe/Madrid", "--json"])).exitCode, 0);
      expect(storedThing(ref)["startDate"], "2026-12-01T04:00:00.000Z");
    });

    test("a local time that the clocks skip or repeat at a daylight-saving change is refused", () async {
      // In Madrid, 2027-03-28 02:00-03:00 does not exist, and 2027-10-31 02:00-03:00 happens twice.
      final CliRun skipped = await run(<String>["edit", "g1/t1", "--start", "2027-03-28T02:30", "--tz", "Europe/Madrid", "--json"]);
      expect(jsonError(skipped)["code"], "local_time_invalid");
      expect(jsonError(skipped)["message"], contains("does not exist"));

      final CliRun repeated = await run(<String>["edit", "g1/t1", "--start", "2027-10-31T02:30", "--tz", "Europe/Madrid", "--json"]);
      expect(jsonError(repeated)["code"], "local_time_invalid");
      expect(jsonError(repeated)["message"], allOf(contains("2027-10-31T02:30+02:00"), contains("2027-10-31T02:30+01:00")));
      expect(firestore.appliedWrites, isEmpty);

      final CliRun withOffset = await run(<String>["edit", "g1/t1", "--start", "2027-10-31T02:30+01:00", "--tz", "Europe/Madrid", "--json"]);
      expect(withOffset.exitCode, 0, reason: withOffset.err);
    });

    test("complete --at reads the time in the zone of the run", () async {
      final CliRun result = await run(<String>["complete", "g1/t1", "--at", "2026-01-01T09:00", "--tz", "Asia/Tokyo", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
      expect(storedThing("g1/t1")["completionDates"], contains("2026-01-01T00:00:00.000Z"));
    });
  });

  group("evaluation in the zone of the run", () {
    test("a weekly schedule is evaluated in the zone of the run", () async {
      final String ref = await addThing(<String>["--name", "Call the bank", "--schedule", "thu 09:00-14:00"]);
      Future<Map<String, Object?>> show(String zone) async => thingOf(await run(<String>["show", ref, "--json", "--tz", zone]));

      // 13:00 in Madrid is inside the window; 21:00 in Tokyo is not.
      expect(await show("Europe/Madrid"), allOf(containsPair("state", "ready"), containsPair("blockReason", null)));
      expect(await show("Asia/Tokyo"), allOf(containsPair("state", "blocked"), containsPair("blockReason", "schedule")));
    });

    test("a daily repetition counts the days of the zone of the run", () async {
      final String ref = await addThing(<String>["--name", "Stretch", "--repetitions", "1", "--repetitions-unit", "day"]);
      // 00:30 on 1 January in Madrid is 23:30 on 31 December in UTC.
      expect((await run(<String>["complete", ref, "--at", "2026-01-01T00:30", "--tz", "Europe/Madrid", "--json"])).exitCode, 0);

      final Map<String, Object?> madrid = thingOf(await run(<String>["show", ref, "--json", "--tz", "Europe/Madrid"]));
      expect(madrid["completion"], "temporarilyFinished");
      // The next Madrid midnight.
      expect(madrid["nextExecutionDate"], "2026-01-01T23:00:00.000Z");

      final Map<String, Object?> utc = thingOf(await run(<String>["show", ref, "--json", "--tz", "UTC"]));
      expect(utc["completion"], "ongoing");
      expect(utc["nextExecutionDate"], isNull);
    });

    test("next names the zone of the run", () async {
      final Map<String, Object?> json = jsonOut(await run(<String>["next", "--json", "--tz", "Europe/Madrid"]));
      expect(json["timeZone"], "Europe/Madrid");
      expect(json["utcOffsetMinutes"], 60);
    });

    test("the text output prints times in the zone of the run, with the zone named", () async {
      await run(<String>["complete", "g1/t1", "--at", "2026-01-01T09:00", "--tz", "Europe/Madrid"]);
      final CliRun result = await run(<String>["uncomplete", "g1/t1", "--tz", "Europe/Madrid"]);
      expect(result.out, contains("2026-01-01T09:00+01:00 (Europe/Madrid)"));
    });
  });

  group("the loaded data in the zone of the run", () {
    test("the conversion covers every date field of a Thing and of a user", () {
      Set<String> dateKeys<T extends Object>(ClassMapperBase<T> mapper) => <String>{
        for (final Field<T, dynamic> field in mapper.fields.values)
          if (field is Field<T, DateTime?> || field is Field<T, List<DateTime>>) field.key,
      };
      expect(dateKeys(ThingFSMapper.ensureInitialized()), thingDateKeys.toSet());
      expect(dateKeys(UserFSMapper.ensureInitialized()), userDateKeys.toSet());
    });

    test("every loaded date is in the zone of the run", () {
      final RunZone zone = RunZone.parse("Europe/Madrid");
      final DateTime utc = DateTime.utc(2026, 1, 1, 12);
      final ThingFS thing = thingInZone(
        ThingFS(
          groupId: "g1",
          completionDates: <DateTime>[utc],
          deletionDate: utc,
          startDate: utc,
          finishDate: utc,
          lastRejection: utc,
          lastUpdateOfDependants: utc,
          updateDate: utc,
        ),
        zone,
      );
      final UserFS user = userInZone(UserFS(sessionStart: utc, activeThingSetDate: utc, calendarStartDate: utc), zone);
      for (final DateTime? date in <DateTime?>[
        ...thing.completionDates,
        thing.deletionDate,
        thing.startDate,
        thing.finishDate,
        thing.lastRejection,
        thing.lastUpdateOfDependants,
        thing.updateDate,
        user.sessionStart,
        user.activeThingSetDate,
        user.calendarStartDate,
      ]) {
        expect(date!.hour, 13, reason: "$date");
        expect(date.isAtSameMomentAs(utc), isTrue);
      }
    });
  });
}
