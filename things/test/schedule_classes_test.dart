import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/flutter_essentials/library.dart";

void main() {
  group("Single (Week) Schedule", () {
    group("Next Start", () {
      // Before - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 09:30, it will return Monday 10:00
      test("Getting next start date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 9, 30); // Monday 09:30
        DateTime nextStart = weekSchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 16, 10, 00)); // Monday 10:00
      });
      // During - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 11:30, it will return Tuesday 10:00
      test("Getting next start date from during day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextStart = weekSchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 17, 10, 00)); // Tuesday 10:00
      });
      // After  - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 12:30, it will return Tuesday 10:00
      test("Getting next start date from after day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 12, 30); // Monday 12:30
        DateTime nextStart = weekSchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 17, 10, 00)); // Tuesday 10:00
      });
      // After at end - If the schedule with time 10-12 has Monday and Tuesday, and the date is Tuesday 12:30, it will return Monday 10:00
      test("Getting next start date from after day schedule (at end of week)", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 17, 12, 30); // Tuesday 12:30
        DateTime nextStart = weekSchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 23, 10, 00)); // Monday 10:00
      });
    });

    group("Next included", () {
      test("Getting next included date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        DateTime date = DateTime(2023, 10, 17, 09, 00); // Tuesday 09:00
        DateTime nextIncluded = weekSchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 10, 00)); // Wednesday 10:00
      });

      test("Getting next included date from before but same day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        DateTime date = DateTime(2023, 10, 18, 09, 00); // Wednesday 09:00
        DateTime nextIncluded = weekSchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 10, 00)); // Wednesday 10:00
      });

      test("Getting next included date from after but same day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        DateTime date = DateTime(2023, 10, 18, 18, 00); // Wednesday 18:00
        DateTime nextIncluded = weekSchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 23, 10, 00)); // Monday 10:00
      });

      test("Getting next included date from during day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        DateTime date = DateTime(2023, 10, 18, 11, 00); // Wednesday 11:00
        DateTime nextIncluded = weekSchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 11, 00)); // Wednesday 11:00
      });
    });

    group("Next end", () {
      // Before - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 09:30, it will return Monday 12:00
      test("Getting next end date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 9, 30); // Monday 09:30
        DateTime nextEnd = weekSchedule.getNextEndDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 12, 00)); // Monday 12:00
      });
      // During - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 11:30, it will return Monday 12:00
      test("Getting next end date from during day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextEnd = weekSchedule.getNextEndDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 12, 00)); // Monday 12:00
      });
      // After  - If the schedule with time 10-12 has Monday and Tuesday, and the date is Monday 12:30, it will return Tuesday 12:00
      test("Getting next end date from after day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 16, 12, 30); // Monday 12:30
        DateTime nextEnd = weekSchedule.getNextEndDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 17, 12, 00)); // Tuesday 12:00
      });
      // After at end - If the schedule with time 10-12 has Monday and Tuesday, and the date is Tuesday 12:30, it will return Monday 12:00
      test("Getting next end date from after day schedule (at end of week)", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        DateTime date = DateTime(2023, 10, 17, 12, 30); // Tuesday 12:30
        DateTime nextEnd = weekSchedule.getNextEndDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 23, 12, 00)); // Monday 12:00
      });
    });
  });

  group("Weekly Schedule (multiple week schedules)", () {
    group("Next Start", () {
      // Before - If the schedule has Monday and Wednesday 10-15 and the date is Monday 09:00, it will return Monday 10:00
      test("Getting next start date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 16, 09, 00); // Tuesday 09:00
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 16, 10, 00)); // Monday 10:00
      });
      // During - If the schedule has Monday and Wednesday 10-12 and Tuesday 11-13, and the date is Monday 11:30, it will return Tuesday 11:00
      test("Getting next start date from during day schedule", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 13, minute: 00)),
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 17, 11, 00)); // Tuesday 11:00
      });
      // During, same day again - If the schedule has Monday and Wednesday 10-12 and Monday and Tuesday 15-17, and the date is Monday 11:00, it will return Monday 15:00
      test("Getting next start date from during day schedule (same day again)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 15, minute: 00), end: TimeOfDay(hour: 17, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 00); // Monday 11:00
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 16, 15, 00)); // Monday 15:00
      });
      // During, next day again - If the schedule has Monday and Wednesday 10-15 and Monday and Tuesday 11-17, and the date is Monday 11:30, it will return Tuesday 11:00
      test("Getting next start date from during day schedule (next day again)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 17, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 17, 11, 00)); // Tuesday 11:00
      });
      // After same week - If the schedule has Thursday and Friday 10-15 and Saturday and Sunday 11-12, and the date is Friday 16:00, it will return Saturday 11:00
      test("Getting next start date from after day schedule (same week)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          thursday: true,
          friday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          saturday: true,
          sunday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 20, 16, 00); // Friday 16:00
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 21, 11, 00)); // Saturday 11:00
      });
      // After next week - If the schedule has Saturday and Sunday 10-15 and Monday and Tuesday 11-12, and the date is Sunday 16:00, it will return Monday 11:00
      test("Getting next start date from after day schedule (next week)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          saturday: true,
          sunday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 22, 16, 00); // Sunday 16:00
        DateTime nextStart = weeklySchedule.getNextStartDate(date: date);
        expect(nextStart, DateTime(2023, 10, 23, 11, 00)); // Monday 11:00
      });
    });

    group("Next included", () {
      test("Getting next included date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 17, 09, 00); // Tuesday 09:00
        DateTime nextIncluded = weeklySchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 10, 00)); // Wednesday 10:00
      });

      test("Getting next included date from before but same day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 18, 09, 00); // Wednesday 09:00
        DateTime nextIncluded = weeklySchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 10, 00)); // Wednesday 10:00
      });

      test("Getting next included date from after but same day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 18, 18, 00); // Wednesday 18:00
        DateTime nextIncluded = weeklySchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 23, 10, 00)); // Monday 10:00
      });

      test("Getting next included date from during day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 18, 11, 00); // Wednesday 11:00
        DateTime nextIncluded = weeklySchedule.getNextDateIncluded(date: date);
        expect(nextIncluded, DateTime(2023, 10, 18, 11, 00)); // Wednesday 11:00
      });
    });

    group("Next End", () {
      // Before - If the schedule has Monday and Wednesday 10-15 and the date is Monday 09:00, it will return Monday 15:00
      test("Getting next end date from before day schedule", () {
        WeekSchedule weekSchedule = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule]);
        DateTime date = DateTime(2023, 10, 16, 09, 00); // Tuesday 09:00
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 15, 00)); // Monday 15:00
      });
      // During - If the schedule has Monday and Wednesday 10-12 and Tuesday 11-13, and the date is Monday 11:30, it will return Monday 12:00
      test("Getting next end date from during day schedule", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 13, minute: 00)),
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 12, 00)); // Monday 12:00
      });
      // During, same day again - If the schedule has Monday and Wednesday 10-12 and Monday and Tuesday 15-17, and the date is Monday 11:00, it will return Monday 12:00
      test("Getting next end date from during day schedule (same day again)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 15, minute: 00), end: TimeOfDay(hour: 17, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 00); // Monday 11:00
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 12, 00)); // Monday 12:00
      });
      // During, next day again - If the schedule has Monday and Wednesday 10-15 and Monday and Tuesday 11-17, and the date is Monday 11:30, it will return Monday 15:00
      test("Getting next end date from during day schedule (next day again)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          monday: true,
          wednesday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 17, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 16, 11, 30); // Monday 11:30
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 16, 15, 00)); // Monday 15:00
      });
      // After same week - If the schedule has Thursday and Friday 10-15 and Saturday and Sunday 11-12, and the date is Friday 16:00, it will return Saturday 12:00
      test("Getting next end date from after day schedule (same week)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          thursday: true,
          friday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          saturday: true,
          sunday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 20, 16, 00); // Friday 16:00
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 21, 12, 00)); // Saturday 12:00
      });
      // After next week - If the schedule has Saturday and Sunday 10-15 and Monday and Tuesday 11-12, and the date is Sunday 16:00, it will return Monday 12:00
      test("Getting next end date from after day schedule (next week)", () {
        WeekSchedule weekSchedule1 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 10, minute: 00), end: TimeOfDay(hour: 15, minute: 00)),
          saturday: true,
          sunday: true,
        );
        WeekSchedule weekSchedule2 = WeekSchedule(
          const DayTimeFrame(start: TimeOfDay(hour: 11, minute: 00), end: TimeOfDay(hour: 12, minute: 00)),
          monday: true,
          tuesday: true,
        );
        WeeklySchedule weeklySchedule = WeeklySchedule([weekSchedule1, weekSchedule2]);
        DateTime date = DateTime(2023, 10, 22, 16, 00); // Sunday 16:00
        DateTime nextEnd = weeklySchedule.getNextEndOfScheduleAfterDate(date: date);
        expect(nextEnd, DateTime(2023, 10, 23, 12, 00)); // Monday 12:00
      });
    });
  });
}
