// import "package:flutter/material.dart";
// import "package:flutter_test/flutter_test.dart";
// import "package:things/languages_values.dart";
// import "package:things/feature/thing/model/thing_reference.dart";
// import "package:things/flutter_essentials/library.dart";
// import "package:things/prioritization_algorithm.dart";
// import "package:things/feature/dependency/model/dependency_fs.dart";
// import "package:things/feature/thing/model/thing_fs.dart";
// import "package:things/feature/user/model/user_fs.dart";
// import "package:uuid/uuid.dart";

void main() {

//   const Uuid uuid = Uuid();
//   final DateTime now = DateTime(2000, 10, 10, 10); // Use this to avoid differences in test runs
//   String id() => uuid.v1();
//   // LoggedUserProvider(); // Initialize logged user provider to be able to call its instance during tests
//
//   group("Selection (exclusions and inclusions by state)", () {
//
//     void exclusionTest(
//         {required ThingFS thingToBeExcluded,
//         Set<ThingFS> otherThings = const {},
//         Set<DependencyFS> dependencies = const {},
//         UserFS user = const UserFS(),
//         DateTime? date,
//         bool includeOnlyThoseThatCanBeDoneAtGivenDate = true}) {
//       date ??= now;
//       Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
//           thingsToFilter: {thingToBeExcluded},
//           allThings: {thingToBeExcluded, ...otherThings},
//           allDependencies: dependencies,
//           user: user,
//           date: date,
//           includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate);
//       expect(includedThings.contains(thingToBeExcluded), false);
//     }
//
//
//     void inclusionTest(
//         {required ThingFS thingToBeIncluded,
//         Set<ThingFS> otherThings = const {},
//         Set<DependencyFS> dependencies = const {},
//         UserFS user = const UserFS(),
//         DateTime? date,
//         bool includeOnlyThoseThatCanBeDoneAtGivenDate = true}) {
//       date ??= now;
//       Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
//           thingsToFilter: {thingToBeIncluded},
//           allThings: {thingToBeIncluded, ...otherThings},
//           allDependencies: dependencies,
//           user: user,
//           date: date,
//           includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate);
//       expect(includedThings.contains(thingToBeIncluded), true);
//     }
//
//     // --- // Exclusions // --- //
//
//     test("Exclude deleted Things", () {
//       exclusionTest(thingToBeExcluded: ThingFS(id: id(), groupId: id(), deletionDate: now.subtract(const Duration(minutes: 1))));
//     });
//
//     test("Exclude completed Things", () {
//       exclusionTest(thingToBeExcluded: ThingFS(id: id(), groupId: id(), completionDates: [now]));
//     });
//
//     test("Exclude Things that are in the waiting period", () {
//       DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       late ThingFS thing;
//
//       // Wait minutes
//       thing = ThingFS(id: id(), groupId: id(), wait: 10, waitUnit: TimePeriod.minute, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 15)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 25)));
//
//       // Wait hours
//       thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 15)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(hours: 3, minutes: 25)));
//
//       // Wait Days
//       thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.day, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(hours: 40)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(hours: 50)));
//
//       // Wait Weeks
//       thing = ThingFS(id: id(), groupId: id(), wait: 2, waitUnit: TimePeriod.week, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 13)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 15)));
//
//       // Wait Month --> Waiting for the same day (month number) after +25 days from the completion date
//       DateTime feb = DateTime(2000, 02, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
//       DateTime march = DateTime(2000, 03, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
//       thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.month, completionDates: [feb.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: feb.add(const Duration(days: 27)));
//       inclusionTest(thingToBeIncluded: thing, date: march.add(const Duration(minutes: 11)));
//
//       // Wait Month (full month)
//       DateTime may = DateTime(2000, 05, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
//       DateTime june = DateTime(2000, 06, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
//       thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.month, completionDates: [may.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: june);
//       inclusionTest(thingToBeIncluded: thing, date: june.add(const Duration(minutes: 11)));
//
//       // Wait Month (8 year, long time)
//       DateTime dec1 = DateTime(2000, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       DateTime dec2 = DateTime(2008, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       thing = ThingFS(id: id(), groupId: id(), wait: 12 * 8, waitUnit: TimePeriod.month, completionDates: [dec1.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: dec2);
//       inclusionTest(thingToBeIncluded: thing, date: dec2.add(const Duration(minutes: 11)));
//
//       // Wait Year
//       DateTime zero = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       DateTime one = DateTime(2001, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       thing = ThingFS(id: id(), groupId: id(), wait: 1, waitUnit: TimePeriod.year, completionDates: [zero.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: one.subtract(const Duration(minutes: 11)));
//       inclusionTest(thingToBeIncluded: thing, date: one.add(const Duration(minutes: 11)));
//
//       // Wait year (10 years, long time)
//       DateTime ten = DateTime(2010, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       DateTime twenty = DateTime(2020, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       thing = ThingFS(id: id(), groupId: id(), wait: 10, waitUnit: TimePeriod.year, completionDates: [ten.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       exclusionTest(thingToBeExcluded: thing, date: twenty.subtract(const Duration(minutes: 11)));
//       inclusionTest(thingToBeIncluded: thing, date: twenty.add(const Duration(minutes: 11)));
//     });
//
//     test("Exclude things that have routine dependencies", () {
//       DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       late ThingFS main;
//       late ThingFS required;
//       late DependencyFS dependency;
//
//       // A requirement should be done first
//       main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       required = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);
//       dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
//       inclusionTest(thingToBeIncluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//       exclusionTest(thingToBeExcluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//
//       // All work needed for the requirement has been done
//       main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       required = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);
//       dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
//       inclusionTest(thingToBeIncluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//       exclusionTest(thingToBeExcluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//
//       // Requirement has to wait until next execution
//       main = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
//       required = ThingFS(id: id(), groupId: id(), wait: 3, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 3);
//       dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());
//       inclusionTest(thingToBeIncluded: main, otherThings: {required}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//       exclusionTest(thingToBeExcluded: required, otherThings: {main}, dependencies: {dependency}, date: today.add(const Duration(minutes: 15)));
//     });
//
//     test("Exclude Things that have been rejected during this session", () {
//       Duration session = const Duration(minutes: 10);
//       ThingFS rejectedDuringSession = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((session * 0.5)));
//       ThingFS notRejected = ThingFS(id: id(), groupId: id());
//       ThingFS rejectedBeforeSession = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((session * 1.5)));
//
//       UserFS user = UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session);
//       inclusionTest(thingToBeIncluded: notRejected, user: user);
//       inclusionTest(thingToBeIncluded: rejectedBeforeSession, user: user);
//       exclusionTest(thingToBeExcluded: rejectedDuringSession, user: user);
//     });
//
//     test("Exclude Things that have been rejected less than 15 minutes ago", () {
//       Duration limit = const Duration(minutes: 15);
//       ThingFS rejectedWithinLimit = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((limit * 0.95)));
//       ThingFS notRejected = ThingFS(id: id(), groupId: id());
//       ThingFS rejectedBeforeLimit = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract((limit * 1.05)));
//
//       // Session finished
//       UserFS user = UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(minutes: 10));
//       inclusionTest(thingToBeIncluded: notRejected, user: user);
//       inclusionTest(thingToBeIncluded: rejectedBeforeLimit, user: user);
//       exclusionTest(thingToBeExcluded: rejectedWithinLimit, user: user);
//
//       // Ongoing session
//       Duration session = limit * 0.8;
//       user = UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session);
//       inclusionTest(thingToBeIncluded: notRejected, user: user);
//       inclusionTest(thingToBeIncluded: rejectedBeforeLimit, user: user);
//       exclusionTest(thingToBeExcluded: rejectedWithinLimit, user: user);
//
//       // Null session
//       inclusionTest(thingToBeIncluded: notRejected);
//       inclusionTest(thingToBeIncluded: rejectedBeforeLimit);
//       exclusionTest(thingToBeExcluded: rejectedWithinLimit);
//     });
//
//     test("Exclude Things with requirements that are not started", () {
//       ThingFS withDependencyNotStarted = ThingFS(id: id(), groupId: id());
//       ThingFS withDependencyNotStartedButCompletedBefore = ThingFS(id: id(), groupId: id());
//       ThingFS withCompletedDependency = ThingFS(id: id(), groupId: id());
//
//       ThingFS dummy({DateTime? completedDate, DateTime? startDate}) => ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], startDate: startDate);
//       ThingFS notStarted = dummy(startDate: now.add(const Duration(days: 1)));
//       ThingFS notStartedButCompletedBefore = dummy(completedDate: now.subtract(const Duration(days: 1)), startDate: now.add(const Duration(days: 1)));
//       ThingFS dCompleted = dummy(completedDate: now);
//
//       Set<ThingFS> things = {notStarted, dCompleted, withDependencyNotStarted, withCompletedDependency, withDependencyNotStartedButCompletedBefore, notStartedButCompletedBefore};
//       Set<DependencyFS> dependencies = {
//         DependencyFS(dependent: withDependencyNotStarted.asRef(), required: notStarted.asRef()),
//         DependencyFS(dependent: withDependencyNotStartedButCompletedBefore.asRef(), required: notStartedButCompletedBefore.asRef()),
//         DependencyFS(dependent: withCompletedDependency.asRef(), required: dCompleted.asRef()),
//       };
//
//       inclusionTest(thingToBeIncluded: withCompletedDependency, otherThings: things, dependencies: dependencies);
//       exclusionTest(thingToBeExcluded: withDependencyNotStarted, otherThings: things, dependencies: dependencies);
//       exclusionTest(thingToBeExcluded: withDependencyNotStartedButCompletedBefore, otherThings: things, dependencies: dependencies);
//     });
//
//     test("Exclude Things with requirements that are not completed", () {
//       ThingFS withDependency1 = ThingFS(id: id(), groupId: id());
//       ThingFS withDependency2 = ThingFS(id: id(), groupId: id());
//       ThingFS withoutDependency = ThingFS(id: id(), groupId: id());
//       ThingFS withCompletedDependency = ThingFS(id: id(), groupId: id());
//       ThingFS withDeletedDependency = ThingFS(id: id(), groupId: id());
//       ThingFS withMissingDependency = ThingFS(id: id(), groupId: id());
//
//       ThingFS dummy({DateTime? completedDate, DateTime? deletionDate}) => ThingFS(id: id(), groupId: id(), completionDates: completedDate != null ? [completedDate] : [], deletionDate: deletionDate);
//       ThingFS d1 = dummy();
//       ThingFS d2 = dummy();
//       ThingFS d3 = dummy();
//       ThingFS d4 = dummy();
//       ThingFS dCompleted = dummy(completedDate: now.subtract(const Duration(minutes: 1)));
//       ThingFS dDeleted = dummy(deletionDate: now.subtract(const Duration(minutes: 1)));
//       // ThingFS dMissing = dummy(); // Should not be included in Things Set
//
//       Set<ThingFS> things = {d1, d2, d3, d4, dCompleted, dDeleted, withDependency1, withDependency2, withoutDependency, withCompletedDependency, withDeletedDependency, withMissingDependency};
//       Set<DependencyFS> dependencies = {
//         DependencyFS(dependent: withDependency1.asRef(), required: d1.asRef()),
//         DependencyFS(dependent: withDependency2.asRef(), required: d2.asRef()),
//         DependencyFS(dependent: withMissingDependency.asRef(), required: dummy().asRef()),
//         DependencyFS(dependent: withCompletedDependency.asRef(), required: dCompleted.asRef()),
//         DependencyFS(dependent: withDeletedDependency.asRef(), required: dDeleted.asRef()),
//         DependencyFS(
//           dependent: ThingRef(thingId: withoutDependency.id!, groupId: id()), // Wrong group, so [withoutDependency] should be included
//           required: d3.asRef(),
//         ),
//         DependencyFS(
//           dependent: d4.asRef(),
//           required: withoutDependency.asRef(), // Thing is required for another thing, so [withoutDependency] should be included
//         ),
//       };
//
//       inclusionTest(thingToBeIncluded: withoutDependency, otherThings: things, dependencies: dependencies);
//       inclusionTest(thingToBeIncluded: withCompletedDependency, otherThings: things, dependencies: dependencies);
//       inclusionTest(thingToBeIncluded: withDeletedDependency, otherThings: things, dependencies: dependencies);
//       inclusionTest(thingToBeIncluded: withMissingDependency, otherThings: things, dependencies: dependencies);
//       exclusionTest(thingToBeExcluded: withDependency1, otherThings: things, dependencies: dependencies);
//       exclusionTest(thingToBeExcluded: withDependency2, otherThings: things, dependencies: dependencies);
//     });
//
//     test("Exclude Things with a startDate after now", () {
//       ThingFS dateBefore = ThingFS(id: id(), groupId: id(), startDate: now.subtract(const Duration(seconds: 1)));
//       ThingFS dateAfter = ThingFS(id: id(), groupId: id(), startDate: now.add(const Duration(seconds: 1)));
//       ThingFS noDate = ThingFS(id: id(), groupId: id());
//
//       exclusionTest(thingToBeExcluded: dateAfter);
//       inclusionTest(thingToBeIncluded: noDate);
//       inclusionTest(thingToBeIncluded: dateBefore);
//     });
//
//     test("Exclude Things with a endDate before now only if it should not be done a fixed amount of times", () {
//       ThingFS noDate = ThingFS(id: id(), groupId: id());
//       inclusionTest(thingToBeIncluded: noDate);
//
//       ThingFS dateAfterAsDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.total);
//       ThingFS dateBeforeAsDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.total);
//       inclusionTest(thingToBeIncluded: dateAfterAsDeadline);
//       inclusionTest(thingToBeIncluded: dateBeforeAsDeadline);
//
//       ThingFS dateAfterAsEndDate = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.day);
//       ThingFS dateBeforeAsEndDate = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(seconds: 5)), repetitionsUnit: TimePeriod.day);
//       inclusionTest(thingToBeIncluded: dateAfterAsEndDate);
//       exclusionTest(thingToBeExcluded: dateBeforeAsEndDate);
//     });
//
//     test("Exclude Things depending on weekly/hours schedule", () {
//       DateTime midDay = now.copyWith(hour: 8); // Ensure no switching of day happens while testing
//       int weekdayToday = midDay.weekday;
//       int weekdayTomorrow = midDay.add(const Duration(days: 1)).weekday;
//       int weekdayYesterday = midDay.subtract(const Duration(days: 1)).weekday;
//       ThingFS thingWithout = ThingFS(id: id(), groupId: id());
//       ThingFS thingOutSchedule = ThingFS(
//           id: id(),
//           groupId: id(),
//           weeklySchedule: WeeklySchedule(
//             [
//               WeekSchedule.only(
//                   DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 1)))), weekdayToday),
//               WeekSchedule.only(
//                   DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayTomorrow),
//               WeekSchedule.only(
//                   DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayYesterday),
//             ],
//           ));
//       ThingFS thingInSchedule = ThingFS(
//           id: id(),
//           groupId: id(),
//           weeklySchedule: WeeklySchedule(
//             [
//               WeekSchedule.only(
//                   DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayTomorrow),
//               WeekSchedule.only(
//                   DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayToday),
//             ],
//           ));
//
//       exclusionTest(thingToBeExcluded: thingOutSchedule, date: midDay);
//       inclusionTest(thingToBeIncluded: thingWithout, date: midDay);
//       inclusionTest(thingToBeIncluded: thingInSchedule, date: midDay);
//     });
//
//     test("Exclude Things with duration that exceeds the session duration", () {
//       const Duration sessionDuration = Duration(minutes: 25);
//       Duration sessionUnder = sessionDuration * 0.5;
//       Duration sessionAbove = sessionDuration * 1.5;
//
//       ThingFS minUnderMaxUnder = ThingFS(id: id(), groupId: id(), durationMin: sessionUnder, durationMax: sessionUnder);
//       ThingFS minAboveMaxAbove = ThingFS(id: id(), groupId: id(), durationMin: sessionAbove, durationMax: sessionAbove);
//       ThingFS noDuration = ThingFS(id: id(), groupId: id());
//
//       UserFS user = UserFS(sessionStart: now, sessionDuration: sessionDuration);
//       inclusionTest(thingToBeIncluded: minUnderMaxUnder, user: user);
//       inclusionTest(thingToBeIncluded: noDuration, user: user);
//       exclusionTest(thingToBeExcluded: minAboveMaxAbove, user: user);
//
//       user = UserFS(sessionStart: now.subtract(sessionDuration * 0.99 /* about to finish */), sessionDuration: sessionDuration);
//       inclusionTest(thingToBeIncluded: noDuration, user: user);
//       exclusionTest(thingToBeExcluded: minUnderMaxUnder, user: user);
//       exclusionTest(thingToBeExcluded: minAboveMaxAbove, user: user);
//     });
//
//     // --- // Inclusions // --- //
//
//     test("Include all if session duration is not set", () {
//       ThingFS a = ThingFS(id: id(), groupId: id(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
//       ThingFS b = ThingFS(id: id(), groupId: id(), durationMax: const Duration(hours: 3));
//       ThingFS c = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 35));
//
//       UserFS user = const UserFS(sessionDuration: null);
//       inclusionTest(thingToBeIncluded: a, user: user);
//       inclusionTest(thingToBeIncluded: b, user: user);
//       inclusionTest(thingToBeIncluded: c, user: user);
//     });
//
//     test("Include all if if session finished", () {
//       ThingFS a = ThingFS(id: id(), groupId: id(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
//       ThingFS b = ThingFS(id: id(), groupId: id(), durationMax: const Duration(hours: 3));
//       ThingFS c = ThingFS(id: id(), groupId: id(), durationMin: const Duration(minutes: 35));
//
//       UserFS user = UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(microseconds: 0));
//       inclusionTest(thingToBeIncluded: a, user: user);
//       inclusionTest(thingToBeIncluded: b, user: user);
//       inclusionTest(thingToBeIncluded: c, user: user);
//     });
//
//     test("Include repetitive things after the repetition period ends", () {
//       DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
//       late ThingFS thing;
//
//       // Daily task
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(hours: 23)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));
//
//       // Weekly task
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 1);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 3, minutes: 1)));
//
//       // Monthly task
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 1);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 29, minutes: 1)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 31, minutes: 1)));
//
//       // Yearly task
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 1);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 20)));
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 363, minutes: 1)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 366, minutes: 1)));
//
//       // 2 repetitions per day
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.day, repetitions: 2);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 40)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 1, minutes: 1)));
//
//       // 2 repetitions per week
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 2);
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.week, repetitions: 2);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(minutes: 40)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 7, minutes: 1)));
//
//       // 2 repetitions per month
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 2);
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
//       thing = ThingFS(
//           id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 18, minutes: 30))], repetitionsUnit: TimePeriod.month, repetitions: 2);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 18, minutes: 40)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 31, minutes: 1)));
//
//       // 2 repetitions per year
//       thing = ThingFS(id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 2);
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(minutes: 20)));
//       thing = ThingFS(
//           id: id(), groupId: id(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 365, minutes: 30))], repetitionsUnit: TimePeriod.year, repetitions: 2);
//       exclusionTest(thingToBeExcluded: thing, date: today.add(const Duration(days: 365, minutes: 40)));
//       inclusionTest(thingToBeIncluded: thing, date: today.add(const Duration(days: 366, minutes: 1)));
//     });
//   });

}