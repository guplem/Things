import "package:test/test.dart";
import "package:things_core/things_core.dart";
import "package:timezone/data/latest_all.dart" as tz_data;
import "package:timezone/timezone.dart" as tz;

/// A wait of months or years counts calendar days. A step of 24 hours drifts by one hour over a clock change, and then
/// reads the length of the wrong month.
///
/// The local cases fail only on a machine with clock changes: `packages/check.sh` runs them with `TZ=Europe/Madrid`,
/// where the clocks go back on 2026-10-25. The zoned cases fail on a machine in any zone.
void main() {
  tz_data.initializeTimeZones();
  final tz.Location madrid = tz.getLocation("Europe/Madrid");

  ThingFS waiting(int wait, TimePeriod unit) => ThingFS(id: "t1", groupId: "g1", name: "Waits", wait: wait, waitUnit: unit);

  group("nextExecutionDateAfterWaitPeriod with local dates", () {
    test("a wait of 2 months from the first hour of October ends on the same day and hour of December", () {
      expect(waiting(2, TimePeriod.month).nextExecutionDateAfterWaitPeriod(date: DateTime(2026, 10, 1, 0, 30)), DateTime(2026, 12, 1, 0, 30));
    });

    test("a wait of 3 months from the first hour of September adds the days of September, October and November", () {
      expect(waiting(3, TimePeriod.month).nextExecutionDateAfterWaitPeriod(date: DateTime(2026, 9, 1, 0, 30)), DateTime(2026, 12, 1, 0, 30));
    });

    test("a wait of 2 years with no leap day keeps the day and the hour", () {
      expect(waiting(2, TimePeriod.year).nextExecutionDateAfterWaitPeriod(date: DateTime(2025, 10, 1, 0, 30)), DateTime(2027, 10, 1, 0, 30));
    });
  });

  group("nextExecutionDateAfterWaitPeriod with dates in the zone of a client", () {
    tz.TZDateTime inMadrid(int year, int month, int day, [int hour = 0, int minute = 0]) => tz.TZDateTime(madrid, year, month, day, hour, minute);

    test("a wait of 2 months from the first hour of October ends on the same day and hour of December", () {
      final DateTime next = waiting(2, TimePeriod.month).nextExecutionDateAfterWaitPeriod(date: inMadrid(2026, 10, 1, 0, 30));
      expect(next.isAtSameMomentAs(inMadrid(2026, 12, 1, 0, 30)), isTrue, reason: "$next");
    });

    test("a wait of 3 months from the first hour of October in New York ends on 1 January", () {
      // The clocks of New York go back on 2026-11-01. A step of 24 hours then reads November in place of December.
      final tz.Location newYork = tz.getLocation("America/New_York");
      final DateTime next = waiting(3, TimePeriod.month).nextExecutionDateAfterWaitPeriod(date: tz.TZDateTime(newYork, 2026, 10, 1, 0, 30));
      expect(next.isAtSameMomentAs(tz.TZDateTime(newYork, 2027, 1, 1, 0, 30)), isTrue, reason: "$next");
    });
  });
}
