import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/constants.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:uuid/uuid.dart";

void main() {
  const Uuid uuid = Uuid();
  final DateTime now = DateTime(2000, 10, 10, 10); // Use this to avoid differences in test runs
  String id() => uuid.v1();

  group("Prioritization", () {
    //// **** //// HELPERS //// **** ////

    void algorithmSortTester({required List<ThingFS> thingsInOrder, Set<ThingFS> otherThings = const {}, Set<DependencyFS> dependencies = const {}, UserFS user = const UserFS(), DateTime? date}) {
      date ??= now;
      Set<ThingFS> remaining = {...otherThings, ...thingsInOrder};
      for (int i = 0; i < thingsInOrder.length - 1; i++) {
        ThingFS? bestThing = PrioritizationAlgorithm.getBest(allThings: remaining, allDependencies: dependencies, user: user, date: date);
        Debug.log("Checking element with index '$i'. Expected indices: [0, ${thingsInOrder.length - 1}] including both.");
        expect(bestThing, thingsInOrder[i]);
        remaining.remove(bestThing);
      }
    }

    void algorithmExclusionTester({required ThingFS thingToBeExcluded, Set<ThingFS> otherThings = const {}, Set<DependencyFS> dependencies = const {}, UserFS user = const UserFS(), DateTime? date}) {
      date ??= now;
      ThingFS? bestThing = PrioritizationAlgorithm.getBest(allThings: {thingToBeExcluded, ...otherThings}, allDependencies: dependencies, user: user, date: date);
      expect(bestThing == null, true);
    }

    void algorithmInclusionTester({required ThingFS thingToBeIncluded, Set<ThingFS> otherThings = const {}, Set<DependencyFS> dependencies = const {}, UserFS user = const UserFS(), DateTime? date}) {
      date ??= now;
      ThingFS? bestThing = PrioritizationAlgorithm.getBest(allThings: {thingToBeIncluded, ...otherThings}, allDependencies: dependencies, user: user, date: date);
      expect(bestThing != null, true);
    }

    //// **** //// ACTUAL TESTS //// **** ////

    // --- // Exclusions // --- //

    test("Exclude deleted Things", () {
      algorithmExclusionTester(thingToBeExcluded: ThingFS(id: id(), groupId: id(), deletionDate: now));
    });

    test("Exclude completed Things", () {
      algorithmExclusionTester(thingToBeExcluded: ThingFS(id: id(), groupId: id(), completionDates: [now]));
    });

    test("Exclude Things that are in the waiting period", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS thing;

      // Wait minutes
      thing = ThingFS(id: id(), groupId: id(), wait: 10, waitUnit: TimePeriod.minute, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 15)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 25)));

      // Wait hours
      thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 15)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(hours: 3, minutes: 25)));

      // Wait Days
      thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.day, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(hours: 40)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(hours: 50)));

      // Wait Weeks
      thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.week, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 13)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 15)));

      // Wait Month --> Waiting for the same day (month number) after +25 days from the completion date
      DateTime feb = DateTime(2000, 02, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime march = DateTime(2000, 03, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.month, completionDates: [feb.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: feb.add(const Duration(days: 27)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: march.add(const Duration(minutes: 11)));

      // Wait Month (full month)
      DateTime may = DateTime(2000, 05, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime june = DateTime(2000, 06, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.month, completionDates: [may.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: june);
      algorithmInclusionTester(thingToBeIncluded: thing, date: june.add(const Duration(minutes: 11)));

      // Wait Month (8 year, long time)
      DateTime dec1 = DateTime(2000, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime dec2 = DateTime(2008, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), wait: 12 * 8, waitUnit: TimePeriod.month, completionDates: [dec1.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: dec2);
      algorithmInclusionTester(thingToBeIncluded: thing, date: dec2.add(const Duration(minutes: 11)));

      // Wait Year
      DateTime zero = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime one = DateTime(2001, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.year, completionDates: [zero.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: one);
      algorithmInclusionTester(thingToBeIncluded: thing, date: one.add(const Duration(minutes: 11)));

      // Wait year (10 years, long time)
      DateTime ten = DateTime(2010, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime twenty = DateTime(2020, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(id: id(), groupId: id(), wait: 10, waitUnit: TimePeriod.year, completionDates: [ten.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      algorithmExclusionTester(thingToBeExcluded: thing, date: twenty);
      algorithmInclusionTester(thingToBeIncluded: thing, date: twenty.add(const Duration(minutes: 11)));
    });

    test("Exclude things that have routine dependencies", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS main;
      late ThingFS required;
      late DependencyFS dependency;

      // A requirement should be done first
      main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
      algorithmInclusionTester(thingToBeIncluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
      algorithmExclusionTester(thingToBeExcluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));

      // All work needed for the requirement has been done
      main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
      algorithmInclusionTester(thingToBeIncluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
      algorithmExclusionTester(thingToBeExcluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));

      // Requirement has to wait until next execution
      main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required = ThingFS(id: id(), groupId: id(), wait: 3, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 3);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
      algorithmInclusionTester(thingToBeIncluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
      algorithmExclusionTester(thingToBeExcluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
    });

    test("Exclude Things that have been rejected during this session", () {
      Duration session = const Duration(minutes: 10);
      ThingFS rejectedDuringSession = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((session * 0.5)));
      ThingFS notRejected = ThingFS(id: id(), groupId: id());
      ThingFS rejectedBeforeSession = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((session * 1.5)));

      UserFS user = UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session);
      algorithmInclusionTester(thingToBeIncluded: notRejected, user: user);
      algorithmInclusionTester(thingToBeIncluded: rejectedBeforeSession, user: user);
      algorithmExclusionTester(thingToBeExcluded: rejectedDuringSession, user: user);
    });

    test("Exclude Things that have been rejected less than 15 minutes ago", () {
      Duration limit = const Duration(minutes: 15);
      ThingFS rejectedWithinLimit = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((limit * 0.95)));
      ThingFS notRejected = ThingFS(id: id(), groupId: id());
      ThingFS rejectedBeforeLimit = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((limit * 1.05)));

      // Session finished
      UserFS user = UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(minutes: 10));
      algorithmInclusionTester(thingToBeIncluded: notRejected, user: user);
      algorithmInclusionTester(thingToBeIncluded: rejectedBeforeLimit, user: user);
      algorithmExclusionTester(thingToBeExcluded: rejectedWithinLimit, user: user);

      // Ongoing session
      Duration session = limit * 0.8;
      user = UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session);
      algorithmInclusionTester(thingToBeIncluded: notRejected, user: user);
      algorithmInclusionTester(thingToBeIncluded: rejectedBeforeLimit, user: user);
      algorithmExclusionTester(thingToBeExcluded: rejectedWithinLimit, user: user);

      // Null session
      algorithmInclusionTester(thingToBeIncluded: notRejected);
      algorithmInclusionTester(thingToBeIncluded: rejectedBeforeLimit);
      algorithmExclusionTester(thingToBeExcluded: rejectedWithinLimit);
    });

    test("Exclude Things with requirements that are not completed", () {
      ThingFS withDependency1 = ThingFS(id: id(), groupId: id());
      ThingFS withDependency2 = ThingFS(id: id(), groupId: id());
      ThingFS withoutDependency = ThingFS(id: id(), groupId: id());
      ThingFS withCompletedDependency = ThingFS(id: id(), groupId: id());
      ThingFS withDeletedDependency = ThingFS(id: id(), groupId: id());
      ThingFS withMissingDependency = ThingFS(id: id(), groupId: id());

      ThingFS dummy({DateTime? completedDate, DateTime? deletionDate}) => ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], deletionDate: deletionDate);
      ThingFS d1 = dummy();
      ThingFS d2 = dummy();
      ThingFS d3 = dummy();
      ThingFS d4 = dummy();
      ThingFS dCompleted = dummy(completedDate: now);
      ThingFS dDeleted = dummy(deletionDate: now);
      // ThingFS dMissing = dummy(); // Should not be included in Things Set

      Set<ThingFS> things = {d1, d2, d3, d4, dCompleted, dDeleted, withDependency1, withDependency2, withoutDependency, withCompletedDependency, withDeletedDependency, withMissingDependency};
      Set<DependencyFS> dependencies = {
        DependencyFS(dependent: withDependency1.asRef(), required: d1.asRef()),
        DependencyFS(dependent: withDependency2.asRef(), required: d2.asRef()),
        DependencyFS(dependent: withMissingDependency.asRef(), required: dummy().asRef()),
        DependencyFS(dependent: withCompletedDependency.asRef(), required: dCompleted.asRef()),
        DependencyFS(dependent: withDeletedDependency.asRef(), required: dDeleted.asRef()),
        DependencyFS(
          dependent: ThingRef(thingId: withoutDependency.id!, groupId: id()), // Wrong group, so [withoutDependency] should be included
          required: d3.asRef(),
        ),
        DependencyFS(
          dependent: d4.asRef(),
          required: withoutDependency.asRef(), // Thing is required for another thing, so [withoutDependency] should be included
        ),
      };

      algorithmInclusionTester(thingToBeIncluded: withoutDependency, otherThings: things, dependencies: dependencies);
      algorithmInclusionTester(thingToBeIncluded: withCompletedDependency, otherThings: things, dependencies: dependencies);
      algorithmInclusionTester(thingToBeIncluded: withDeletedDependency, otherThings: things, dependencies: dependencies);
      algorithmInclusionTester(thingToBeIncluded: withMissingDependency, otherThings: things, dependencies: dependencies);
      algorithmExclusionTester(thingToBeExcluded: withDependency1, otherThings: things, dependencies: dependencies);
      algorithmExclusionTester(thingToBeExcluded: withDependency2, otherThings: things, dependencies: dependencies);
    });

    test("Exclude Things with a startDate after now", () {
      ThingFS dateBefore = ThingFS(id: id(), groupId: id(), startDate: now.subtract(const Duration(seconds: 1)));
      ThingFS dateAfter = ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(seconds: 1)));
      ThingFS noDate = ThingFS(id: id(), groupId: id());

      algorithmExclusionTester(thingToBeExcluded: dateAfter);
      algorithmInclusionTester(thingToBeIncluded: noDate);
      algorithmInclusionTester(thingToBeIncluded: dateBefore);
    });

    test("Exclude Things with a endDate before now only if it should not be done a fixed amount of times", () {
      ThingFS noDate = ThingFS(id: id(), groupId: id());
      algorithmInclusionTester(thingToBeIncluded: noDate);

      ThingFS dateAfterAsDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.total);
      ThingFS dateBeforeAsDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.total);
      algorithmInclusionTester(thingToBeIncluded: dateAfterAsDeadline);
      algorithmInclusionTester(thingToBeIncluded: dateBeforeAsDeadline);

      ThingFS dateAfterAsEndDate = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.day);
      ThingFS dateBeforeAsEndDate = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.day);
      algorithmInclusionTester(thingToBeIncluded: dateAfterAsEndDate);
      algorithmExclusionTester(thingToBeExcluded: dateBeforeAsEndDate);
    });

    test("Exclude Things depending on weekly/hours schedule", () {
      DateTime midDay = now.copyWith(hour: 8); // Ensure no switching of day happens while testing
      int weekdayToday = midDay.weekday;
      int weekdayTomorrow = midDay.add(const Duration(days: 1)).weekday;
      int weekdayYesterday = midDay.subtract(const Duration(days: 1)).weekday;
      ThingFS thingWithout = ThingFS(id: id(), groupId: id());
      ThingFS thingOutSchedule = ThingFS(
          id: id(),
          groupId: id(),
          weeklySchedule: WeeklySchedule(
            [
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 1)))), weekdayToday),
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayTomorrow),
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayYesterday),
            ],
          ));
      ThingFS thingInSchedule = ThingFS(
          id: id(),
          groupId: id(),
          weeklySchedule: WeeklySchedule(
            [
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayTomorrow),
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayToday),
            ],
          ));

      algorithmExclusionTester(thingToBeExcluded: thingOutSchedule, date: midDay);
      algorithmInclusionTester(thingToBeIncluded: thingWithout, date: midDay);
      algorithmInclusionTester(thingToBeIncluded: thingInSchedule, date: midDay);
    });

    test("Exclude Things with duration that exceeds the session duration", () {
      const Duration sessionDuration = Duration(minutes: 25);
      Duration sessionUnder = sessionDuration * 0.5;
      Duration sessionAbove = sessionDuration * 1.5;

      ThingFS minUnder = ThingFS(id: id(), groupId: id(), durationMin: sessionUnder);
      ThingFS minAbove = ThingFS(id: id(), groupId: id(), durationMin: sessionAbove);
      ThingFS minUnderMaxUnder = ThingFS(id: id(), groupId: id(), durationMin: sessionUnder, durationMax: sessionUnder);
      ThingFS minUnderMaxAbove = ThingFS(id: id(), groupId: id(), durationMin: sessionUnder, durationMax: sessionAbove);
      ThingFS minAboveMaxAbove = ThingFS(id: id(), groupId: id(), durationMin: sessionAbove, durationMax: sessionAbove);
      ThingFS maxUnder = ThingFS(id: id(), groupId: id(), durationMax: sessionUnder);
      ThingFS noDuration = ThingFS(id: id(), groupId: id());

      ThingFS minSpeculatedUnderMaxAbove = ThingFS(id: id(), groupId: id(), durationMax: sessionAbove);
      Duration tempMaxDuration = minSpeculatedUnderMaxAbove.durationMax;
      while (minSpeculatedUnderMaxAbove.durationMin.compareTo(sessionDuration) > 0) {
        tempMaxDuration = tempMaxDuration - const Duration(minutes: 1);
        minSpeculatedUnderMaxAbove = ThingFS(id: id(), groupId: id(), durationMax: tempMaxDuration);
      }
      assert(tempMaxDuration.compareTo(sessionDuration) > 0, "The max duration should be greater than the session duration");

      ThingFS minSpeculatedAboveMaxAbove = ThingFS(id: id(), groupId: id(), durationMax: sessionAbove);
      tempMaxDuration = minSpeculatedAboveMaxAbove.durationMax;
      while (minSpeculatedAboveMaxAbove.durationMin.compareTo(sessionDuration) < 0) {
        tempMaxDuration = tempMaxDuration + const Duration(minutes: 1);
        minSpeculatedAboveMaxAbove = ThingFS(id: id(), groupId: id(), durationMax: tempMaxDuration);
      }

      UserFS user = UserFS(sessionStart: now, sessionDuration: sessionDuration);
      algorithmInclusionTester(thingToBeIncluded: minUnder, user: user);
      algorithmInclusionTester(thingToBeIncluded: minUnderMaxUnder, user: user);
      algorithmInclusionTester(thingToBeIncluded: minUnderMaxAbove, user: user);
      algorithmInclusionTester(thingToBeIncluded: maxUnder, user: user);
      algorithmInclusionTester(thingToBeIncluded: minSpeculatedUnderMaxAbove, user: user);
      algorithmInclusionTester(thingToBeIncluded: noDuration, user: user);
      algorithmExclusionTester(thingToBeExcluded: minSpeculatedAboveMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: minAboveMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: minAbove, user: user);

      user = UserFS(sessionStart: now.subtract(sessionDuration * 0.99 /* about to finish */), sessionDuration: sessionDuration);
      algorithmInclusionTester(thingToBeIncluded: noDuration, user: user);
      algorithmExclusionTester(thingToBeExcluded: minUnder, user: user);
      algorithmExclusionTester(thingToBeExcluded: minUnderMaxUnder, user: user);
      algorithmExclusionTester(thingToBeExcluded: minUnderMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: maxUnder, user: user);
      algorithmExclusionTester(thingToBeExcluded: minSpeculatedUnderMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: minSpeculatedAboveMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: minAboveMaxAbove, user: user);
      algorithmExclusionTester(thingToBeExcluded: minAbove, user: user);
    });

    // --- // Inclusions // --- //

    test("Include all if session duration is not set", () {
      ThingFS a = ThingFS(id: id(), groupId: id(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
      ThingFS b = ThingFS(id: id(), groupId: id(), durationMax: const Duration(hours: 3));
      ThingFS c = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 35));

      UserFS user = const UserFS(sessionDuration: null);
      algorithmInclusionTester(thingToBeIncluded: a, user: user);
      algorithmInclusionTester(thingToBeIncluded: b, user: user);
      algorithmInclusionTester(thingToBeIncluded: c, user: user);
    });

    test("Include all if if session finished", () {
      ThingFS a = ThingFS(id: id(), groupId: id(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
      ThingFS b = ThingFS(id: id(), groupId: id(), durationMax: const Duration(hours: 3));
      ThingFS c = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 35));

      UserFS user = UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(microseconds: 0));
      algorithmInclusionTester(thingToBeIncluded: a, user: user);
      algorithmInclusionTester(thingToBeIncluded: b, user: user);
      algorithmInclusionTester(thingToBeIncluded: c, user: user);
    });

    test("Include repetitive things after the repetition period ends", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS thing;

      // Daily task
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(hours: 23)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));

      // Weekly task
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 1);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 3, minutes: 1)));

      // Monthly task
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 1);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 29, minutes: 1)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 31, minutes: 1)));

      // Yearly task
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 1);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 363, minutes: 1)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 366, minutes: 1)));

      // 2 repetitions per day
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.day, repetitions: 2);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 40)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));

      // 2 repetitions per week
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 2);
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.week, repetitions: 2);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 40)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 7, minutes: 1)));

      // 2 repetitions per month
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 2);
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
      thing = ThingFS(
          id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 18, minutes: 30))], repetitionsUnit: TimePeriod.month, repetitions: 2);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 18, minutes: 40)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 31, minutes: 1)));

      // 2 repetitions per year
      thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 2);
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
      thing = ThingFS(
          id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 365, minutes: 30))], repetitionsUnit: TimePeriod.year, repetitions: 2);
      algorithmExclusionTester(thingToBeExcluded: thing, date: today.add(const Duration(days: 365, minutes: 40)));
      algorithmInclusionTester(thingToBeIncluded: thing, date: today.add(const Duration(days: 366, minutes: 1)));
    });

    // --- // Sorting // --- //

    test("First are Things with higher priority", () {
      ThingFS urgent = ThingFS(id: id(), groupId: id(), priority: 1);
      ThingFS mandatory = ThingFS(id: id(), groupId: id(), priority: 0.5);
      ThingFS optional = ThingFS(id: id(), groupId: id(), priority: 0);

      algorithmSortTester(thingsInOrder: [urgent, mandatory, optional]);
    });

    test("First are Things with closer deadline", () {
      ThingFS passedDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(minutes: 10)));
      ThingFS veryClose = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(minutes: 10)));
      ThingFS furtherDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(minutes: 15)));
      ThingFS noDeadlineBecauseItsRoutine = ThingFS(id: id(), groupId: id(), repetitionsUnit: TimePeriod.day, finishDate: now.add(const Duration(minutes: 5)));
      ThingFS noDeadlineSet = ThingFS(id: id(), groupId: id());

      algorithmSortTester(thingsInOrder: [passedDeadline, veryClose, furtherDeadline, noDeadlineBecauseItsRoutine]);
      algorithmSortTester(thingsInOrder: [veryClose, furtherDeadline, noDeadlineSet]);
    });

    test("First are Things with longer duration", () {
      const int interval = 5;
      Duration short = const Duration(minutes: interval * 0); // 0
      Duration medium = const Duration(minutes: interval * 2); // 10
      Duration long = const Duration(minutes: interval * 4); // 20

      ThingFS shortToMedium = ThingFS(id: id(), groupId: id(), name: "b", durationMin: short, durationMax: medium); // Avg. 5
      ThingFS mediumToLong = ThingFS(id: id(), groupId: id(), name: "f", durationMin: medium, durationMax: long); // Avg. 15
      ThingFS longToLong = ThingFS(id: id(), groupId: id(), name: "i", durationMin: long, durationMax: long); // Avg. 20

      algorithmSortTester(thingsInOrder: [
        longToLong,
        mediumToLong,
        shortToMedium /*, nullAndLong, shortAndNull*/
      ]);
    });

    test("First are Things with longer time since last rejection", () {
      ThingFS notRejected = ThingFS(id: id(), groupId: id(), lastRejection: null);
      ThingFS a = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 5)));
      ThingFS b = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 3)));
      ThingFS c = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 1)));

      algorithmSortTester(thingsInOrder: [notRejected, a, b, c]);
    });

    // --- // Sorting Order (importance of properties) // --- //

    test("Sort first by priority than by deadline", () {
      ThingFS urgent = ThingFS(id: id(), groupId: id(), priority: 1);
      ThingFS mandatory = ThingFS(id: id(), groupId: id(), priority: 0.5);
      ThingFS optional = ThingFS(id: id(), groupId: id(), priority: 0);
      ThingFS shortDeadline = optional.copyWith(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      ThingFS longDeadline = optional.copyWith(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 10)));

      algorithmSortTester(thingsInOrder: [urgent, mandatory, shortDeadline, longDeadline]);
    });

    test("Sort first by deadline than by duration", () {
      ThingFS shortDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      ThingFS midDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 100)));
      ThingFS longDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1000)));
      ThingFS shortDuration = longDeadline.copyWith(id: id(), groupId: id(), durationMin: const Duration(minutes: 0), durationMax: const Duration(minutes: 5));
      ThingFS longDuration = longDeadline.copyWith(id: id(), groupId: id(), durationMin: const Duration(minutes: 500), durationMax: const Duration(minutes: 600));

      algorithmSortTester(thingsInOrder: [shortDeadline, midDeadline, longDuration, shortDuration]);
    });

    //***// From here the the properties have "averaged weight". They don't go on linearly like before.
    // With the previous tests before, if a comparison was equal, the user would go on to the next comparison
    // With this tests the results are averaged and then a final decision is made depending on the average of all comparisons
    // SUMMARY: All of the properties have the same importance and are all compared together after "duration", if duration is equal

    test("Sort first by duration than by time since last rejection", () {
      ThingFS longDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 50), durationMax: const Duration(minutes: 60));
      ThingFS midDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 25), durationMax: const Duration(minutes: 30));
      ThingFS shortDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 0), durationMax: const Duration(minutes: 5));
      ThingFS longTimeSinceRejection = shortDuration.copyWith(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 10)));
      ThingFS shortTimeSinceRejection = shortDuration.copyWith(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(minutes: 10)));

      algorithmSortTester(thingsInOrder: [longDuration, midDuration, longTimeSinceRejection, shortTimeSinceRejection]);
    });

    // example (of another "averaged weight property"):
    // test("Sort first by duration than by time since last repetitions", () {
    //   ThingFS longDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 50), durationMax: const Duration(minutes: 60));
    //   ThingFS midDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 25), durationMax: const Duration(minutes: 30));
    //   ThingFS shortDuration = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 0), durationMax: const Duration(minutes: 5));
    //   ThingFS fewRep = shortDuration.copyWith(id: id(), groupId: id(), repetitions: 1);
    //   ThingFS manyRep = shortDuration.copyWith(id: id(), groupId: id(), repetitions: 10);
    //
    //   algorithmSortTester(thingsInOrder: [longDuration, midDuration, manyRep, fewRep]);
    // });
  });

  group("Schedule algorithm", () {
    // test("Exclude things that are too long", () {
    //   Duration sessionDuration = const Duration(minutes: 30);
    //   ThingFS urgentLong = ThingFS(id: id(), groupId: id(), priority: 1, durationMin: sessionDuration * 1.2, durationMax: sessionDuration * 1.2);
    //   ThingFS optionalShort = ThingFS(id: id(), groupId: id(), priority: 0, durationMin: sessionDuration * 0.1, durationMax: sessionDuration * 0.1);
    //
    //   Set<ThingFS> things = {urgentLong, optionalShort};
    //   List<ThingFS> result = PrioritizationAlgorithm.getScheduled(thingsToSchedule: things, allDependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));
    //
    //   expect(result[0], optionalShort);
    //   expect(result.length, 1);
    // });

    // test("First are Things with higher priority", () {
    //   Duration sessionDuration = const Duration(minutes: 90);
    //   Duration durShort = const Duration(minutes: 0);
    //   ThingFS mandatoryMid = ThingFS(id: id(), groupId: id(), priority: 0.5, durationMin: sessionDuration * 0.2 - durShort, durationMax: sessionDuration * 0.2 + durShort);
    //   ThingFS urgentShort = ThingFS(id: id(), groupId: id(), priority: 1, durationMin: sessionDuration * 0.1 - durShort, durationMax: sessionDuration * 0.1 + durShort);
    //   ThingFS optionalShort = ThingFS(id: id(), groupId: id(), priority: 0, durationMin: sessionDuration * 0.1 - durShort, durationMax: sessionDuration * 0.1 + durShort);
    //
    //   Set<ThingFS> things = {mandatoryMid, urgentShort, optionalShort};
    //   List<ThingFS> result = PrioritizationAlgorithm.getScheduled(thingsToSchedule: things, allDependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));
    //
    //   expect(result.length, 3);
    //   expect(result[0], urgentShort);
    //   expect(result[1], mandatoryMid);
    //   expect(result[2], optionalShort);
    // });

    test("Take into account the time at which a Thing will finish to get the next thing", () {
      Duration sessionDuration = const Duration(days: 1);
      ThingFS notPossible = ThingFS(id: id(), groupId: id(), startDate: now.add(sessionDuration * 2), priority: 1, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS veryDelayed =
          ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(hours: 2, minutes: 4)), priority: 1, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS aBitDelayed =
          ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(hours: 1, minutes: 4)), priority: 0.5, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS lowPriority =
          ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(minutes: 5)), priority: 0, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS instant = ThingFS(id: id(), groupId: id(), startDate: null, priority: 0, durationMin: const Duration(seconds: 1), durationMax: const Duration(seconds: 2));

      Set<ThingFS> things = {instant, lowPriority, aBitDelayed, veryDelayed, notPossible};
      List<ThingFS> result = PrioritizationAlgorithm.getScheduled(thingsToSchedule: things, allDependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));

      expect(result.length, 4);
      expect(result[0], instant);
      expect(result[1], lowPriority);
      expect(result[2], aBitDelayed);
      expect(result[3], veryDelayed);
      expect(result.contains(notPossible), false);
    });
  });
}
