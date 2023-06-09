import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/constants.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:uuid/uuid.dart";

void main() {
  Uuid uuid = const Uuid();
  DateTime now = DateTime.now(); // Use this to avoid differences in test runs

  group("Useless tests", () {
    test("1 = 1", () {
      expect(1, 1);
    });
  });

  group("Prioritization and selection Algorithm", () {
    test("Higher priority go first", () {
      ThingFS mandatory = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0.5);
      ThingFS optional = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0);
      ThingFS urgent = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 1);

      Set<ThingFS> things = {mandatory, optional, urgent};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS());

      expect(result[0], urgent);
      expect(result[1], mandatory);
      expect(result[2], optional);
    });

    test("Longer Things go first", () {
      const int interval = 5;
      Duration short = const Duration(minutes: interval * 0); // 0
      Duration medium = const Duration(minutes: interval * 2); // 10
      Duration long = const Duration(minutes: interval * 4); // 20

      ThingFS noDuration = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS shortToMedium = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "b", durationMin: short, durationMax: medium); // Avg. 5
      ThingFS mediumToLong = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "f", durationMin: medium, durationMax: long); // Avg. 15
      ThingFS longToLong = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "i", durationMin: long, durationMax: long); // Avg. 20
      ThingFS shortAndNull = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "j", durationMin: short, durationMax: null); // Avg. 0
      ThingFS nullAndLong = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "o", durationMin: null, durationMax: long); // Avg. 10

      List<ThingFS> things = [noDuration, shortToMedium, mediumToLong, longToLong, shortAndNull, nullAndLong];
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things.toSet(), allDependencies: {}, user: const UserFS());

      expect(result[0], noDuration);
      expect(result[1], longToLong);
      expect(result[2], mediumToLong);
      expect(result[3], nullAndLong);
      expect(result[4], shortToMedium);
      expect(result[5], shortAndNull);
    });

    test("Exclude deleted Things", () {
      ThingFS deleted1 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), deletionDate: now);
      ThingFS notDeleted = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS deleted2 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), deletionDate: now);

      Set<ThingFS> things = {deleted1, notDeleted, deleted2};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS());
      expect(result.length, 1);
      expect(result.first, notDeleted);
    });

    test("Exclude completed Things", () {
      ThingFS completed = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [now]);
      ThingFS notCompleted = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      Set<ThingFS> things = {completed, notCompleted};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS());
      expect(result.firstOrNull(), notCompleted);
      expect(result.length, 1);
    });

    test("Repetitive things are included again after the repetition period ends", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS thing;
      late List<ThingFS> result;

      // Daily task
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(hours: 23)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 1, minutes: 1)));
      expect(result.isEmpty, false);

      // Weekly task
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 1);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 1, minutes: 1)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 3, minutes: 1)));
      expect(result.isEmpty, false);

      // Monthly task
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 1);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 29, minutes: 1)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 31, minutes: 1)));
      expect(result.isEmpty, false);

      // Yearly task
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 1);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 363, minutes: 1)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 366, minutes: 1)));
      expect(result.isEmpty, false);

      // 2 repetitions per day
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, false);

      thing = ThingFS(
          id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.day, repetitions: 2);
      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 40)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 1, minutes: 1)));
      expect(result.isEmpty, false);

      // 2 repetitions per week
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.week, repetitions: 2);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, false);

      thing = ThingFS(
          id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(minutes: 30))], repetitionsUnit: TimePeriod.week, repetitions: 2);
      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 40)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 7, minutes: 1)));
      expect(result.isEmpty, false);

      // 2 repetitions per month
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.month, repetitions: 2);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, false);

      thing = ThingFS(
          id: uuid.v1(),
          groupId: uuid.v1(),
          completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 18, minutes: 30))],
          repetitionsUnit: TimePeriod.month,
          repetitions: 2);
      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 18, minutes: 40)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 31, minutes: 1)));
      expect(result.isEmpty, false);

      // 2 repetitions per year
      thing = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.year, repetitions: 2);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 20)));
      expect(result.isEmpty, false);

      thing = ThingFS(
          id: uuid.v1(),
          groupId: uuid.v1(),
          completionDates: [today.add(const Duration(minutes: 10)), today.add(const Duration(days: 365, minutes: 30))],
          repetitionsUnit: TimePeriod.year,
          repetitions: 2);
      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 365, minutes: 40)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 366, minutes: 1)));
      expect(result.isEmpty, false);
    });

    test("Exclude Things that are in the waiting period", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS thing;
      late List<ThingFS> result;

      // Wait minutes
      thing = ThingFS(
          id: uuid.v1(), groupId: uuid.v1(), wait: 10, waitUnit: TimePeriod.minute, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 15)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 25)));
      expect(result.isEmpty, false);

      // Wait hours
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 2, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(minutes: 15)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(hours: 3, minutes: 25)));
      expect(result.isEmpty, false);

      // Wait Days
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 2, waitUnit: TimePeriod.day, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(hours: 40)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(hours: 50)));
      expect(result.isEmpty, false);

      // Wait Weeks
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 2, waitUnit: TimePeriod.week, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 13)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: today.add(const Duration(days: 15)));
      expect(result.isEmpty, false);

      // Wait Month --> Waiting for the same day (month number) after +25 days from the completion date
      DateTime feb = DateTime(2000, 02, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime march = DateTime(2000, 03, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 1, waitUnit: TimePeriod.month, completionDates: [feb.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: feb.add(const Duration(days: 27)));
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: march.add(const Duration(minutes: 11)));
      expect(result.isEmpty, false);

      // Wait Month (full month)
      DateTime may = DateTime(2000, 05, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime june = DateTime(2000, 06, 15, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 1, waitUnit: TimePeriod.month, completionDates: [may.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: june);
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: june.add(const Duration(minutes: 11)));
      expect(result.isEmpty, false);

      // Wait Month (8 year, long time)
      DateTime dec1 = DateTime(2000, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime dec2 = DateTime(2008, 12, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing = ThingFS(
          id: uuid.v1(), groupId: uuid.v1(), wait: 12 * 8, waitUnit: TimePeriod.month, completionDates: [dec1.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: dec2);
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: dec2.add(const Duration(minutes: 11)));
      expect(result.isEmpty, false);

      // Wait Year
      DateTime zero = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime one = DateTime(2001, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 1, waitUnit: TimePeriod.year, completionDates: [zero.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: one);
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: one.add(const Duration(minutes: 11)));
      expect(result.isEmpty, false);

      // Wait year (10 years, long time)
      DateTime ten = DateTime(2010, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      DateTime twenty = DateTime(2020, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      thing =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 10, waitUnit: TimePeriod.year, completionDates: [ten.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: twenty);
      expect(result.isEmpty, true);

      result = PrioritizationAlgorithm.filter(allThings: {thing}, allDependencies: {}, user: const UserFS(), date: twenty.add(const Duration(minutes: 11)));
      expect(result.isEmpty, false);
    });

    test("Exclude things that have routine dependencies", () {
      DateTime today = DateTime(2000, 01, 01, 0, 0, 0); // Year, Month, day, hour, min, sec
      late ThingFS main;
      late ThingFS required;
      late DependencyFS dependency;
      late List<ThingFS> result;

      // A requirement should be done first
      main = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 2);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());

      result = PrioritizationAlgorithm.filter(allThings: {main, required}, allDependencies: {dependency}, user: const UserFS(), date: today.add(const Duration(minutes: 15)));
      expect(result.contains(required), true);
      expect(result.contains(main), false);

      // All work needed for the requirement has been done
      main = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 1);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());

      result = PrioritizationAlgorithm.filter(allThings: {main, required}, allDependencies: {dependency}, user: const UserFS(), date: today.add(const Duration(minutes: 15)));
      expect(result.contains(required), false);
      expect(result.contains(main), true);

      // Requirement has to wait until next execution
      main = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.total, repetitions: 10);
      required =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), wait: 3, waitUnit: TimePeriod.hour, completionDates: [today.add(const Duration(minutes: 10))], repetitionsUnit: TimePeriod.day, repetitions: 3);
      dependency = DependencyFS(dependent: main.asRef(), required: required.asRef());

      result = PrioritizationAlgorithm.filter(allThings: {main, required}, allDependencies: {dependency}, user: const UserFS(), date: today.add(const Duration(minutes: 15)));
      expect(result.contains(required), false);
      expect(result.contains(main), true);
    });

    test("Exclude Things that have been rejected during this session", () {
      Duration session = const Duration(minutes: 10);
      ThingFS rejectedDuringSession = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract((session * 0.5)));
      ThingFS notRejected = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS rejectedBeforeSession = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract((session * 1.5)));

      Set<ThingFS> things = {rejectedDuringSession, notRejected, rejectedBeforeSession};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session));
      expect(result.contains(notRejected), true);
      expect(result.contains(rejectedBeforeSession), true);
      expect(result.contains(rejectedDuringSession), false);
      expect(result.length, 2);
    });

    test("Exclude Things that have been rejected less than 15 minutes ago", () {
      Duration limit = const Duration(minutes: 15);
      ThingFS rejectedWithinLimit = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract((limit * 0.95)));
      ThingFS notRejected = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS rejectedBeforeLimit = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract((limit * 1.05)));

      // Session finished
      Set<ThingFS> things = {rejectedWithinLimit, notRejected, rejectedBeforeLimit};
      List<ThingFS> result =
          PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(minutes: 10)));
      expect(result.contains(notRejected), true);
      expect(result.contains(rejectedBeforeLimit), true);
      expect(result.contains(rejectedWithinLimit), false);
      expect(result.length, 2);

      // Ongoing session
      Duration session = limit * 0.8;
      things = {rejectedWithinLimit, notRejected, rejectedBeforeLimit};
      result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: UserFS(sessionStart: now.subtract((session * 0.8)), sessionDuration: session));
      expect(result.contains(notRejected), true);
      expect(result.contains(rejectedBeforeLimit), true);
      expect(result.contains(rejectedWithinLimit), false);
      expect(result.length, 2);

      // Null session
      result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS());
      expect(result.contains(notRejected), true);
      expect(result.contains(rejectedBeforeLimit), true);
      expect(result.contains(rejectedWithinLimit), false);
      expect(result.length, 2);
    });

    test("Exclude Things with requirements that are not completed", () {
      ThingFS withDependency1 = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withDependency2 = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withoutDependency = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withCompletedDependency = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withDeletedDependency = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withMissingDependency = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      ThingFS dummy({DateTime? completedDate, DateTime? deletionDate}) =>
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDates: completedDate != null ? [completedDate] : [], deletionDate: deletionDate);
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
          dependent: ThingRef(thingId: withoutDependency.id!, groupId: uuid.v1()), // Wrong group, so [withoutDependency] should be included
          required: d3.asRef(),
        ),
        DependencyFS(
          dependent: d4.asRef(),
          required: withoutDependency.asRef(), // Thing is required for another thing, so [withoutDependency] should be included
        ),
      };

      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: dependencies, user: const UserFS());

      expect(result.contains(withoutDependency), true);
      expect(result.contains(withDependency1), false);
      expect(result.contains(withDependency2), false);
      expect(result.contains(withCompletedDependency), true);
      expect(result.contains(withDeletedDependency), true);
      expect(result.contains(withMissingDependency), true);
    });

    test("Exclude Things with a startDate after now", () {
      ThingFS dateBefore = ThingFS(id: uuid.v1(), groupId: uuid.v1(), startDate: now.subtract(const Duration(seconds: 1)));
      ThingFS dateAfter = ThingFS(id: uuid.v1(), groupId: uuid.v1(), startDate: now.add(const Duration(seconds: 1)));
      ThingFS noDate = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      Set<ThingFS> things = {dateBefore, dateAfter, noDate};

      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS(), date: now);
      expect(result.contains(dateAfter), false);
      expect(result.length, 2);
    });

    test("Exclude Things with a endDate before now", () {
      ThingFS dateBefore = ThingFS(id: uuid.v1(), groupId: uuid.v1(), endDate: now.subtract(const Duration(seconds: 1)));
      ThingFS dateAfter = ThingFS(id: uuid.v1(), groupId: uuid.v1(), endDate: now.add(const Duration(seconds: 1)));
      ThingFS noDate = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      Set<ThingFS> things = {dateBefore, dateAfter, noDate};

      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS(), date: now);
      expect(result.contains(dateBefore), false);
      expect(result.length, 2);
    });

    test("Exclude Things depending on weekly/hours schedule", () {
      DateTime midDay = now.copyWith(hour: 8); // Ensure no switching of day happens while testing
      int weekdayToday = midDay.weekday;
      int weekdayTomorrow = midDay.add(const Duration(days: 1)).weekday;
      int weekdayYesterday = midDay.subtract(const Duration(days: 1)).weekday;
      ThingFS thingWithout = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS thingOutSchedule = ThingFS(
          id: uuid.v1(),
          groupId: uuid.v1(),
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
          id: uuid.v1(),
          groupId: uuid.v1(),
          weeklySchedule: WeeklySchedule(
            [
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayTomorrow),
              WeekSchedule.only(
                  DayTimeFrame(start: TimeOfDay.fromDateTime(midDay.subtract(const Duration(hours: 2))), end: TimeOfDay.fromDateTime(midDay.add(const Duration(hours: 2)))), weekdayToday),
            ],
          ));

      Set<ThingFS> things = {thingWithout, thingOutSchedule, thingInSchedule};

      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS(), date: midDay);

      expect(result.contains(thingWithout), true);
      expect(result.contains(thingOutSchedule), false);
      expect(result.contains(thingInSchedule), true);
      expect(result.length, 2);
    });

    test("Exclude Things with duration that exceeds the session duration", () {
      const Duration sessionDuration = Duration(minutes: 25);
      Duration sessionUnder = sessionDuration * 0.5;
      Duration sessionAbove = sessionDuration * 1.5;

      ThingFS minUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder);
      ThingFS minAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionAbove);
      ThingFS minUnderMaxUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder, durationMax: sessionUnder);
      ThingFS minUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder, durationMax: sessionAbove);
      ThingFS minAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionAbove, durationMax: sessionAbove);
      ThingFS maxUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionUnder);
      ThingFS noDuration = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      ThingFS minSpeculatedUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionAbove);
      Duration tempMaxDuration = minSpeculatedUnderMaxAbove.durationMax!;
      while (minSpeculatedUnderMaxAbove.durationMinSpeculated!.compareTo(sessionDuration) > 0) {
        tempMaxDuration = tempMaxDuration - const Duration(minutes: 1);
        minSpeculatedUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: tempMaxDuration);
      }
      assert(tempMaxDuration.compareTo(sessionDuration) > 0, "The max duration should be greater than the session duration");

      ThingFS minSpeculatedAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionAbove);
      tempMaxDuration = minSpeculatedAboveMaxAbove.durationMax!;
      while (minSpeculatedAboveMaxAbove.durationMinSpeculated!.compareTo(sessionDuration) < 0) {
        tempMaxDuration = tempMaxDuration + const Duration(minutes: 1);
        minSpeculatedAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: tempMaxDuration);
      }

      Set<ThingFS> things = {minUnder, minAbove, minUnderMaxUnder, minUnderMaxAbove, minAboveMaxAbove, maxUnder, minSpeculatedUnderMaxAbove, minSpeculatedAboveMaxAbove, noDuration};
      List<ThingFS> result = PrioritizationAlgorithm.filter(
        allThings: things,
        allDependencies: {},
        user: UserFS(sessionStart: now, sessionDuration: sessionDuration),
      );

      expect(result.contains(minUnder), true);
      expect(result.contains(minAbove), false);
      expect(result.contains(minUnderMaxUnder), true);
      expect(result.contains(minUnderMaxAbove), true);
      expect(result.contains(minAboveMaxAbove), false);
      expect(result.contains(maxUnder), true);
      expect(result.contains(minSpeculatedUnderMaxAbove), true);
      expect(result.contains(minSpeculatedAboveMaxAbove), false);
      expect(result.contains(noDuration), true);

      result = PrioritizationAlgorithm.filter(
        allThings: things,
        allDependencies: {},
        user: UserFS(sessionStart: now.subtract(sessionDuration * 0.99 /* about to finish */), sessionDuration: sessionDuration),
      );

      expect(result.length, 1);
      expect(result.contains(noDuration), true);
    });

    test("Don't exclude any if session duration is not set", () {
      ThingFS a = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
      ThingFS b = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: const Duration(hours: 3));
      ThingFS c = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: const Duration(minutes: 35));

      Set<ThingFS> things = {b, c, a};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS(sessionDuration: null));

      expect(result.length, 3);
    });

    test("Don't exclude any if session finished", () {
      ThingFS a = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: const Duration(days: 400), durationMin: const Duration(minutes: 1));
      ThingFS b = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: const Duration(hours: 3));
      ThingFS c = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: const Duration(minutes: 35));

      Set<ThingFS> things = {b, c, a};
      List<ThingFS> result =
          PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: UserFS(sessionStart: DateTime.fromMillisecondsSinceEpoch(0), sessionDuration: const Duration(microseconds: 0)));

      expect(result.length, 3);
    });

    test("Longest time since last rejection go first", () {
      ThingFS a = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract(const Duration(days: 5)));
      ThingFS b = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract(const Duration(days: 3)));
      ThingFS c = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: now.subtract(const Duration(days: 1)));

      Set<ThingFS> things = {b, c, a};
      List<ThingFS> result = PrioritizationAlgorithm.filter(allThings: things, allDependencies: {}, user: const UserFS());

      expect(result[0], a);
      expect(result[1], b);
      expect(result[2], c);
    });
  });

  group("Schedule algorithm", () {
    test("Higher priority go first.", () {
      Duration sessionDuration = const Duration(minutes: 90);
      Duration durShort = const Duration(minutes: 0);
      ThingFS mandatoryMid = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0.5, durationMin: sessionDuration * 0.2 - durShort, durationMax: sessionDuration * 0.2 + durShort);
      ThingFS urgentShort = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 1, durationMin: sessionDuration * 0.1 - durShort, durationMax: sessionDuration * 0.1 + durShort);
      ThingFS optionalShort = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0, durationMin: sessionDuration * 0.1 - durShort, durationMax: sessionDuration * 0.1 + durShort);

      Set<ThingFS> things = {mandatoryMid, urgentShort, optionalShort};
      List<ThingFS> result = PrioritizationAlgorithm.getScheduled(things: things, dependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));

      expect(result.length, 3);
      expect(result[0], urgentShort);
      expect(result[1], mandatoryMid);
      expect(result[2], optionalShort);
    });

    test("Exclude things that are too long", () {
      Duration sessionDuration = const Duration(minutes: 30);
      ThingFS urgentLong = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 1, durationMin: sessionDuration * 1.2, durationMax: sessionDuration * 1.2);
      ThingFS optionalShort = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0, durationMin: sessionDuration * 0.1, durationMax: sessionDuration * 0.1);

      Set<ThingFS> things = {urgentLong, optionalShort};
      List<ThingFS> result = PrioritizationAlgorithm.getScheduled(things: things, dependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));

      expect(result[0], optionalShort);
      expect(result.length, 1);
    });

    test("Take into account the time at which a Thing will finish to get the next thing", () {
      Duration sessionDuration = const Duration(days: 1);
      ThingFS notPossible =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), startDate: now.add(sessionDuration * 2), priority: 1, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS veryDelayed = ThingFS(
          id: uuid.v1(), groupId: uuid.v1(), startDate: now.add(const Duration(hours: 2, minutes: 4)), priority: 1, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS aBitDelayed = ThingFS(
          id: uuid.v1(),
          groupId: uuid.v1(),
          startDate: now.add(const Duration(hours: 1, minutes: 4)),
          priority: 0.5,
          durationMin: const Duration(minutes: 30),
          durationMax: const Duration(minutes: 90));
      ThingFS lowPriority =
          ThingFS(id: uuid.v1(), groupId: uuid.v1(), startDate: now.add(const Duration(minutes: 5)), priority: 0, durationMin: const Duration(minutes: 30), durationMax: const Duration(minutes: 90));
      ThingFS instant = ThingFS(id: uuid.v1(), groupId: uuid.v1(), startDate: null, priority: 0, durationMin: const Duration(seconds: 1), durationMax: const Duration(seconds: 2));

      Set<ThingFS> things = {instant, lowPriority, aBitDelayed, veryDelayed, notPossible};
      List<ThingFS> result = PrioritizationAlgorithm.getScheduled(things: things, dependencies: {}, user: UserFS(sessionStart: now, sessionDuration: sessionDuration));

      expect(result.length, 4);
      expect(result[0], instant);
      expect(result[1], lowPriority);
      expect(result[2], aBitDelayed);
      expect(result[3], veryDelayed);
      expect(result.contains(notPossible), false);
    });
  });
}
