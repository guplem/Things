import "package:flutter_test/flutter_test.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/thing/data/thing_fs.dart";

/// The app reads every stored date in the zone of the device, like its "now" (issue #102).
void main() {
  LoggedUserService(); // Initialize logged user provider to be able to call its instance during tests

  group("thingFromFirestore", () {
    test("reads every stored date as a local date at the same moment", () {
      const String stored = "2026-01-13T23:30:00.000Z";
      final ThingFS thing = thingFromFirestore(
        <String, dynamic>{
          "name": "Read",
          "completionDates": <String>[stored],
          "deletionDate": stored,
          "startDate": stored,
          "finishDate": stored,
          "lastRejection": stored,
          "lastUpdateOfDependants": stored,
          "updateDate": stored,
        },
        id: "t1",
        groupId: "g1",
      );

      expect(thing.id, "t1");
      expect(thing.groupId, "g1");
      final List<DateTime?> dates = [
        ...thing.completionDates,
        thing.deletionDate,
        thing.startDate,
        thing.finishDate,
        thing.lastRejection,
        thing.lastUpdateOfDependants,
        thing.updateDate,
      ];
      for (final DateTime? date in dates) {
        // A UTC date would make the core read the UTC day, whatever the zone of the device is.
        expect(date!.isUtc, isFalse);
        expect(date.isAtSameMomentAs(DateTime.utc(2026, 1, 13, 23, 30)), isTrue);
      }
    });

    // Local fields, so the test means the same in every zone. It can fail only on a machine that is not in UTC.
    test("a daily Thing completed at 00:30 local time counts for that local day", () {
      final ThingFS written = ThingFS(
        id: "t1",
        groupId: "g1",
        name: "Daily",
        repetitions: 1,
        repetitionsUnit: TimePeriod.day,
        completionDates: [DateTime(2026, 1, 14, 0, 30)],
      );

      final ThingFS thing = thingFromFirestore(written.toMap(), id: "t1", groupId: "g1");

      expect(thing.nextExecutionDate(date: DateTime(2026, 1, 14, 10)), DateTime(2026, 1, 15));
    });
  });
}
