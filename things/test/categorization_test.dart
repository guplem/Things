import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:uuid/uuid.dart";

void main() {
  const Uuid uuid = Uuid();
  final DateTime now = DateTime(2000, 10, 20, 10); // Use this to avoid differences in test runs
  String id() => uuid.v1();
  LoggedUserService(); // Initialize logged user provider to be able to call its instance during tests

  void testStatus({
    required bool blocked,
    required bool impossibleToDo,
    required bool readyToDo,
    required bool temporallyFinished,
    required bool finished,
    required ThingFS thing,
    DateTime? date,
    DateTime? endDate,
    Set<ThingFS> otherThings = const {},
    Map<String, Set<String>>? unmetNeeds,
  }) {
    date ??= now;
    endDate ??= date.add(const Duration(days: 5000));
    unmetNeeds ??= {};

    Debug.log(" --- Testing thing: $thing", ignoredFirstStackTraceRows: 3, signature: "🧾");

    // Readiness tests
    Debug.logDev("Going to test if Thing is blocked", ignoredFirstStackTraceRows: 3);
    expect(thing.blocked(date: date, endAvailableTime: endDate, allThings: {thing, ...otherThings}), blocked);
    Debug.logDev("Going to test if Thing is impossibleToDo", ignoredFirstStackTraceRows: 3);
    expect(thing.impossibleToDo(unmetNeeds: unmetNeeds), impossibleToDo);
    Debug.logDev("Going to test if Thing is readyToDo", ignoredFirstStackTraceRows: 3);
    expect(thing.readyToDo(date: date, endAvailableTime: endDate, allThings: {thing, ...otherThings}, unmetNeeds: unmetNeeds), readyToDo);

    // Completion status tests
    Debug.logDev("Going to test if Thing is temporallyFinished", ignoredFirstStackTraceRows: 3);
    expect(thing.temporallyFinished(date: date), temporallyFinished);
    Debug.logDev("Going to test if Thing is finished", ignoredFirstStackTraceRows: 3);
    expect(thing.fullyFinished(date: date), finished);
  }

  group("startDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(days: 1)));
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), startDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });
  });

  group("endDate", () {
    test("Exclude Things with a endDate before now only if it should NOT be done a fixed amount of times", () {
      ThingFS noDate = ThingFS(id: id(), groupId: id());
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: noDate);

      ThingFS dateAfterAsDeadline = ThingFS(
        id: id(),
        groupId: id(),
        finishDate: now.add(const Duration(seconds: 5)),
        repetitionsUnit: TimePeriod.total,
      );
      ThingFS dateBeforeAsDeadline = ThingFS(
        id: id(),
        groupId: id(),
        finishDate: now.subtract(const Duration(seconds: 5)),
        repetitionsUnit: TimePeriod.total,
      );
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: dateAfterAsDeadline);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: dateBeforeAsDeadline);

      ThingFS dateAfterAsEndDate = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.day);
      ThingFS dateBeforeAsEndDate = ThingFS(
        id: id(),
        groupId: id(),
        finishDate: now.subtract(const Duration(seconds: 5)),
        repetitionsUnit: TimePeriod.day,
      );
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: dateAfterAsEndDate);
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: true, thing: dateBeforeAsEndDate);
    });
  });

  group("finishDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });
  });

  group("completionDates", () {
    test("None", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: []);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("One", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: [now]);
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: true, thing: thing);
    });
  });

  group("deletionDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), deletionDate: now.add(const Duration(days: 1)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), deletionDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: true, thing: thing);
    });

    test("Does not exist", () {
      ThingFS thing = ThingFS(id: id(), groupId: id());
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });
  });

  group("weeklySchedule", () {
    test("now - without completions in the past", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.weekday,
          ),
        ]),
      );
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("now - fully completed in the past", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [now.subtract(const Duration(days: 1))],
        repetitions: 1,
        repetitionsUnit: TimePeriod.day,
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.weekday,
          ),
        ]),
      );
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("tomorrow - without completions", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 1,
        repetitionsUnit: TimePeriod.day,
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.add(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("tomorrow - fully completed before the next schedule", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 1,
        repetitionsUnit: TimePeriod.day,
        completionDates: [now],
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.add(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: true, finished: false, thing: thing);
    });

    test("tomorrow - partially temporally completed before the next schedule", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        completionDates: [now],
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.add(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("yesterday - without completions before the last schedule", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.subtract(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("yesterday - partially completed before the last schedule", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        completionDates: [now.subtract(const Duration(days: 3, minutes: 1))],
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.subtract(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("yesterday - fully completed before the last schedule", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        completionDates: [now.subtract(const Duration(days: 3, minutes: 1)), now.subtract(const Duration(days: 3, minutes: 2))],
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
            ),
            now.subtract(const Duration(days: 1)).weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("later today", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 20))),
            ),
            now.weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("earlier today", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        weeklySchedule: WeeklySchedule([
          WeekSchedule.only(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 20))),
              end: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))),
            ),
            now.weekday,
          ),
        ]),
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });
  });

  group("lastRejection", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.add(const Duration(minutes: 1)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("A short time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(minutes: 14, seconds: 45)));
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: false, thing: thing);
    });

    test("A long time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(minutes: 15, seconds: 15)));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("During this session, if it was a long time ago", () {
      Duration session = const Duration(hours: 10);
      ThingFS rejectedDuringSession = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((session * 0.5)));
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: rejectedDuringSession,
        date: now.subtract((session * 0.8)),
        endDate: now.add(session),
      );
    });
  });

  group("duration", () {
    test("short", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 1), durationMax: const Duration(minutes: 2));
      testStatus(
        date: now,
        endDate: now.add(const Duration(minutes: 10)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("long", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 20));
      testStatus(
        date: now,
        endDate: now.add(const Duration(minutes: 1)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("in range", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 20));
      testStatus(
        date: now,
        endDate: now.add(const Duration(minutes: 15)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("not enough time", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 15));
      testStatus(
        date: now,
        endDate: now.add(const Duration(minutes: 4)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("session finished", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 40));
      testStatus(
        date: now.subtract(const Duration(hours: 1)),
        endDate: now.add(const Duration(minutes: 45)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("No session", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 40));
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });
  });

  group("repetitions", () {
    final DateTime today = DateTime(2000, 01, 01, 12, 0, 0); // Year, Month, day, hour, min, sec
    late ThingFS thing;

    test("not started - total twice", () {
      thing = ThingFS(id: id(), groupId: id(), repetitions: 2);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing, date: today);
    });

    test("partially completed - total twice", () {
      thing = ThingFS(id: id(), groupId: id(), repetitions: 2, completionDates: [today.subtract(const Duration(minutes: 10))]);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing, date: today);
    });

    test("fully completed - total twice", () {
      thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        completionDates: [today.subtract(const Duration(minutes: 10)), today.subtract(const Duration(minutes: 20))],
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: true, thing: thing, date: today);
    });

    test("fully completed - total single", () {
      thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 1,
        repetitionsUnit: TimePeriod.total,
        completionDates: [today.subtract(const Duration(minutes: 20))],
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: false, finished: true, thing: thing, date: today);
    });

    test("partially completed - forever with wait", () {
      // Repetitions qtty should be ignored
      thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.anyTime,
        wait: 5,
        waitUnit: TimePeriod.minute,
        completionDates: [
          today.add(const Duration(minutes: 5)),
          today.add(const Duration(minutes: 10)),
          today.add(const Duration(minutes: 15)),
          today.add(const Duration(minutes: 20)),
          today.add(const Duration(minutes: 25)),
          today.add(const Duration(minutes: 30)),
          today.add(const Duration(minutes: 35)),
          today.add(const Duration(minutes: 40)),
          today.add(const Duration(minutes: 45)),
          today.add(const Duration(minutes: 50)),
        ],
      );
      testStatus(
        date: today.add(const Duration(minutes: 30)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(minutes: 54)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(minutes: 56)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(minutes: 59)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("not started - daily twice", () {
      thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing, date: today);
    });

    test("partially completed - daily twice", () {
      thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        completionDates: [today.subtract(const Duration(minutes: 10))],
      );
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing, date: today);
    });

    test("fully completed - daily twice", () {
      thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.day,
        completionDates: [today.subtract(const Duration(minutes: 10)), today.subtract(const Duration(minutes: 20))],
      );
      testStatus(blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: true, finished: false, thing: thing, date: today);
    });

    test("Daily repetitions", () {
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today], repetitionsUnit: TimePeriod.day, repetitions: 1);
      testStatus(
        date: today.add(const Duration(hours: 11, minutes: 59)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(hours: 12, minutes: 1)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(days: 1)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("Weekly repetitions", () {
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today], repetitionsUnit: TimePeriod.week, repetitions: 1);
      testStatus(
        date: today.add(const Duration(hours: 11, minutes: 59)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(hours: 24)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(hours: 48)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("Monthly repetitions", () {
      DateTime feb = DateTime(2000, 02, 15, 12, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), completionDates: [feb], repetitionsUnit: TimePeriod.month, repetitions: 1);
      testStatus(
        date: feb.add(const Duration(days: 2)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 14)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 15)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("Yearly repetitions", () {
      DateTime dec = DateTime(2000, 12, 30, 12, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), completionDates: [dec], repetitionsUnit: TimePeriod.year, repetitions: 1);
      testStatus(
        date: dec.add(const Duration(days: 1)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: dec.add(const Duration(days: 2)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("2 daily repetitions", () {
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today], repetitionsUnit: TimePeriod.day, repetitions: 2);
      testStatus(
        date: today.add(const Duration(minutes: 20)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      thing = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today, today.add(const Duration(minutes: 30))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 2,
      );
      testStatus(
        date: today.add(const Duration(minutes: 40)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(days: 1)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("2 weekly repetitions", () {
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today], repetitionsUnit: TimePeriod.week, repetitions: 2);
      testStatus(
        date: today.add(const Duration(minutes: 20)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      thing = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today, today.add(const Duration(minutes: 30))],
        repetitionsUnit: TimePeriod.week,
        repetitions: 2,
      );
      testStatus(
        date: today.add(const Duration(hours: 24)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: today.add(const Duration(hours: 48)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("2 monthly repetitions", () {
      DateTime feb = DateTime(2000, 02, 15, 12, 0, 0); // Year, Month, day, hour
      thing = ThingFS(id: id(), groupId: id(), completionDates: [feb], repetitionsUnit: TimePeriod.month, repetitions: 2);
      testStatus(
        date: feb.add(const Duration(days: 2)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      thing = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [feb, feb.add(const Duration(minutes: 30))],
        repetitionsUnit: TimePeriod.month,
        repetitions: 2,
      );
      testStatus(
        date: feb.add(const Duration(days: 2)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 14)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 15)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("2 yearly repetitions", () {
      DateTime dec = DateTime(2000, 12, 30, 12, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), completionDates: [dec], repetitionsUnit: TimePeriod.year, repetitions: 2);
      testStatus(
        date: dec.add(const Duration(days: 1)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      thing = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [dec, dec.add(const Duration(minutes: 30))],
        repetitionsUnit: TimePeriod.year,
        repetitions: 2,
      );
      testStatus(
        date: dec.add(const Duration(days: 1)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: dec.add(const Duration(days: 2)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });
  });

  group("wait", () {
    final DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec

    test("Wait period finished - minutes", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, wait: 10, waitUnit: TimePeriod.minute, completionDates: [today]);
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
        date: today.add(const Duration(minutes: 11)),
      );
    });

    test("Wait period ongoing - minutes", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, wait: 10, waitUnit: TimePeriod.minute, completionDates: [today]);
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
        date: today.add(const Duration(minutes: 9)),
      );
    });

    test("Wait period finished - hours", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.hour,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
        date: today.add(const Duration(hours: 2, minutes: 11)),
      );
    });

    test("Wait period ongoing - hours", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.hour,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
        date: today.add(const Duration(hours: 2, minutes: 09)),
      );
    });

    test("Wait period finished - days", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.day,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
        date: today.add(const Duration(hours: 48, minutes: 11)),
      );
    });

    test("Wait period ongoing - days", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.day,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
        date: today.add(const Duration(hours: 48, minutes: 09)),
      );
    });

    test("Wait period ongoing - minutes with 2 repetitions per hour", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        repetitionsUnit: TimePeriod.hour,
        wait: 30,
        waitUnit: TimePeriod.minute,
        completionDates: [today],
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
        date: today.add(const Duration(minutes: 29)),
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
        date: today.add(const Duration(minutes: 31)),
      );
    });

    test("Wait period finished - weeks", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.week,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
        date: today.add(const Duration(days: 14, minutes: 11)),
      );
    });

    test("Wait period ongoing - weeks", () {
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 2,
        waitUnit: TimePeriod.week,
        completionDates: [today.add(const Duration(minutes: 10))],
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
        date: today.add(const Duration(days: 14, minutes: 09)),
      );
    });

    test("Waiting for the same day (month number) after +25 days from the completion date", () {
      DateTime feb = DateTime(2000, 02, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime march = DateTime(2000, 03, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        repetitions: 2,
        wait: 1,
        waitUnit: TimePeriod.month,
        completionDates: [feb.add(const Duration(minutes: 10))],
      );
      testStatus(
        date: march.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 600)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: march.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: feb.add(const Duration(days: 27)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
    });

    test("Waiting a full Month", () {
      DateTime may = DateTime(2000, 05, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime june = DateTime(2000, 06, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 1,
        waitUnit: TimePeriod.month,
        completionDates: [may.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: june.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(date: june, blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: true, finished: false, thing: thing);
    });

    test("Waiting a full Month, but the month is too short", () {
      // If the next month is not long enough, (there are not enough days to complete the wait period within the next calendar month), the wait period is set to exactly the number of days in the month in which the thing has been completed for the last time (28/29 in feb, 31 in january, 30 march...)
      DateTime jan = DateTime(2001, 1, 31, 12, 0, 0); // Year, Month, day, hour, min, sec
      DateTime mar = DateTime(2001, 3, 3, 12, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 1,
        waitUnit: TimePeriod.month,
        completionDates: [jan.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: mar.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: mar.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
    });

    test("Waiting a full 2 Months, but the month is too short, spanning a daylight saving time change", () {
      // If the next month is not long enough, (there are not enough days to complete the wait period within the next calendar month), the wait period is set to exactly the number of days in the month in which the thing has been completed for the last time (28/29 in feb, 31 in january, 30 march...)
      // This span crosses a daylight saving time change (winter -> summer). The wait period must keep the same time of day (12:00), independent of the machine's timezone: adding calendar days, not an absolute Duration.
      DateTime jan = DateTime(2001, 1, 31, 12, 0, 0); // Year, Month, day, hour, min, sec
      DateTime apr = DateTime(2001, 4, 3, 12, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 2,
        waitUnit: TimePeriod.month,
        completionDates: [jan.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: apr.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: apr.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
    });

    test("Waiting a full Month with short february", () {
      DateTime feb = DateTime(2001, 2, 15, 12, 0, 0); // Year, Month, day, hour, min, sec
      DateTime may = DateTime(2001, 3, 15, 12, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 1,
        waitUnit: TimePeriod.month,
        completionDates: [feb.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: may.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: may.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
    });

    test("Wait Month (8 year, long time)", () {
      DateTime dec1 = DateTime(2000, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime dec2 = DateTime(2008, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 12 * 8,
        waitUnit: TimePeriod.month,
        completionDates: [dec1.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: dec2.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
      testStatus(date: dec2, blocked: true, impossibleToDo: false, readyToDo: false, temporallyFinished: true, finished: false, thing: thing);
    });

    test("Wait Year", () {
      DateTime zero = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime one = DateTime(2001, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 1,
        waitUnit: TimePeriod.year,
        completionDates: [zero.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: one.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: one.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });

    test("Wait year (10 years, long time)", () {
      DateTime ten = DateTime(2010, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime twenty = DateTime(2020, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      ThingFS thing = ThingFS(
        id: id(),
        groupId: id(),
        wait: 10,
        waitUnit: TimePeriod.year,
        completionDates: [ten.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      testStatus(
        date: twenty.add(const Duration(minutes: 09)),
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: thing,
      );
      testStatus(
        date: twenty.add(const Duration(minutes: 11)),
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: thing,
      );
    });
  });

  group("Dependencies", () {
    test("None", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: []);
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: thing);
    });

    test("Exclude things that have routine dependencies", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS main;
      late ThingFS required;

      // A requirement should be done first
      main = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      required = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 2,
      );
      main = main.copyWith(dependencies: {Dependency.ofThing(required, FinishedStatus.temporallyFinished)});
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: required,
        otherThings: {main},
        date: today.add(const Duration(minutes: 15)),
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: main,
        otherThings: {required},
        date: today.add(const Duration(minutes: 15)),
      );

      // All work needed for the requirement has been done
      main = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      required = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today.add(const Duration(minutes: 5))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 1,
      );
      main = main.copyWith(dependencies: {Dependency.ofThing(required, FinishedStatus.temporallyFinished)});
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: required,
        otherThings: {main},
        date: today.add(const Duration(minutes: 15)),
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: main,
        otherThings: {required},
        date: today.add(const Duration(minutes: 20)),
      );

      // Requirement has to wait until next execution
      main = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [today.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.total,
        repetitions: 10,
      );
      required = ThingFS(
        id: id(),
        groupId: id(),
        wait: 3,
        waitUnit: TimePeriod.hour,
        completionDates: [today.add(const Duration(minutes: 10))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 3,
      );
      main = main.copyWith(dependencies: {Dependency.ofThing(required, FinishedStatus.temporallyFinished)});
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: true,
        finished: false,
        thing: required,
        otherThings: {main},
        date: today.add(const Duration(minutes: 15)),
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: main,
        otherThings: {required},
        date: today.add(const Duration(minutes: 15)),
      );
    });

    test("Exclude Things with requirements that are not started", () {
      ThingFS withDependencyNotStarted = ThingFS(id: id(), groupId: id());
      ThingFS withDependencyNotStartedButCompletedBefore = ThingFS(id: id(), groupId: id());
      ThingFS withCompletedDependency = ThingFS(id: id(), groupId: id());

      ThingFS dummy({DateTime? completedDate, DateTime? startDate}) =>
          ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], startDate: startDate);
      ThingFS notStarted = dummy(startDate: now.add(const Duration(days: 1)));
      ThingFS notStartedButCompletedBefore = dummy(completedDate: now.subtract(const Duration(days: 1)), startDate: now.add(const Duration(days: 1)));
      ThingFS dCompleted = dummy(completedDate: now);

      Set<ThingFS> things = {
        notStarted,
        dCompleted,
        withDependencyNotStarted,
        withCompletedDependency,
        withDependencyNotStartedButCompletedBefore,
        notStartedButCompletedBefore,
      };

      // Add dependencies
      withDependencyNotStarted = withDependencyNotStarted.copyWith(dependencies: {Dependency.ofThing(notStarted, FinishedStatus.temporallyFinished)});
      withDependencyNotStartedButCompletedBefore = withDependencyNotStartedButCompletedBefore.copyWith(
        dependencies: {Dependency.ofThing(notStartedButCompletedBefore, FinishedStatus.temporallyFinished)},
      );
      withCompletedDependency = withCompletedDependency.copyWith(dependencies: {Dependency.ofThing(dCompleted, FinishedStatus.temporallyFinished)});

      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withCompletedDependency,
        otherThings: things,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withDependencyNotStarted,
        otherThings: things,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: notStartedButCompletedBefore,
        otherThings: things,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withDependencyNotStartedButCompletedBefore,
        otherThings: things,
      );
    });

    test("Exclude Things with requirements that are not completed (required to be temporally finished)", () {
      ThingFS dummy({DateTime? completedDate, DateTime? deletionDate}) =>
          ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], deletionDate: deletionDate);

      // Things with requirements (dependants)
      ThingFS withoutDependency = dummy();
      ThingFS withFullyCompletedDependency = dummy();
      ThingFS withDeletedDependency = dummy();
      ThingFS withMissingDependency = dummy();
      ThingFS withUncompletedDependency = dummy();
      ThingFS withTemporallyFinishedDependency = dummy();
      ThingFS withPastTemporallyFinishedDependency = dummy();

      // Things as dependencies (required)
      ThingFS uncompletedDependency = dummy();
      ThingFS fullyCompletedDependency = dummy(completedDate: now);
      ThingFS deletedDependency = dummy(deletionDate: now.subtract(const Duration(days: 1)));
      ThingFS temporallyCompletedDependency = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [now.subtract(const Duration(hours: 1))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 1,
      );
      ThingFS wasTemporallyCompleted = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [now.subtract(const Duration(hours: 60))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 1,
      );

      Set<ThingFS> allThings = {
        withoutDependency,
        withFullyCompletedDependency,
        withDeletedDependency,
        withMissingDependency,
        withUncompletedDependency,
        withTemporallyFinishedDependency,
        withPastTemporallyFinishedDependency,
        uncompletedDependency,
        fullyCompletedDependency,
        deletedDependency,
        temporallyCompletedDependency,
        wasTemporallyCompleted,
      };

      // Add dependencies
      withUncompletedDependency = withUncompletedDependency.copyWith(
        dependencies: {Dependency.ofThing(uncompletedDependency, FinishedStatus.temporallyFinished)},
      );
      withMissingDependency = withMissingDependency.copyWith(dependencies: {Dependency.ofThing(dummy(), FinishedStatus.temporallyFinished)});
      withFullyCompletedDependency = withFullyCompletedDependency.copyWith(
        dependencies: {Dependency.ofThing(fullyCompletedDependency, FinishedStatus.fullyFinished)},
      );
      withDeletedDependency = withDeletedDependency.copyWith(
        dependencies: {Dependency.ofThing(deletedDependency, FinishedStatus.temporallyFinished)},
      );
      withTemporallyFinishedDependency = withTemporallyFinishedDependency.copyWith(
        dependencies: {Dependency.ofThing(temporallyCompletedDependency, FinishedStatus.temporallyFinished)},
      );
      withPastTemporallyFinishedDependency = withPastTemporallyFinishedDependency.copyWith(
        dependencies: {Dependency.ofThing(wasTemporallyCompleted, FinishedStatus.temporallyFinished)},
      );

      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withoutDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withFullyCompletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withDeletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withMissingDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withUncompletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withTemporallyFinishedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withPastTemporallyFinishedDependency,
        otherThings: allThings,
      );
    });

    test("Exclude Things with requirements that are not completed (required to be fully finished)", () {
      ThingFS dummy({DateTime? completedDate, DateTime? deletionDate}) =>
          ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], deletionDate: deletionDate);

      // Things with requirements (dependants)
      ThingFS withoutDependency = dummy();
      ThingFS withFullyCompletedDependency = dummy();
      ThingFS withDeletedDependency = dummy();
      ThingFS withMissingDependency = dummy();
      ThingFS withUncompletedDependency = dummy();
      ThingFS withTemporallyFinishedDependency = dummy();
      ThingFS withPastTemporallyFinishedDependency = dummy();

      // Things as dependencies (required)
      ThingFS uncompletedDependency = dummy();
      ThingFS fullyCompletedDependency = dummy(completedDate: now);
      ThingFS deletedDependency = dummy(deletionDate: now.subtract(const Duration(days: 1)));
      ThingFS temporallyCompletedDependency = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [now.subtract(const Duration(hours: 1))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 1,
      );
      ThingFS wasTemporallyCompleted = ThingFS(
        id: id(),
        groupId: id(),
        completionDates: [now.subtract(const Duration(hours: 60))],
        repetitionsUnit: TimePeriod.day,
        repetitions: 1,
      );

      Set<ThingFS> allThings = {
        withoutDependency,
        withFullyCompletedDependency,
        withDeletedDependency,
        withMissingDependency,
        withUncompletedDependency,
        withTemporallyFinishedDependency,
        withPastTemporallyFinishedDependency,
        uncompletedDependency,
        fullyCompletedDependency,
        deletedDependency,
        temporallyCompletedDependency,
        wasTemporallyCompleted,
      };

      // Add dependencies
      withUncompletedDependency = withUncompletedDependency.copyWith(
        dependencies: {Dependency.ofThing(uncompletedDependency, FinishedStatus.fullyFinished)},
      );
      withMissingDependency = withMissingDependency.copyWith(dependencies: {Dependency.ofThing(dummy(), FinishedStatus.fullyFinished)});
      withFullyCompletedDependency = withFullyCompletedDependency.copyWith(
        dependencies: {Dependency.ofThing(fullyCompletedDependency, FinishedStatus.fullyFinished)},
      );
      withDeletedDependency = withDeletedDependency.copyWith(dependencies: {Dependency.ofThing(deletedDependency, FinishedStatus.fullyFinished)});
      withTemporallyFinishedDependency = withTemporallyFinishedDependency.copyWith(
        dependencies: {Dependency.ofThing(temporallyCompletedDependency, FinishedStatus.fullyFinished)},
      );
      withPastTemporallyFinishedDependency = withPastTemporallyFinishedDependency.copyWith(
        dependencies: {Dependency.ofThing(wasTemporallyCompleted, FinishedStatus.fullyFinished)},
      );

      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withoutDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withFullyCompletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withDeletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withMissingDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withUncompletedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withTemporallyFinishedDependency,
        otherThings: allThings,
      );
      testStatus(
        blocked: true,
        impossibleToDo: false,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withPastTemporallyFinishedDependency,
        otherThings: allThings,
      );
    });

    // ========================================================================
    // Explicit tests for dependency finished status scenarios
    // ========================================================================

    group("Dependency finished status - temporallyFinished criteria", () {
      test("Temporally finished dependency is non-blocking", () {
        // Dependency: a routine task that is temporally finished (completed for this period)
        ThingFS temporallyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(hours: 1))],
          repetitionsUnit: TimePeriod.day,
          repetitions: 1,
        );
        // Main thing depends on temporallyFinishedDependency being temporally finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(temporallyFinishedDependency, FinishedStatus.temporallyFinished)});

        testStatus(
          blocked: false,
          impossibleToDo: false,
          readyToDo: true,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {temporallyFinishedDependency},
        );
      });

      test("Fully finished dependency is non-blocking", () {
        // Dependency: a one-time task that is fully finished (completed once, total)
        ThingFS fullyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(hours: 1))],
          repetitionsUnit: TimePeriod.total,
          repetitions: 1,
        );
        // Main thing depends on fullyFinishedDependency being temporally finished
        // (fully finished also satisfies temporally finished)
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(fullyFinishedDependency, FinishedStatus.temporallyFinished)});

        testStatus(
          blocked: false,
          impossibleToDo: false,
          readyToDo: true,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {fullyFinishedDependency},
        );
      });

      test("NOT temporally finished dependency is blocking", () {
        // Dependency: a routine task that is NOT temporally finished (needs more completions today)
        ThingFS notTemporallyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [], // No completions yet
          repetitionsUnit: TimePeriod.day,
          repetitions: 1,
        );
        // Main thing depends on notTemporallyFinishedDependency being temporally finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(notTemporallyFinishedDependency, FinishedStatus.temporallyFinished)});

        testStatus(
          blocked: true,
          impossibleToDo: false,
          readyToDo: false,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {notTemporallyFinishedDependency},
        );
      });

      test("Past temporally finished (no longer finished) dependency is blocking", () {
        // Dependency: a routine task that WAS temporally finished but the period has passed
        ThingFS expiredTemporallyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(hours: 60))], // Completed 60 hours ago
          repetitionsUnit: TimePeriod.day,
          repetitions: 1,
        );
        // Main thing depends on expiredTemporallyFinishedDependency being temporally finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(expiredTemporallyFinishedDependency, FinishedStatus.temporallyFinished)});

        testStatus(
          blocked: true,
          impossibleToDo: false,
          readyToDo: false,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {expiredTemporallyFinishedDependency},
        );
      });
    });

    group("Dependency finished status - fullyFinished criteria", () {
      test("Fully finished dependency is non-blocking", () {
        // Dependency: a one-time task that is fully finished
        ThingFS fullyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(hours: 1))],
          repetitionsUnit: TimePeriod.total,
          repetitions: 1,
        );
        // Main thing requires dependency to be fully finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(fullyFinishedDependency, FinishedStatus.fullyFinished)});

        testStatus(
          blocked: false,
          impossibleToDo: false,
          readyToDo: true,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {fullyFinishedDependency},
        );
      });

      test("Temporally finished (but not fully) dependency is blocking", () {
        // Dependency: a routine task that is only temporally finished, not fully finished
        ThingFS temporallyButNotFullyFinished = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(hours: 1))],
          repetitionsUnit: TimePeriod.day,
          repetitions: 1,
        );
        // Main thing requires dependency to be FULLY finished (not just temporally)
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(temporallyButNotFullyFinished, FinishedStatus.fullyFinished)});

        testStatus(
          blocked: true,
          impossibleToDo: false,
          readyToDo: false,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {temporallyButNotFullyFinished},
        );
      });

      test("NOT fully finished dependency is blocking", () {
        // Dependency: a one-time task that is NOT fully finished
        ThingFS notFullyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [], // No completions yet
          repetitionsUnit: TimePeriod.total,
          repetitions: 1,
        );
        // Main thing requires dependency to be fully finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(notFullyFinishedDependency, FinishedStatus.fullyFinished)});

        testStatus(
          blocked: true,
          impossibleToDo: false,
          readyToDo: false,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {notFullyFinishedDependency},
        );
      });

      test("Partially finished (needs more total completions) dependency is blocking", () {
        // Dependency: a task that needs 3 total completions but only has 2
        ThingFS partiallyFinishedDependency = ThingFS(
          id: id(),
          groupId: id(),
          completionDates: [now.subtract(const Duration(days: 2)), now.subtract(const Duration(days: 1))],
          repetitionsUnit: TimePeriod.total,
          repetitions: 3, // Needs 3, only has 2
        );
        // Main thing requires dependency to be fully finished
        ThingFS mainThing = ThingFS(id: id(), groupId: id());
        mainThing = mainThing.copyWith(dependencies: {Dependency.ofThing(partiallyFinishedDependency, FinishedStatus.fullyFinished)});

        testStatus(
          blocked: true,
          impossibleToDo: false,
          readyToDo: false,
          temporallyFinished: false,
          finished: false,
          thing: mainThing,
          otherThings: {partiallyFinishedDependency},
        );
      });
    });
  });

  group("needs", () {
    test("Exclude Things with unmet needs", () {
      ThingFS withoutNeeds = ThingFS(id: id(), groupId: id());
      testStatus(blocked: false, impossibleToDo: false, readyToDo: true, temporallyFinished: false, finished: false, thing: withoutNeeds);

      String groupId = id();
      String needId = id();
      ThingFS withUnmetNeeds = ThingFS(id: id(), groupId: groupId, needs: {needId});
      testStatus(
        blocked: false,
        impossibleToDo: true,
        readyToDo: false,
        temporallyFinished: false,
        finished: false,
        thing: withUnmetNeeds,
        unmetNeeds: {
          groupId: {needId},
        },
      );

      String groupId2 = id();
      String needId2 = id();
      ThingFS withMetNeeds = ThingFS(id: id(), groupId: groupId2, needs: {needId2});
      // Need is in a different group, so it's met for this Thing's group
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withMetNeeds,
        unmetNeeds: {
          id(): {id()},
        },
      );
      testStatus(
        blocked: false,
        impossibleToDo: false,
        readyToDo: true,
        temporallyFinished: false,
        finished: false,
        thing: withMetNeeds,
        unmetNeeds: {},
      );
    });
  });
}
