// ignore_for_file: unused_import

import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/languages_values.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:uuid/uuid.dart";

void main() {
  const Uuid uuid = Uuid();
  final DateTime now = DateTime(2000, 10, 10, 10); // Use this to avoid differences in test runs
  String id() => uuid.v1();
  LoggedUserService(); // Initialize logged user provider to be able to call its instance during tests

  group("Exclusion and inclusion", () {
    void exclusionTest({
      required ThingFS thingToBeExcluded,
      Set<ThingFS> otherThings = const {},
      DateTime? date,
      Map<String, Set<String>>? unmetNeeds,
      bool includeOnlyThoseThatCanBeDoneAtGivenDate = true,
    }) {
      date ??= now;
      DateTime end = date.add(const Duration(days: 5000));
      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {thingToBeExcluded},
        allThings: {thingToBeExcluded, ...otherThings},
        date: date,
        unmetNeeds: unmetNeeds,
        includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate,
      );
      expect(includedThings.contains(thingToBeExcluded), false);
    }

    void inclusionTest({
      required ThingFS thingToBeIncluded,
      Set<ThingFS> otherThings = const {},
      DateTime? date,
      Map<String, Set<String>>? unmetNeeds,
      bool includeOnlyThoseThatCanBeDoneAtGivenDate = true,
    }) {
      date ??= now;
      DateTime end = date.add(const Duration(days: 5000));
      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {thingToBeIncluded},
        allThings: {thingToBeIncluded, ...otherThings},
        date: date,
        unmetNeeds: unmetNeeds,
        includeOnlyThoseThatCanBeDoneAtGivenDate: includeOnlyThoseThatCanBeDoneAtGivenDate,
      );
      expect(includedThings.contains(thingToBeIncluded), true);
    }

    test("Exclude blocked Things", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), deletionDate: now.subtract(const Duration(days: 1)));
      expect(thing.blocked(date: now, endAvailableTime: now.add(const Duration(days: 1)), allThings: {thing}), true);
      exclusionTest(thingToBeExcluded: thing, date: now);
    });

    test("Exclude finished Things", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), completionDates: [now]);
      expect(thing.fullyFinished(date: now), true);
      exclusionTest(thingToBeExcluded: thing, date: now);
    });

    test("Exclude temporally finished Things", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), repetitions: 1, repetitionsUnit: TimePeriod.day, completionDates: [now]);
      expect(thing.temporallyFinished(date: now), true);
      exclusionTest(thingToBeExcluded: thing, date: now);
    });

    test("Include ready to do (not blocked) Things", () {
      ThingFS thing = ThingFS(id: id(), groupId: id());
      expect(thing.readyToDo(date: now, allThings: {thing}, endAvailableTime: now.add(const Duration(days: 5000))), true);
      inclusionTest(thingToBeIncluded: thing, date: now);
    });

    test("Exclude things with uncovered needs", () {
      String groupId = id();
      String need1Id = id();
      String need2Id = id();
      ThingFS thing = ThingFS(id: id(), groupId: groupId, needs: {need1Id, need2Id});

      // Both needs unmet for the group
      expect(
        thing.impossibleToDo(
          unmetNeeds: {
            groupId: {need1Id, need2Id},
          },
        ),
        true,
      );
      // Only one need unmet
      expect(
        thing.impossibleToDo(
          unmetNeeds: {
            groupId: {need1Id},
          },
        ),
        true,
      );

      exclusionTest(
        thingToBeExcluded: thing,
        unmetNeeds: {
          groupId: {need1Id, need2Id},
        },
      );
      exclusionTest(
        thingToBeExcluded: thing,
        unmetNeeds: {
          groupId: {need1Id},
        },
      );
    });

    test("Include things with covered needs", () {
      String groupId = id();
      String need1Id = id();
      String need2Id = id();
      ThingFS thing = ThingFS(id: id(), groupId: groupId, needs: {need1Id, need2Id});

      // Empty unmet needs means all needs are covered
      expect(thing.impossibleToDo(unmetNeeds: {}), false);
      expect(thing.impossibleToDo(unmetNeeds: {groupId: {}}), false);

      inclusionTest(thingToBeIncluded: thing, unmetNeeds: {});
    });

    test("Ghost needs should be ignored", () {
      // A 'ghost need' is a Need ID on a Thing that doesn't exist in the Group's Need definitions
      String groupId = id();
      String validNeedId = id();
      String ghostNeedId = id(); // This need doesn't exist in the Group

      ThingFS thing = ThingFS(id: id(), groupId: groupId, needs: {validNeedId, ghostNeedId});

      // When validNeedIds only contains validNeedId, the ghostNeedId should be ignored
      expect(
        thing.impossibleToDo(
          unmetNeeds: {
            groupId: {validNeedId},
          },
          validNeedIds: {validNeedId},
        ),
        true,
      );
      expect(thing.impossibleToDo(unmetNeeds: {}, validNeedIds: {validNeedId}), false);
    });

    test("Exclude Things from completely avoided groups (completelyAvoid mode)", () {
      String avoidedGroupId = id();
      ThingFS thingInAvoidedGroup = ThingFS(id: id(), groupId: avoidedGroupId, importance: 1.0);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {thingInAvoidedGroup},
        allThings: {thingInAvoidedGroup},
        date: now,
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(thingInAvoidedGroup), false);
    });

    test("Include Things from non-avoided groups when completelyAvoid mode is active", () {
      String avoidedGroupId = id();
      String preferredGroupId = id();
      ThingFS thingInPreferredGroup = ThingFS(id: id(), groupId: preferredGroupId, importance: 1.0);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {thingInPreferredGroup},
        allThings: {thingInPreferredGroup},
        date: now,
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(thingInPreferredGroup), true);
    });

    test("completelyAvoid does not filter Things when avoidedGroups is empty", () {
      ThingFS thing = ThingFS(id: id(), groupId: id(), importance: 1.0);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {thing},
        allThings: {thing},
        date: now,
        avoidedGroups: {},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(thing), true);
    });

    test("completelyAvoid in getBest returns null when all Things are in avoided groups", () {
      String avoidedGroupId = id();
      ThingFS criticalAvoided = ThingFS(id: id(), groupId: avoidedGroupId, importance: 1.0);
      ThingFS mandatoryAvoided = ThingFS(id: id(), groupId: avoidedGroupId, importance: 0.5);

      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {criticalAvoided, mandatoryAvoided},
        date: now,
        availableTime: const Duration(days: 5000),
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
      );

      expect(best, null);
    });

    test("completelyAvoid in getBest selects only from non-avoided groups", () {
      String avoidedGroupId = id();
      String preferredGroupId = id();
      ThingFS criticalAvoided = ThingFS(id: id(), groupId: avoidedGroupId, importance: 1.0);
      ThingFS optionalPreferred = ThingFS(id: id(), groupId: preferredGroupId, importance: 0.0);

      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {criticalAvoided, optionalPreferred},
        date: now,
        availableTime: const Duration(days: 5000),
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
      );

      // The optional Thing from a preferred group should win over the critical avoided one
      expect(best, optionalPreferred);
    });

    test("Exclude Things below minimum importance required", () {
      // A Thing with importance 0 (negligible) should be excluded when minimum importance is 0.33 (desirable)
      ThingFS negligibleThing = ThingFS(id: id(), groupId: id(), importance: 0.0);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {negligibleThing},
        allThings: {negligibleThing},
        date: now,
        minimumImportance: 1 / 3, // Desirable level
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(negligibleThing), false);
    });

    test("Include Things at or above minimum importance required", () {
      // A Thing with importance 0.5 (mandatory) should be included when minimum importance is 0.33 (desirable)
      ThingFS mandatoryThing = ThingFS(id: id(), groupId: id(), importance: 0.5);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {mandatoryThing},
        allThings: {mandatoryThing},
        date: now,
        minimumImportance: 1 / 3, // Desirable level
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(mandatoryThing), true);
    });

    test("Include Things when minimum importance is 0 (no filter)", () {
      // A Thing with importance 0 (negligible) should be included when minimum importance is 0 (any)
      ThingFS negligibleThing = ThingFS(id: id(), groupId: id(), importance: 0.0);
      DateTime end = now.add(const Duration(days: 5000));

      Set<ThingFS> includedThings = PrioritizationAlgorithm.getThingsToDo(
        endAvailableTime: end,
        thingsToFilter: {negligibleThing},
        allThings: {negligibleThing},
        date: now,
        minimumImportance: 0.0, // Any importance
        includeOnlyThoseThatCanBeDoneAtGivenDate: true,
      );
      expect(includedThings.contains(negligibleThing), true);
    });

    // Maybe this is redundant with "First are Things with higher importance" test in sorting group
    test("Minimum importance filters in getBest", () {
      // When minimum importance is set to mandatory (0.66), only critical and mandatory Things should be returned
      ThingFS criticalThing = ThingFS(id: id(), groupId: id(), importance: 1.0);
      ThingFS mandatoryThing = ThingFS(id: id(), groupId: id(), importance: 2 / 3);
      ThingFS desirableThing = ThingFS(id: id(), groupId: id(), importance: 1 / 3);
      ThingFS negligibleThing = ThingFS(id: id(), groupId: id(), importance: 0.0);

      Set<ThingFS> allThings = {criticalThing, mandatoryThing, desirableThing, negligibleThing};

      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 5000),
        minimumImportance: 2 / 3, // Mandatory level
      );

      // The best Thing should be the critical one (highest importance)
      expect(best, criticalThing);

      // Remove critical and check again - should get mandatory
      allThings = {mandatoryThing, desirableThing, negligibleThing};
      best = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 5000),
        minimumImportance: 2 / 3, // Mandatory level
      );
      expect(best, mandatoryThing);

      // Only desirable and negligible left - should return null since both are below minimum
      allThings = {desirableThing, negligibleThing};
      best = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 5000),
        minimumImportance: 2 / 3, // Mandatory level
      );
      expect(best, null);
    });
  });

  group("Sorting", () {
    void sortTest({
      required List<ThingFS> thingsInOrder,
      DateTime? date,
      Duration? endAvailableTime,
      Set<String>? avoidedGroups,
      GroupAvoidanceType? groupAvoidanceType,
    }) {
      date ??= now;
      endAvailableTime ??= const Duration(days: 5000);
      Set<ThingFS> remaining = {...thingsInOrder};
      Debug.log(" --- Sort test of things --- ", ignoredFirstStackTraceRows: 3, signature: "🧾");
      for (int i = 0; i < thingsInOrder.length - 1; i++) {
        ThingFS? bestThing = PrioritizationAlgorithm.getBest(
          allThings: remaining,
          date: date,
          availableTime: endAvailableTime,
          avoidedGroups: avoidedGroups,
          groupAvoidanceType: groupAvoidanceType,
        );
        Debug.log(
          "Checking element with index '$i'. Expected indices: [0, ${thingsInOrder.length - 1}] including both.",
          ignoredFirstStackTraceRows: 3,
        );
        expect(bestThing, thingsInOrder[i]);
        remaining.remove(bestThing);
      }
    }

    test("First are Things with higher importance", () {
      ThingFS critical = ThingFS(id: id(), groupId: id(), importance: 1);
      ThingFS mandatory = ThingFS(id: id(), groupId: id(), importance: 0.5);
      ThingFS optional = ThingFS(id: id(), groupId: id(), importance: 0);

      sortTest(thingsInOrder: [critical, mandatory, optional]);
    });

    test("First are Things with not avoided groups (deprioritize mode)", () {
      // In deprioritize mode, avoided groups get importance * 0.9
      // So a critical (1.0) avoided thing becomes 0.9, which is less than 0.9999 but more than 0.4999
      ThingFS criticalAvoided = ThingFS(id: id(), groupId: id(), importance: 1);
      ThingFS almostCritical = ThingFS(id: id(), groupId: id(), importance: 0.9999);
      ThingFS almostMandatory = ThingFS(id: id(), groupId: id(), importance: 0.4999);
      ThingFS mandatoryAvoided = ThingFS(id: id(), groupId: id(), importance: 0.5);

      // Expected order: almostCritical (0.9999) > criticalAvoided (1.0*0.9=0.9) > almostMandatory (0.4999) > mandatoryAvoided (0.5*0.9=0.45)
      sortTest(
        thingsInOrder: [almostCritical, criticalAvoided, almostMandatory, mandatoryAvoided],
        avoidedGroups: {criticalAvoided.groupId, mandatoryAvoided.groupId},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
      );
    });

    test("First are Things with not avoided groups (avoid mode)", () {
      // In avoid mode, avoided groups get importance * 0.01
      // So a critical (1.0) avoided thing becomes 0.01, which is very low
      ThingFS criticalAvoided = ThingFS(id: id(), groupId: id(), importance: 1);
      ThingFS almostCritical = ThingFS(id: id(), groupId: id(), importance: 0.9999);
      ThingFS almostMandatory = ThingFS(id: id(), groupId: id(), importance: 0.4999);
      ThingFS optionalNotAvoided = ThingFS(id: id(), groupId: id(), importance: 0.1);
      ThingFS mandatoryAvoided = ThingFS(id: id(), groupId: id(), importance: 0.5);

      // Expected order: almostCritical (0.9999) > almostMandatory (0.4999) > optionalNotAvoided (0.1) > criticalAvoided (1.0*0.01=0.01) > mandatoryAvoided (0.5*0.01=0.005)
      sortTest(
        thingsInOrder: [almostCritical, almostMandatory, optionalNotAvoided, criticalAvoided, mandatoryAvoided],
        avoidedGroups: {criticalAvoided.groupId, mandatoryAvoided.groupId},
        groupAvoidanceType: GroupAvoidanceType.avoid,
      );
    });

    test("First are Things with not avoided groups (completelyAvoid mode)", () {
      // In completelyAvoid mode, avoided groups are fully excluded.
      // Only Things from non-avoided groups are ever returned.
      String avoidedGroupId = id();
      ThingFS criticalAvoided = ThingFS(id: id(), groupId: avoidedGroupId, importance: 1.0);
      ThingFS almostCritical = ThingFS(id: id(), groupId: id(), importance: 0.9999);
      ThingFS almostMandatory = ThingFS(id: id(), groupId: id(), importance: 0.4999);

      // Expected: almostCritical then almostMandatory — criticalAvoided is never selected
      sortTest(
        thingsInOrder: [almostCritical, almostMandatory],
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
      );

      // Verify criticalAvoided is never selected even when it is the only alternative
      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {criticalAvoided, almostMandatory},
        date: now,
        availableTime: const Duration(days: 5000),
        avoidedGroups: {avoidedGroupId},
        groupAvoidanceType: GroupAvoidanceType.completelyAvoid,
      );
      expect(best, almostMandatory);
    });

    test("Multi-group deprioritize mode: full ordering across preferred and avoided groups", () {
      // Setup: groupA and groupB are preferred; groupC is avoided.
      // In deprioritize mode, avoided Things have their importance multiplied by 0.9.
      //
      // Thing               | Group    | Raw importance | Effective importance
      // --------------------|----------|----------------|---------------------
      // almostCriticalA     | groupA   | 0.9999         | 0.9999  (not avoided)
      // criticalC           | groupC   | 1.0            | 0.9     (1.0 × 0.9)
      // almostMandatoryB    | groupB   | 0.4999         | 0.4999  (not avoided)
      // mandatoryC          | groupC   | 0.5            | 0.45    (0.5 × 0.9)
      // desirableA          | groupA   | ~0.333         | ~0.333  (not avoided)
      // negligibleB         | groupB   | 0.0            | 0.0     (not avoided)
      //
      // Expected order: almostCriticalA > criticalC > almostMandatoryB > mandatoryC > desirableA > negligibleB
      // Key insight: in deprioritize mode, a critical avoided Thing (0.9) still ranks ABOVE a mandatory non-avoided Thing (0.4999).
      final String groupA = id();
      final String groupB = id();
      final String groupC = id();

      ThingFS almostCriticalA = ThingFS(id: id(), groupId: groupA, importance: 0.9999);
      ThingFS criticalC = ThingFS(id: id(), groupId: groupC, importance: 1.0);
      ThingFS almostMandatoryB = ThingFS(id: id(), groupId: groupB, importance: 0.4999);
      ThingFS mandatoryC = ThingFS(id: id(), groupId: groupC, importance: 0.5);
      ThingFS desirableA = ThingFS(id: id(), groupId: groupA, importance: 1 / 3);
      ThingFS negligibleB = ThingFS(id: id(), groupId: groupB, importance: 0.0);

      sortTest(
        thingsInOrder: [almostCriticalA, criticalC, almostMandatoryB, mandatoryC, desirableA, negligibleB],
        avoidedGroups: {groupC},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
      );
    });

    test("Multi-group avoid mode: full ordering across preferred and avoided groups", () {
      // Setup: groupA and groupB are preferred; groupC is avoided.
      // In avoid mode, avoided Things have their importance multiplied by 0.01.
      //
      // Thing               | Group    | Raw importance | Effective importance
      // --------------------|----------|----------------|---------------------
      // almostCriticalA     | groupA   | 0.9999         | 0.9999  (not avoided)
      // almostMandatoryB    | groupB   | 0.4999         | 0.4999  (not avoided)
      // desirableA          | groupA   | ~0.333         | ~0.333  (not avoided)
      // criticalC           | groupC   | 1.0            | 0.01    (1.0 × 0.01)
      // mandatoryC          | groupC   | 0.5            | 0.005   (0.5 × 0.01)
      // negligibleB         | groupB   | 0.0            | 0.0     (not avoided)
      //
      // Expected order: almostCriticalA > almostMandatoryB > desirableA > criticalC > mandatoryC > negligibleB
      // Key insight: in avoid mode, even a critical avoided Thing (0.01) ranks above a truly negligible non-avoided Thing (0.0).
      // Any non-avoided Thing with importance > 0.01 ranks above ALL avoided Things.
      final String groupA = id();
      final String groupB = id();
      final String groupC = id();

      ThingFS almostCriticalA = ThingFS(id: id(), groupId: groupA, importance: 0.9999);
      ThingFS almostMandatoryB = ThingFS(id: id(), groupId: groupB, importance: 0.4999);
      ThingFS desirableA = ThingFS(id: id(), groupId: groupA, importance: 1 / 3);
      ThingFS criticalC = ThingFS(id: id(), groupId: groupC, importance: 1.0);
      ThingFS mandatoryC = ThingFS(id: id(), groupId: groupC, importance: 0.5);
      ThingFS negligibleB = ThingFS(id: id(), groupId: groupB, importance: 0.0);

      sortTest(
        thingsInOrder: [almostCriticalA, almostMandatoryB, desirableA, criticalC, mandatoryC, negligibleB],
        avoidedGroups: {groupC},
        groupAvoidanceType: GroupAvoidanceType.avoid,
      );
    });

    test("First are Things with closer deadline", () {
      ThingFS passedDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.subtract(const Duration(minutes: 10)));
      ThingFS veryClose = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(minutes: 10)));
      ThingFS furtherDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(minutes: 15)));
      ThingFS noDeadlineBecauseItsRoutine = ThingFS(
        id: id(),
        groupId: id(),
        repetitionsUnit: TimePeriod.day,
        finishDate: now.add(const Duration(minutes: 5)),
      );
      ThingFS noDeadlineSet = ThingFS(id: id(), groupId: id());

      sortTest(thingsInOrder: [passedDeadline, veryClose, furtherDeadline, noDeadlineBecauseItsRoutine]);
      sortTest(thingsInOrder: [veryClose, furtherDeadline, noDeadlineSet]);
    });

    test("First are Things with longer duration", () {
      const int interval = 5;
      Duration short = const Duration(minutes: interval * 0); // 0
      Duration medium = const Duration(minutes: interval * 2); // 10
      Duration long = const Duration(minutes: interval * 4); // 20

      ThingFS shortToMedium = ThingFS(id: id(), groupId: id(), name: "b", durationMin: short, durationMax: medium); // Avg. 5
      ThingFS mediumToLong = ThingFS(id: id(), groupId: id(), name: "f", durationMin: medium, durationMax: long); // Avg. 15
      ThingFS longToLong = ThingFS(id: id(), groupId: id(), name: "i", durationMin: long, durationMax: long); // Avg. 20

      sortTest(thingsInOrder: [longToLong, mediumToLong, shortToMedium /*, nullAndLong, shortAndNull*/]);
    });

    test("First are Things with shorter duration when preferShortDuration is true", () {
      // This test verifies the "start session with short task" feature.
      // When preferShortDuration is enabled, the algorithm should prefer shorter tasks
      // to help build momentum at the start of a session.
      const int interval = 5;
      Duration short = const Duration(minutes: interval * 0); // 0
      Duration medium = const Duration(minutes: interval * 2); // 10
      Duration long = const Duration(minutes: interval * 4); // 20

      ThingFS shortToMedium = ThingFS(id: id(), groupId: id(), name: "short", durationMin: short, durationMax: medium); // Avg. 5
      ThingFS mediumToLong = ThingFS(id: id(), groupId: id(), name: "medium", durationMin: medium, durationMax: long); // Avg. 15
      ThingFS longToLong = ThingFS(id: id(), groupId: id(), name: "long", durationMin: long, durationMax: long); // Avg. 20

      // With preferShortDuration=true, the shortest task should be selected first
      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {shortToMedium, mediumToLong, longToLong},
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(best, shortToMedium, reason: "Should prefer shortest task when preferShortDuration is true");

      // Verify the order: short -> medium -> long when preferShortDuration=true
      Set<ThingFS> remaining = {shortToMedium, mediumToLong, longToLong};
      ThingFS? first = PrioritizationAlgorithm.getBest(
        allThings: remaining,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(first, shortToMedium);
      remaining.remove(first);

      ThingFS? second = PrioritizationAlgorithm.getBest(
        allThings: remaining,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(second, mediumToLong);
      remaining.remove(second);

      ThingFS? third = PrioritizationAlgorithm.getBest(
        allThings: remaining,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(third, longToLong);
    });

    test("preferShortDuration does not override importance or urgency", () {
      // Importance and urgency should still take priority over duration preference.
      // A critical task should still be selected before a short optional task.
      ThingFS criticalLong = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1,
        durationMin: const Duration(hours: 2),
        durationMax: const Duration(hours: 2),
      );
      ThingFS optionalShort = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0,
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );

      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {criticalLong, optionalShort},
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );

      // Critical task should still be selected even with preferShortDuration
      expect(best, criticalLong, reason: "Importance should take priority over duration preference");
    });

    test("preferShortDuration selects shortest within same importance level", () {
      // Given: 2 critical Things (long and short) + 2 mandatory Things (long and short)
      // When preferShortDuration is true, it should:
      // 1. First select the SHORT critical Thing (not the long critical, not any mandatory)
      // 2. Then select the LONG critical Thing
      // 3. Then select the SHORT mandatory Thing
      // 4. Finally select the LONG mandatory Thing
      ThingFS criticalLong = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0, // Critical
        durationMin: const Duration(hours: 2),
        durationMax: const Duration(hours: 2),
      );
      ThingFS criticalShort = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0, // Critical
        durationMin: const Duration(minutes: 10),
        durationMax: const Duration(minutes: 10),
      );
      ThingFS mandatoryLong = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5, // Mandatory
        durationMin: const Duration(hours: 1),
        durationMax: const Duration(hours: 1),
      );
      ThingFS mandatoryShort = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5, // Mandatory
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );

      Set<ThingFS> allThings = {criticalLong, criticalShort, mandatoryLong, mandatoryShort};

      // First selection: should be the SHORT critical Thing
      ThingFS? first = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(first, criticalShort, reason: "First should be short critical (highest importance, shortest duration)");

      // Second selection: should be the LONG critical Thing
      allThings.remove(first);
      ThingFS? second = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(second, criticalLong, reason: "Second should be long critical (still highest importance)");

      // Third selection: should be the SHORT mandatory Thing
      allThings.remove(second);
      ThingFS? third = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(third, mandatoryShort, reason: "Third should be short mandatory (next importance level, shortest)");

      // Fourth selection: should be the LONG mandatory Thing
      allThings.remove(third);
      ThingFS? fourth = PrioritizationAlgorithm.getBest(
        allThings: allThings,
        date: now,
        availableTime: const Duration(days: 1),
        preferShortDuration: true,
      );
      expect(fourth, mandatoryLong, reason: "Fourth should be long mandatory (last remaining)");
    });

    test("First are Things with longer time since last rejection", () {
      ThingFS notRejected = ThingFS(id: id(), groupId: id(), lastRejection: null);
      ThingFS a = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 5)));
      ThingFS b = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 3)));
      ThingFS c = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 1)));

      sortTest(thingsInOrder: [notRejected, a, b, c]);
    });

    // --- // Sorting Order (importance of properties) // --- //

    test("Sort first by importance than by deadline", () {
      ThingFS critical = ThingFS(id: id(), groupId: id(), importance: 1);
      ThingFS mandatory = ThingFS(id: id(), groupId: id(), importance: 0.5);
      ThingFS optional = ThingFS(id: id(), groupId: id(), importance: 0);
      ThingFS shortDeadline = optional.copyWith(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      ThingFS longDeadline = optional.copyWith(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 10)));

      sortTest(thingsInOrder: [critical, mandatory, shortDeadline, longDeadline]);
    });

    test("The importance must at least as high as the dependency with the highest importance", () {
      ThingFS criticalBlocked = ThingFS(id: id(), groupId: id(), importance: 1);
      ThingFS optional = ThingFS(id: id(), groupId: id(), importance: 0);
      criticalBlocked = criticalBlocked.copyWith(dependencies: {Dependency.ofThing(optional, FinishedStatus.fullyFinished)});

      sortTest(thingsInOrder: [optional, criticalBlocked]);
    });

    test("The importance of the thing must not be altered by the importance of a dependency that has lower importance", () {
      ThingFS optionalBlocked = ThingFS(id: id(), groupId: id(), importance: 0);
      ThingFS mandatory = ThingFS(id: id(), groupId: id(), importance: 0.5);
      optionalBlocked = optionalBlocked.copyWith(dependencies: {Dependency.ofThing(mandatory, FinishedStatus.fullyFinished)});

      sortTest(thingsInOrder: [mandatory, optionalBlocked]);
    });

    test("Sort first by deadline than by duration", () {
      ThingFS shortDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1)));
      ThingFS midDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 100)));
      ThingFS longDeadline = ThingFS(id: id(), groupId: id(), finishDate: now.add(const Duration(days: 1000)));
      ThingFS shortDuration = longDeadline.copyWith(
        id: id(),
        groupId: id(),
        durationMin: const Duration(minutes: 0),
        durationMax: const Duration(minutes: 5),
      );
      ThingFS longDuration = longDeadline.copyWith(
        id: id(),
        groupId: id(),
        durationMin: const Duration(minutes: 500),
        durationMax: const Duration(minutes: 600),
      );

      sortTest(thingsInOrder: [shortDeadline, midDeadline, longDuration, shortDuration]);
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

      sortTest(thingsInOrder: [longDuration, midDuration, longTimeSinceRejection, shortTimeSinceRejection]);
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

  group("Schedule", () {
    test("Exclude rejected things", () {
      Duration sessionDuration = const Duration(minutes: 30);
      ThingFS criticalRejected = ThingFS(id: id(), groupId: id(), importance: 1, lastRejection: now.subtract(const Duration(minutes: 1)));
      ThingFS optionalNotRejected = ThingFS(id: id(), groupId: id(), importance: 0);

      Set<ThingFS> things = {criticalRejected, optionalNotRejected};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(start: now, thingsToSchedule: things, endOfAvailableTime: now.add(sessionDuration));

      expect(result[0], optionalNotRejected);
      expect(result.length, 1);
    });

    test("Exclude things that are too long", () {
      Duration sessionDuration = const Duration(minutes: 30);
      ThingFS criticalLong = ThingFS(id: id(), groupId: id(), importance: 1, durationMin: sessionDuration * 1.2, durationMax: sessionDuration * 1.2);
      ThingFS optionalShort = ThingFS(id: id(), groupId: id(), importance: 0, durationMin: sessionDuration * 0.1, durationMax: sessionDuration * 0.1);

      Set<ThingFS> things = {criticalLong, optionalShort};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(start: now, thingsToSchedule: things, endOfAvailableTime: now.add(sessionDuration));

      expect(result[0], optionalShort);
      expect(result.length, 1);
    });

    test("First are Things with higher priority", () {
      Duration sessionDuration = const Duration(minutes: 90);
      Duration durShort = const Duration(minutes: 0);
      ThingFS mandatoryMid = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5,
        durationMin: sessionDuration * 0.2 - durShort,
        durationMax: sessionDuration * 0.2 + durShort,
      );
      ThingFS criticalShort = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1,
        durationMin: sessionDuration * 0.1 - durShort,
        durationMax: sessionDuration * 0.1 + durShort,
      );
      ThingFS optionalShort = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0,
        durationMin: sessionDuration * 0.1 - durShort,
        durationMax: sessionDuration * 0.1 + durShort,
      );

      Set<ThingFS> things = {mandatoryMid, criticalShort, optionalShort};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(start: now, thingsToSchedule: things, endOfAvailableTime: now.add(sessionDuration));

      expect(result.length, 3);
      expect(result[0], criticalShort);
      expect(result[1], mandatoryMid);
      expect(result[2], optionalShort);
    });

    test("Take into account the time at which a Thing will finish to get the next thing", () {
      Duration sessionDuration = const Duration(days: 1);
      ThingFS notPossible = ThingFS(
        id: id(),
        groupId: id(),
        startDate: now.add(sessionDuration * 2),
        importance: 1,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 90),
      );
      ThingFS veryDelayed = ThingFS(
        id: id(),
        groupId: id(),
        startDate: now.add(const Duration(hours: 2, minutes: 4)),
        importance: 1,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 90),
      );
      ThingFS aBitDelayed = ThingFS(
        id: id(),
        groupId: id(),
        startDate: now.add(const Duration(hours: 1, minutes: 4)),
        importance: 0.5,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 90),
      );
      ThingFS lowImportance = ThingFS(
        id: id(),
        groupId: id(),
        startDate: now.add(const Duration(minutes: 5)),
        importance: 0,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 90),
      );
      ThingFS instant = ThingFS(
        id: id(),
        groupId: id(),
        startDate: null,
        importance: 0,
        durationMin: const Duration(seconds: 1),
        durationMax: const Duration(seconds: 2),
      );

      Set<ThingFS> things = {instant, lowImportance, aBitDelayed, veryDelayed, notPossible};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(thingsToSchedule: things, start: now, endOfAvailableTime: now.add(sessionDuration));

      expect(result[0], instant);
      expect(result[1], lowImportance);
      expect(result[2], aBitDelayed);
      expect(result[3], veryDelayed);
      expect(result.contains(notPossible), false);
      expect(result.length, 4);
    });

    test("Take into account the weekly schedule of things", () {
      Duration sessionDuration = const Duration(days: 10);
      ThingFS possible = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 30),
      );
      ThingFS restricted = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1,
        weeklySchedule: WeeklySchedule([
          WeekSchedule.allDays(
            DayTimeFrame(
              start: TimeOfDay.fromDateTime(now.add(const Duration(hours: 2))),
              end: TimeOfDay.fromDateTime(now.add(const Duration(hours: 3))),
            ),
          ),
        ]),
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );

      Set<ThingFS> things = {possible, restricted};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(thingsToSchedule: things, start: now, endOfAvailableTime: now.add(sessionDuration));

      expect(result[0], possible);
      expect(result[1], restricted);
    });

    test("Take into account the dependencies temporally finished", () {
      ThingFS firstThing = ThingFS(id: "first", groupId: id(), importance: 0.5);
      ThingFS secondThing = ThingFS(id: "second", groupId: id(), importance: 1);
      ThingFS thirdThing = ThingFS(id: "third", groupId: id(), importance: 0);

      secondThing = secondThing.copyWith(dependencies: {Dependency.ofThing(firstThing, FinishedStatus.temporallyFinished)});

      Set<ThingFS> things = {firstThing, secondThing, thirdThing};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: things,
        start: now,
        endOfAvailableTime: now.add(const Duration(days: 1)),
      );

      expect(result[0], firstThing);
      expect(result[1], secondThing);
      expect(result[2], thirdThing);
    });

    test("Repeat the Things that are most important, avoiding the ones that are impossible to do because of dependencies", () {
      ThingFS firstThing = ThingFS(
        id: "first",
        groupId: id(),
        importance: 0.5,
        repetitions: 3,
        repetitionsUnit: TimePeriod.total,
        durationMin: const Duration(minutes: 28),
        durationMax: const Duration(minutes: 28),
      );
      ThingFS impossibleThing = ThingFS(
        id: "impossibleThing",
        groupId: id(),
        importance: 1,
        durationMin: const Duration(minutes: 1),
        durationMax: const Duration(minutes: 1),
      );
      ThingFS secondThing = ThingFS(
        id: "second",
        groupId: id(),
        importance: 0,
        durationMin: const Duration(minutes: 1),
        durationMax: const Duration(minutes: 1),
      );

      impossibleThing = impossibleThing.copyWith(dependencies: {Dependency.ofThing(firstThing, FinishedStatus.fullyFinished)});

      Set<ThingFS> things = {firstThing, impossibleThing, secondThing};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: things,
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(result[0], firstThing);
      expect(result[1], firstThing);
      expect(result[2], secondThing);
      expect(result.length, 3);
    });

    test("Repeat the Things that are most important, avoiding until possible, the ones that are impossible to do because of dependencies", () {
      ThingFS firstThing = ThingFS(
        id: "first",
        groupId: id(),
        importance: 0.5,
        repetitions: 3,
        repetitionsUnit: TimePeriod.total,
        durationMin: const Duration(minutes: 29),
        durationMax: const Duration(minutes: 29),
      );
      ThingFS secondThing = ThingFS(
        id: "second",
        groupId: id(),
        importance: 1,
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );
      ThingFS thirdThing = ThingFS(
        id: "third",
        groupId: id(),
        importance: 0,
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );

      secondThing = secondThing.copyWith(dependencies: {Dependency.ofThing(firstThing, FinishedStatus.fullyFinished)});

      Set<ThingFS> things = {firstThing, secondThing, thirdThing};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: things,
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 10)),
      );

      expect(result[0], firstThing);
      expect(result[1], firstThing);
      expect(result[2], firstThing);
      expect(result[3], secondThing);
      expect(result[4], thirdThing);
      expect(result.length, 5);
    });

    test("Avoid the Things that are impossible to do because its dependencies are not fully finished", () {
      ThingFS firstThing = ThingFS(
        id: "first",
        groupId: id(),
        importance: 0.5,
        repetitions: 3,
        repetitionsUnit: TimePeriod.total,
        durationMin: const Duration(minutes: 29),
        durationMax: const Duration(minutes: 29),
        wait: 3,
        waitUnit: TimePeriod.minute,
      );
      ThingFS impossibleThing = ThingFS(
        id: "impossibleThing",
        groupId: id(),
        importance: 1,
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );
      ThingFS secondThing = ThingFS(
        id: "second",
        groupId: id(),
        importance: 0,
        durationMin: const Duration(minutes: 5),
        durationMax: const Duration(minutes: 5),
      );

      impossibleThing = impossibleThing.copyWith(dependencies: {Dependency.ofThing(firstThing, FinishedStatus.fullyFinished)});

      Set<ThingFS> things = {firstThing, impossibleThing, secondThing};
      List<ThingFS> result = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: things,
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(result[0], firstThing);
      expect(result[1], secondThing);
      expect(result.length, 2);
    });
  });

  group("Missing dependencies handling", () {
    test("Thing with missing dependency should not be blocked", () {
      // Create a Thing that depends on a non-existent Thing
      String missingThingId = id();
      String missingGroupId = id();

      ThingFS dependantThing = ThingFS(
        id: id(),
        groupId: id(),
        dependencies: {Dependency(thingId: missingThingId, groupId: missingGroupId, completionCriteria: FinishedStatus.temporallyFinished)},
      );

      // The dependant Thing should not be blocked even though its dependency is missing
      expect(dependantThing.hasUnfinishedDependency(date: now, allThings: {dependantThing}), false);
      expect(dependantThing.blocked(date: now, allThings: {dependantThing}, endAvailableTime: now.add(const Duration(days: 1))), false);
    });

    test("Missing dependency is treated as completed in isCompleted", () {
      String missingThingId = id();
      String missingGroupId = id();

      Dependency missingDependency = Dependency(thingId: missingThingId, groupId: missingGroupId, completionCriteria: FinishedStatus.fullyFinished);

      // Missing dependency should be treated as completed (returns true)
      expect(missingDependency.isCompleted(requiredThing: null, date: now), true);
    });

    test("dependenciesThings filters out missing dependencies", () {
      String existingThingId = id();
      String missingThingId = id();
      String groupId = id();

      ThingFS existingRequiredThing = ThingFS(id: existingThingId, groupId: groupId);

      ThingFS dependantThing = ThingFS(
        id: id(),
        groupId: groupId,
        dependencies: {
          Dependency(thingId: existingThingId, groupId: groupId, completionCriteria: FinishedStatus.temporallyFinished),
          Dependency(thingId: missingThingId, groupId: groupId, completionCriteria: FinishedStatus.fullyFinished),
        },
      );

      Map<Dependency, ThingFS> foundDependencies = dependantThing.dependenciesThings(allThings: {dependantThing, existingRequiredThing});

      // Only the existing dependency should be in the map
      expect(foundDependencies.length, 1);
      expect(foundDependencies.values.first.id, existingThingId);
    });

    test("getBest should handle Things with missing dependencies", () {
      String missingThingId = id();

      ThingFS thingWithMissingDep = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0,
        dependencies: {Dependency(thingId: missingThingId, groupId: id(), completionCriteria: FinishedStatus.temporallyFinished)},
      );

      // Should not throw and should return the thing since missing dep is treated as completed
      ThingFS? best = PrioritizationAlgorithm.getBest(allThings: {thingWithMissingDep}, date: now, availableTime: const Duration(hours: 1));

      expect(best, thingWithMissingDep);
    });

    test("getSchedule should handle Things with missing dependencies", () {
      String missingThingId = id();

      ThingFS thing1 = ThingFS(
        id: id(),
        groupId: id(),
        importance: 1.0,
        durationMin: const Duration(minutes: 10),
        durationMax: const Duration(minutes: 10),
      );

      ThingFS thing2 = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5,
        durationMin: const Duration(minutes: 10),
        durationMax: const Duration(minutes: 10),
        dependencies: {Dependency(thingId: missingThingId, groupId: id(), completionCriteria: FinishedStatus.fullyFinished)},
      );

      List<ThingFS> schedule = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {thing1, thing2},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      // Both Things should be in the schedule since missing dependency doesn't block
      expect(schedule.length, 2);
      expect(schedule.contains(thing1), true);
      expect(schedule.contains(thing2), true);
    });

    test("Thing with both missing and existing dependencies", () {
      String existingThingId = id();
      String missingThingId = id();
      String groupId = id();

      ThingFS existingRequiredThing = ThingFS(
        id: existingThingId,
        groupId: groupId,
        completionDates: [], // Not completed
      );

      ThingFS dependantThing = ThingFS(
        id: id(),
        groupId: groupId,
        dependencies: {
          Dependency(thingId: existingThingId, groupId: groupId, completionCriteria: FinishedStatus.temporallyFinished),
          Dependency(thingId: missingThingId, groupId: groupId, completionCriteria: FinishedStatus.fullyFinished),
        },
      );

      // Should be blocked only by the existing unfinished dependency
      expect(dependantThing.hasUnfinishedDependency(date: now, allThings: {dependantThing, existingRequiredThing}), true);

      // Complete the existing dependency
      existingRequiredThing = existingRequiredThing.copyWith(completionDates: [now]);

      // Now should not be blocked (missing dependency treated as completed)
      expect(dependantThing.hasUnfinishedDependency(date: now, allThings: {dependantThing, existingRequiredThing}), false);
    });

    test("PrioritizationAlgorithm importance propagation with missing dependencies", () {
      String missingThingId = id();
      String groupId = id();

      ThingFS lowImportanceThing = ThingFS(id: id(), groupId: groupId, importance: 0.2);

      ThingFS highImportanceThing = ThingFS(
        id: id(),
        groupId: groupId,
        importance: 1.0,
        dependencies: {
          Dependency(thingId: lowImportanceThing.id!, groupId: groupId, completionCriteria: FinishedStatus.temporallyFinished),
          Dependency(thingId: missingThingId, groupId: groupId, completionCriteria: FinishedStatus.fullyFinished),
        },
      );

      // The algorithm should handle importance propagation even with missing dependencies
      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {lowImportanceThing, highImportanceThing},
        date: now,
        availableTime: const Duration(hours: 1),
      );

      // Low importance thing should be selected because high importance thing depends on it
      // (and the missing dependency is treated as completed)
      expect(best, lowImportanceThing);
    });
  });

  // Edge cases for performance optimizations - ensuring the optimized code handles boundary conditions
  group("Performance optimization edge cases", () {
    test("getBest returns null when all things are in avoidSelecting", () {
      ThingFS thing1 = ThingFS(id: id(), groupId: id(), importance: 1.0);
      ThingFS thing2 = ThingFS(id: id(), groupId: id(), importance: 0.5);

      // When all things are in avoidSelecting, should return null
      ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {thing1, thing2},
        avoidSelecting: {thing1, thing2},
        date: now,
        availableTime: const Duration(hours: 1),
      );

      expect(best, null);
    });

    test("getBest handles all things with identical importance", () {
      // All things have the exact same importance - should still select one based on other criteria
      ThingFS thing1 = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5,
        durationMin: const Duration(minutes: 30),
        durationMax: const Duration(minutes: 30),
      );
      ThingFS thing2 = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5,
        durationMin: const Duration(minutes: 10),
        durationMax: const Duration(minutes: 10),
      );
      ThingFS thing3 = ThingFS(
        id: id(),
        groupId: id(),
        importance: 0.5,
        durationMin: const Duration(minutes: 20),
        durationMax: const Duration(minutes: 20),
      );

      ThingFS? best = PrioritizationAlgorithm.getBest(allThings: {thing1, thing2, thing3}, date: now, availableTime: const Duration(hours: 1));

      // Should return thing1 because it has the longest duration (30 min)
      expect(best, thing1);
    });

    test("getBest with single thing returns that thing", () {
      ThingFS singleThing = ThingFS(id: id(), groupId: id(), importance: 0.5);

      ThingFS? best = PrioritizationAlgorithm.getBest(allThings: {singleThing}, date: now, availableTime: const Duration(hours: 1));

      expect(best, singleThing);
    });

    test("dependenciesThings with empty dependencies returns empty map", () {
      ThingFS thingWithNoDeps = ThingFS(id: id(), groupId: id(), dependencies: {});
      ThingFS otherThing = ThingFS(id: id(), groupId: id());

      Map<Dependency, ThingFS> result = thingWithNoDeps.dependenciesThings(allThings: {thingWithNoDeps, otherThing});

      expect(result.isEmpty, true);
    });

    test("dependenciesThings handles allThings with things that have null IDs", () {
      // This tests the lookup map filtering: if (thing.id != null)
      ThingFS thingWithNullId = ThingFS(id: null, groupId: id()); // Unusual but should not crash
      ThingFS existingThing = ThingFS(id: id(), groupId: id());

      ThingFS dependant = ThingFS(id: id(), groupId: id(), dependencies: {Dependency.ofThing(existingThing, FinishedStatus.temporallyFinished)});

      // Should not throw and should find the existing dependency
      Map<Dependency, ThingFS> result = dependant.dependenciesThings(allThings: {thingWithNullId, existingThing, dependant});

      expect(result.length, 1);
      expect(result.values.first, existingThing);
    });

    test("dependantsOfThing returns null when id is null", () {
      ThingFS thingWithNullId = ThingFS(id: null, groupId: id());

      // Should return null early due to null id check
      Map<Dependency, ThingFS>? result = thingWithNullId.dependantsOfThing(allThings: {thingWithNullId});

      expect(result, null);
    });

    test("getBest correctly uses importance fallback when thing not in importanceMap", () {
      // This tests the fallback: importanceMap[thing] ?? thing.importanceComputed(...)
      // This scenario can happen if a thing passes getThingsToDo but wasn't in the original allThings
      // used to build importanceMap (though rare in practice)
      ThingFS thing = ThingFS(id: id(), groupId: id(), importance: 0.8);

      // Call getBest with the thing - it should work correctly
      ThingFS? best = PrioritizationAlgorithm.getBest(allThings: {thing}, date: now, availableTime: const Duration(hours: 1));

      expect(best, thing);
    });

    test("getBest with empty allThings returns null", () {
      ThingFS? best = PrioritizationAlgorithm.getBest(allThings: {}, date: now, availableTime: const Duration(hours: 1));

      expect(best, null);
    });

    test("getSchedule handles empty thingsToSchedule", () {
      List<ThingFS> schedule = PrioritizationAlgorithm.getSchedule(
        thingsToSchedule: {},
        start: now,
        endOfAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(schedule.isEmpty, true);
    });

    test("getThingsToDo with empty allThings returns empty set", () {
      Set<ThingFS> result = PrioritizationAlgorithm.getThingsToDo(
        allThings: {},
        thingsToFilter: {},
        date: now,
        endAvailableTime: now.add(const Duration(hours: 1)),
      );

      expect(result.isEmpty, true);
    });

    test("getBest returns thing with oldest rejection when all else is equal", () {
      // This test verifies that the rejection date sorting is actually applied
      // to the returned result. All things have identical properties except for
      // lastRejection, so the tiebreaker should be: prefer things not recently rejected.
      //
      // We call getBest once (not sortTest which iterates) to ensure the FIRST
      // returned element is the one with the oldest rejection.
      final ThingFS rejectedLongAgo = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(days: 30)));
      final ThingFS rejectedRecently = ThingFS(id: id(), groupId: id(), lastRejection: now.subtract(const Duration(minutes: 5)));
      final ThingFS neverRejected = ThingFS(id: id(), groupId: id(), lastRejection: null);

      // Call getBest with all three - the one never rejected should win
      final ThingFS? best = PrioritizationAlgorithm.getBest(
        allThings: {rejectedRecently, rejectedLongAgo, neverRejected},
        date: now,
        availableTime: const Duration(days: 1),
      );

      expect(best, neverRejected, reason: "Thing with no rejection should be preferred over rejected things");

      // Call getBest with only rejected things - the one rejected longest ago should win
      final ThingFS? bestAmongRejected = PrioritizationAlgorithm.getBest(
        allThings: {rejectedRecently, rejectedLongAgo},
        date: now,
        availableTime: const Duration(days: 1),
      );

      expect(bestAmongRejected, rejectedLongAgo, reason: "Thing rejected 30 days ago should be preferred over thing rejected 5 minutes ago");
    });
  });
}
