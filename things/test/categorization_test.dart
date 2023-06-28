import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/constants.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

void main() {
  const Uuid uuid = Uuid();
  final DateTime now = DateTime(2000, 10, 10, 10); // Use this to avoid differences in test runs
  String id() => uuid.v1();
  LoggedUserProvider(); // Initialize logged user provider to be able to call its instance during tests

  void testStatus({UserFS? user, required bool blocked, required bool notStarted, required bool partiallyDone, required bool finished, required ThingFS thing}) {
    user ??= const UserFS();

    // Readiness tests
    Debug.log("Blocked test ");
    expect(thing.blocked(date: now, user: user), blocked);
    // Not necessary since it is automatically tested by the blocked test
    // Debug.log("Ready to do test ");
    // expect(thing.readyToDo(date: now, user: user), !blocked);

    // Completion status tests
    Debug.log("Not started test ");
    expect(thing.notStarted(date: now, user: user), notStarted);
    Debug.log("Partially done test ");
    expect(thing.partiallyDone(date: now, user: user), partiallyDone);
    Debug.log("Finished test ");
    expect(thing.finished(date: now, user: user), finished);
  }

  group("startDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(days: 1)));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), startDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });
  });

  group("finishDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });
  });

  group("completionDates", () {
    test("Empty", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: []);
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("One", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: [now]);
      testStatus(blocked: true, notStarted: false, partiallyDone: false, finished: true, thing: thing);
    });
  });

  group("deletionDate", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), deletionDate: now.add(const Duration(days: 1)));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("Before now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), deletionDate: now.subtract(const Duration(days: 1)));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });
  });

  group("weeklySchedule", () {
    test("now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), weeklySchedule: WeeklySchedule([WeekSchedule.only(DayTimeFrame(start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))), end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10)))), now.weekday)]));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("tomorrow", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), weeklySchedule: WeeklySchedule([WeekSchedule.only(DayTimeFrame(start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))), end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10)))), now.add(const Duration(days: 1)).weekday)]));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("yesterday", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), weeklySchedule: WeeklySchedule([WeekSchedule.only(DayTimeFrame(start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10))), end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10)))), now.subtract(const Duration(days: 1)).weekday)]));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("later", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), weeklySchedule: WeeklySchedule([WeekSchedule.only(DayTimeFrame(start: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))), end: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 20)))), now.weekday)]));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("earlier", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), weeklySchedule: WeeklySchedule([WeekSchedule.only(DayTimeFrame(start: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 20))), end: TimeOfDay.fromDateTime(now.subtract(const Duration(minutes: 10)))), now.weekday)]));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

  });

  group("lastRejection", () {
    test("After now", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.add(const Duration(minutes: 1)));
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("A short time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(minutes: 1)));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("A long time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 10)));
      testStatus(blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });
  });

  group("duration", () {
    test("short", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 1), durationMax: const Duration(minutes: 2));
      UserFS user = UserFS(sessionDuration: const Duration(minutes: 10), sessionStart: now);
      testStatus(user: user, blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("long", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 20));
      UserFS user = UserFS(sessionDuration: const Duration(minutes: 1), sessionStart: now);
      testStatus(user: user, blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("in range", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 20));
      UserFS user = UserFS(sessionDuration: const Duration(minutes: 15), sessionStart: now);
      // TODO: Decide if it should be blocked or not
      testStatus(user: user, blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("not enough time", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 10), durationMax: const Duration(minutes: 15));
      UserFS user = UserFS(sessionDuration: const Duration(minutes: 20), sessionStart: now.subtract(const Duration(minutes: 16)));
      testStatus(user: user, blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("session finished", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 40));
      UserFS user = UserFS(sessionDuration: const Duration(hours: 1), sessionStart: now.subtract(const Duration(minutes: 45)));
      testStatus(user: user, blocked: true, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });
  });

  group("repetitions", () {
    test("not started - total", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2);
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("partially completed - total", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, completionDates: [now.subtract(const Duration(minutes: 10))]);
      testStatus(blocked: false, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });

    test("fully completed - total", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, completionDates: [now.subtract(const Duration(minutes: 10)), now.subtract(const Duration(minutes: 20))]);
      testStatus(blocked: true, notStarted: false, partiallyDone: false, finished: true, thing: thing);
    });

    test("not started - daily", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day);
      testStatus(blocked: false, notStarted: true, partiallyDone: false, finished: false, thing: thing);
    });

    test("partially completed - daily", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(const Duration(minutes: 10))]);
      testStatus(blocked: false, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });

    test("fully completed - daily", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(const Duration(minutes: 10)), now.subtract(const Duration(minutes: 20))]);
      testStatus(blocked: true, notStarted: false, partiallyDone: false, finished: true, thing: thing);
    });

    test("partially completed yesterday - daily", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(const Duration(days: 1, minutes: 10))]);
      testStatus(blocked: false, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });

    test("fully completed yesterday - daily", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(const Duration(days: 1, minutes: 10)), now.subtract(const Duration(days: 1, minutes: 20))]);
      testStatus(blocked: false, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });

  });

  group("wait", () {
    test("completed long time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, wait: 30, waitUnit: TimePeriod.minute, completionDates: [now.subtract(const Duration(days: 10))]);
      testStatus(blocked: false, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });

    test("completed short time ago", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 2, wait: 30, waitUnit: TimePeriod.minute, completionDates: [now.subtract(const Duration(minutes: 10))]);
      testStatus(blocked: true, notStarted: false, partiallyDone: true, finished: false, thing: thing);
    });
  });
}
