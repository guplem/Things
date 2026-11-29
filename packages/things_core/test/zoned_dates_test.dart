import "package:test/test.dart";
import "package:things_core/things_core.dart";
import "package:timezone/data/latest_all.dart" as tz_data;
import "package:timezone/timezone.dart" as tz;

// The CLI passes every date as a TZDateTime in the person's zone, never in the zone of the machine. These tests use
// Europe/Madrid (UTC+1 in winter, UTC+2 in summer) and must pass on a machine in any zone: run them with TZ=UTC and
// with TZ=Asia/Tokyo. 2026-01-05 is a Monday.
void main() {
  tz_data.initializeTimeZones();
  final tz.Location madrid = tz.getLocation("Europe/Madrid");
  tz.TZDateTime inMadrid(int year, int month, int day, [int hour = 0, int minute = 0]) => tz.TZDateTime(madrid, year, month, day, hour, minute);

  void expectMadrid(DateTime? actual, tz.TZDateTime expected) {
    expect(actual, isA<tz.TZDateTime>().having((tz.TZDateTime d) => d.location.name, "location", "Europe/Madrid"));
    expect(actual!.isAtSameMomentAs(expected), isTrue, reason: "$actual is not $expected");
  }

  group("calendar fields in the zone of the date", () {
    test("atSameZone builds the date in the zone of a TZDateTime", () {
      expectMadrid(inMadrid(2026, 1, 5, 18).atSameZone(2026, 1, 6, 9), inMadrid(2026, 1, 6, 9));
    });

    test("atSameZone keeps the wall-clock time across a daylight-saving change", () {
      // Madrid moves from UTC+1 to UTC+2 on 2026-03-29.
      expectMadrid(inMadrid(2026, 3, 28, 10).atSameZone(2026, 3, 29, 10), inMadrid(2026, 3, 29, 10));
    });

    test("atSameZone moves a local time that does not exist forward, like the DateTime constructor", () {
      // 02:30 does not exist in Madrid on 2026-03-29: the clocks jump from 02:00 to 03:00.
      expectMadrid(inMadrid(2026, 3, 28, 10).atSameZone(2026, 3, 29, 2, 30), inMadrid(2026, 3, 29, 3, 30));
    });

    test("copyWithSameZone changes the fields in the zone of a TZDateTime", () {
      expectMadrid(inMadrid(2026, 1, 5, 18, 45).copyWithSameZone(hour: 0, minute: 0), inMadrid(2026, 1, 5));
    });

    test("a plain DateTime gives the results of before, so the app does not change", () {
      final DateTime local = DateTime(2026, 1, 5, 18, 45);
      final DateTime utc = DateTime.utc(2026, 1, 5, 18, 45);
      expect(local.atSameZone(2026, 1, 6, 9), DateTime(2026, 1, 6, 9));
      // The core always built these dates with the local constructor, also from a UTC date.
      expect(utc.atSameZone(2026, 1, 6, 9), DateTime(2026, 1, 6, 9));
      expect(local.copyWithSameZone(hour: 0), local.copyWith(hour: 0));
      expect(utc.copyWithSameZone(hour: 0), utc.copyWith(hour: 0));
    });
  });

  group("weekly schedules in the zone of the date", () {
    final WeekSchedule mondayToFriday = WeekSchedule.weekdays(
      const DayTimeFrame(start: DayTime(hour: 9, minute: 0), end: DayTime(hour: 17, minute: 0)),
    );

    test("a window of 09:00-17:00 includes 09:30 Madrid time and excludes 17:30 Madrid time", () {
      final WeeklySchedule schedule = WeeklySchedule(<WeekSchedule>[mondayToFriday]);
      expect(schedule.isDateIncluded(inMadrid(2026, 1, 5, 9, 30)), isTrue);
      expect(schedule.isDateIncluded(inMadrid(2026, 1, 5, 17, 30)), isFalse);
    });

    test("the next start is 09:00 Madrid time", () {
      expectMadrid(mondayToFriday.getNextStartDate(date: inMadrid(2026, 1, 5, 8)), inMadrid(2026, 1, 5, 9));
      expectMadrid(mondayToFriday.getNextEndDate(date: inMadrid(2026, 1, 5, 8)), inMadrid(2026, 1, 5, 17));
    });

    test("the next included moment is 09:00 Madrid time on the next weekday", () {
      expectMadrid(mondayToFriday.getNextDateIncluded(date: inMadrid(2026, 1, 9, 18)), inMadrid(2026, 1, 12, 9));
    });
  });

  group("repetition periods in the zone of the date", () {
    ThingFS daily({required List<DateTime> completions, TimePeriod unit = TimePeriod.day}) =>
        ThingFS(id: "t1", groupId: "g1", name: "Water the plants", repetitions: 1, repetitionsUnit: unit, completionDates: completions);

    test("a completion at 00:30 Madrid time counts for that Madrid day, and the Thing comes back at the next Madrid midnight", () {
      final ThingFS thing = daily(completions: <DateTime>[inMadrid(2026, 1, 6, 0, 30)]);
      final tz.TZDateTime now = inMadrid(2026, 1, 6, 8);
      expect(thing.hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: now), isTrue);
      expectMadrid(thing.nextExecutionDate(date: now), inMadrid(2026, 1, 7));
    });

    test("a weekly repetition starts again on Monday 00:00 Madrid time", () {
      // Sunday 23:30 in Madrid is still the old week; Monday 00:30 is the new one.
      final ThingFS thing = daily(completions: <DateTime>[inMadrid(2026, 1, 11, 23, 30)], unit: TimePeriod.week);
      expect(thing.hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: inMadrid(2026, 1, 11, 23, 45)), isTrue);
      expect(thing.hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: inMadrid(2026, 1, 12, 0, 30)), isFalse);
      expectMadrid(thing.nextExecutionDate(date: inMadrid(2026, 1, 11, 23, 45)), inMadrid(2026, 1, 12));
    });

    test("a yearly repetition starts again on 1 January 00:00 Madrid time", () {
      final ThingFS thing = daily(completions: <DateTime>[inMadrid(2026, 1, 5, 10)], unit: TimePeriod.year);
      expectMadrid(thing.nextExecutionDate(date: inMadrid(2026, 6, 1)), inMadrid(2027, 1, 1));
    });

    test("a wait of one day keeps the Madrid time of day across a daylight-saving change", () {
      final ThingFS thing = ThingFS(
        id: "t1",
        groupId: "g1",
        name: "Stretch",
        repetitionsUnit: TimePeriod.anyTime,
        wait: 1,
        waitUnit: TimePeriod.day,
        completionDates: <DateTime>[inMadrid(2026, 3, 28, 10)],
      );
      expectMadrid(thing.nextExecutionDateAfterWaitPeriod(date: thing.lastCompletionDate!), inMadrid(2026, 3, 29, 10));
    });
  });

  // Madrid moves to summer time on Sunday 2026-03-29 (a day of 23 hours) and back on Sunday 2026-10-25 (25 hours).
  // Stepping by 24-hour multiples lands on the wrong calendar day around those nights, so the core steps calendar days.
  group("calendar days across a daylight-saving change, in a zoned date", () {
    ThingFS repeating(DateTime completion, TimePeriod unit) =>
        ThingFS(id: "t1", groupId: "g1", name: "Stretch", repetitions: 1, repetitionsUnit: unit, completionDates: <DateTime>[completion]);

    test("a daily repetition done late on the night before a 23-hour day comes back on that day, not a day later", () {
      final tz.TZDateTime done = inMadrid(2026, 3, 28, 23, 30);
      expectMadrid(repeating(done, TimePeriod.day).nextExecutionDate(date: done), inMadrid(2026, 3, 29));
    });

    test("a daily repetition done early on a 25-hour day comes back on the next day, not on the same day", () {
      final tz.TZDateTime done = inMadrid(2026, 10, 25, 0, 30);
      expectMadrid(repeating(done, TimePeriod.day).nextExecutionDate(date: done), inMadrid(2026, 10, 26));
    });

    test("a weekly repetition done early on the Saturday before a 25-hour Sunday comes back on Monday", () {
      final tz.TZDateTime done = inMadrid(2026, 10, 24, 0, 30);
      expectMadrid(repeating(done, TimePeriod.week).nextExecutionDate(date: done), inMadrid(2026, 10, 26));
    });

    test("a monthly repetition comes back on the first day of the next month", () {
      final tz.TZDateTime done = inMadrid(2026, 3, 28, 23, 30);
      expectMadrid(repeating(done, TimePeriod.month).nextExecutionDate(date: done), inMadrid(2026, 4, 1));
    });

    final WeekSchedule sundays = WeekSchedule(
      const DayTimeFrame(start: DayTime(hour: 9, minute: 0), end: DayTime(hour: 17, minute: 0)),
      sunday: true,
    );

    test("the next included moment of a Sunday window, seen late on Saturday, is that Sunday", () {
      expectMadrid(sundays.getNextDateIncluded(date: inMadrid(2026, 3, 28, 23, 30)), inMadrid(2026, 3, 29, 9));
    });

    test("the next start and end of a Sunday window keep their wall-clock times across the change", () {
      expectMadrid(sundays.getNextStartDate(date: inMadrid(2026, 3, 28, 10)), inMadrid(2026, 3, 29, 9));
      expectMadrid(sundays.getNextEndDate(date: inMadrid(2026, 10, 24, 10)), inMadrid(2026, 10, 25, 17));
    });
  });

  // The same rules for the plain dates of the app, in the zone of the machine. These cases cross a daylight-saving
  // change only on a machine in a zone with one: packages/check.sh runs the tests again with TZ=Europe/Madrid.
  group("calendar days across a daylight-saving change, in a plain date (the app)", () {
    ThingFS repeating(DateTime completion, TimePeriod unit) =>
        ThingFS(id: "t1", groupId: "g1", name: "Stretch", repetitions: 1, repetitionsUnit: unit, completionDates: <DateTime>[completion]);
    final WeekSchedule sundays = WeekSchedule(
      const DayTimeFrame(start: DayTime(hour: 9, minute: 0), end: DayTime(hour: 17, minute: 0)),
      sunday: true,
    );

    test("daily and weekly repetitions come back at the next calendar day or Monday, in both directions", () {
      final DateTime spring = DateTime(2026, 3, 28, 23, 30);
      final DateTime autumn = DateTime(2026, 10, 25, 0, 30);
      final DateTime autumnSaturday = DateTime(2026, 10, 24, 0, 30);
      expect(repeating(spring, TimePeriod.day).nextExecutionDate(date: spring), DateTime(2026, 3, 29));
      expect(repeating(autumn, TimePeriod.day).nextExecutionDate(date: autumn), DateTime(2026, 10, 26));
      expect(repeating(autumnSaturday, TimePeriod.week).nextExecutionDate(date: autumnSaturday), DateTime(2026, 10, 26));
    });

    test("a Sunday window keeps its wall-clock times, in both directions", () {
      expect(sundays.getNextDateIncluded(date: DateTime(2026, 3, 28, 23, 30)), DateTime(2026, 3, 29, 9));
      expect(sundays.getNextStartDate(date: DateTime(2026, 3, 28, 10)), DateTime(2026, 3, 29, 9));
      expect(sundays.getNextEndDate(date: DateTime(2026, 10, 24, 10)), DateTime(2026, 10, 25, 17));
    });
  });
}
