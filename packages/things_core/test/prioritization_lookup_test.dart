import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// The pick of the next Thing and the list of the Things to do read the dependencies of every Thing (issue #110).
/// These tests pin the results on a library that has each kind of dependency.
///
/// A lookup walks the whole library, so one call must build one lookup, not one per Thing. The result of a call cannot
/// show how many lookups it built, so the cost tests read [ThingLookup.buildCount].
void main() {
  final DateTime now = DateTime(2000, 10, 10, 10);
  const Duration hour = Duration(hours: 1);

  Dependency dependencyOn(String thingId, String groupId) =>
      Dependency(thingId: thingId, groupId: groupId, completionCriteria: FinishedStatus.fullyFinished);

  ThingFS? best(Set<ThingFS> things, {Set<ThingFS> avoidSelecting = const <ThingFS>{}, ThingLookup? lookup}) => Prioritization.getBest(
    allThings: things,
    lookup: lookup,
    avoidSelecting: avoidSelecting,
    date: now,
    availableTime: hour,
    avoidedGroups: const <String>{},
    groupAvoidanceType: GroupAvoidanceType.deprioritize,
    minimumImportance: 0.0,
    validNeedIdsByGroup: const <String, Set<String>>{},
  );

  Set<ThingFS> thingsToDo(Set<ThingFS> things, {required bool onlyDoableNow, ThingLookup? lookup}) => Prioritization.getThingsToDo(
    allThings: things,
    lookup: lookup,
    thingsToFilter: things.toSet(),
    date: now,
    endAvailableTime: now.add(hour),
    includeOnlyThoseThatCanBeDoneAtGivenDate: onlyDoableNow,
    minimumImportance: 0.0,
    avoidedGroups: const <String>{},
    groupAvoidanceType: GroupAvoidanceType.deprioritize,
    validNeedIdsByGroup: const <String, Set<String>>{},
  );

  Set<String> names(Iterable<ThingFS> things) => <String>{for (final ThingFS thing in things) thing.name!};

  group("results on a library with each kind of dependency", () {
    final ThingFS free = ThingFS(id: "free", groupId: "g1", name: "Free", importance: 0.5);
    final ThingFS finished = ThingFS(
      id: "finished",
      groupId: "g1",
      name: "Finished",
      importance: 0.5,
      completionDates: <DateTime>[now.subtract(const Duration(days: 1))],
    );
    final ThingFS notYet = ThingFS(id: "notYet", groupId: "g1", name: "Starts tomorrow", importance: 1, startDate: now.add(const Duration(days: 1)));
    final ThingFS low = ThingFS(id: "low", groupId: "g1", name: "Low", importance: 0.1);
    final ThingFS waitsForLow = ThingFS(
      id: "waitsForLow",
      groupId: "g1",
      name: "Waits for Low",
      importance: 0.9,
      dependencies: <Dependency>{dependencyOn("low", "g1")},
    );
    final ThingFS waitsForFinished = ThingFS(
      id: "waitsForFinished",
      groupId: "g1",
      name: "Waits for Finished",
      importance: 0.4,
      dependencies: <Dependency>{dependencyOn("finished", "g1")},
    );
    final ThingFS waitsForMissing = ThingFS(
      id: "waitsForMissing",
      groupId: "g1",
      name: "Waits for a missing Thing",
      importance: 0.3,
      dependencies: <Dependency>{dependencyOn("missing", "g1")},
    );
    // The same id as "finished", in another group, and not finished: it blocks only the Thing of its own group.
    final ThingFS sameIdOtherGroup = ThingFS(id: "finished", groupId: "g2", name: "Other Finished", importance: 0.2);
    final ThingFS waitsForOther = ThingFS(
      id: "waitsForOther",
      groupId: "g2",
      name: "Waits for Other Finished",
      importance: 0.6,
      dependencies: <Dependency>{dependencyOn("finished", "g2")},
    );
    final Set<ThingFS> library = <ThingFS>{
      free,
      finished,
      notYet,
      low,
      waitsForLow,
      waitsForFinished,
      waitsForMissing,
      sameIdOtherGroup,
      waitsForOther,
    };

    test("getThingsToDo returns the Things that can be done now", () {
      expect(names(thingsToDo(library, onlyDoableNow: true)), <String>{
        "Free",
        "Low",
        "Waits for Finished",
        "Waits for a missing Thing",
        "Other Finished",
      });
    });

    test("getThingsToDo returns the same Things with a lookup that the caller passes", () {
      expect(names(thingsToDo(library, onlyDoableNow: true, lookup: ThingLookup(library))), <String>{
        "Free",
        "Low",
        "Waits for Finished",
        "Waits for a missing Thing",
        "Other Finished",
      });
    });

    test("getThingsToDo returns every Thing that needs work when it does not check what can be done now", () {
      expect(names(thingsToDo(library, onlyDoableNow: false)), names(library.difference(<ThingFS>{finished})));
    });

    test("getBest picks the Thing that the most important Thing waits for", () {
      expect(best(library), low);
    });

    test("getBest picks the same Thing with a lookup that the caller passes", () {
      expect(best(library, lookup: ThingLookup(library)), best(library));
      expect(best(library, lookup: ThingLookup(library)), low);
    });

    test("getBest then picks the Thing that the next most important blocked Thing waits for", () {
      expect(best(library, avoidSelecting: <ThingFS>{low}), sameIdOtherGroup);
      expect(best(library, avoidSelecting: <ThingFS>{low, sameIdOtherGroup}), free);
    });

    test("getSorted returns the Things from best to worst", () {
      final List<ThingFS> sorted = Prioritization.getSorted(
        allThings: library.toSet(),
        date: now,
        endAvailableTime: now.add(hour),
        avoidedGroups: const <String>{},
        groupAvoidanceType: GroupAvoidanceType.deprioritize,
        minimumImportance: 0.0,
        validNeedIdsByGroup: const <String, Set<String>>{},
      );
      expect(sorted.map((ThingFS thing) => thing.name).toList(), <String>[
        "Low",
        "Waits for Low",
        "Other Finished",
        "Waits for Other Finished",
        "Free",
        "Waits for Finished",
        "Waits for a missing Thing",
      ]);
    });
  });

  group("one call builds one lookup", () {
    final GroupFS groupOfChain = GroupFS(id: "g", name: "Group");
    final UserFS user = UserFS(id: "u1");

    // Every Thing but the first has a dependency, so every Thing but the first asks for a lookup.
    Set<ThingFS> chain(int size) => <ThingFS>{
      ThingFS(id: "t0", groupId: "g", name: "t0"),
      for (int i = 1; i < size; i++) ThingFS(id: "t$i", groupId: "g", name: "t$i", dependencies: <Dependency>{dependencyOn("t${i - 1}", "g")}),
    };

    for (final int size in <int>[20, 200]) {
      test("getBest builds one lookup for $size Things", () {
        final Set<ThingFS> things = chain(size);
        ThingLookup.buildCount = 0;

        expect(best(things)!.name, "t0");
        expect(ThingLookup.buildCount, 1);
      });

      test("pickActiveThing builds one lookup for $size Things", () {
        final Set<ThingFS> things = chain(size);
        ThingLookup.buildCount = 0;

        final ThingFS? picked = Prioritization.pickActiveThing(
          user: user,
          allThings: things,
          groups: <GroupFS>[groupOfChain],
          date: now,
          availableTime: hour,
        );
        expect(picked!.name, "t0");
        expect(ThingLookup.buildCount, 1);
      });

      test("getThingsToDo builds one lookup for $size Things", () {
        final Set<ThingFS> things = chain(size);
        ThingLookup.buildCount = 0;

        expect(names(thingsToDo(things, onlyDoableNow: true)), <String>{"t0"});
        expect(ThingLookup.buildCount, 1);
      });

      test("getThingsToDo builds no lookup for $size Things when the caller passes one", () {
        final Set<ThingFS> things = chain(size);
        final ThingLookup lookup = ThingLookup(things);
        ThingLookup.buildCount = 0;

        expect(names(thingsToDo(things, onlyDoableNow: true, lookup: lookup)), <String>{"t0"});
        expect(ThingLookup.buildCount, 0);
      });

      test("heldBackByUnmetNeeds builds one lookup for $size Things", () {
        final Set<ThingFS> things = chain(size);
        ThingLookup.buildCount = 0;

        expect(
          Prioritization.heldBackByUnmetNeeds(user: user, allThings: things, groups: <GroupFS>[groupOfChain], date: now, availableTime: hour),
          isEmpty,
        );
        expect(ThingLookup.buildCount, 1);
      });
    }

    test("the pick and the Things that a Need holds back build no lookup when the caller passes one", () {
      final Set<ThingFS> things = chain(200);
      final ThingLookup lookup = ThingLookup(things);
      ThingLookup.buildCount = 0;

      expect(best(things, lookup: lookup)!.name, "t0");
      expect(
        Prioritization.pickActiveThing(
          user: user,
          allThings: things,
          lookup: lookup,
          groups: <GroupFS>[groupOfChain],
          date: now,
          availableTime: hour,
        )!.name,
        "t0",
      );
      expect(
        Prioritization.heldBackByUnmetNeeds(
          user: user,
          allThings: things,
          lookup: lookup,
          groups: <GroupFS>[groupOfChain],
          date: now,
          availableTime: hour,
        ),
        isEmpty,
      );
      expect(ThingLookup.buildCount, 0);
    });

    test("heldBackByUnmetNeeds returns the same Things with and without a lookup that the caller passes", () {
      final GroupFS groupWithNeed = GroupFS(
        id: "g",
        name: "Group",
        needs: <NeedDefinition>{NeedDefinition(id: "n1", name: "Car")},
      );
      final UserFS userWithoutCar = UserFS(
        id: "u1",
        unmetNeeds: <String, Set<String>>{
          "g": <String>{"n1"},
        },
      );
      final ThingFS done = ThingFS(id: "done", groupId: "g", name: "Done", completionDates: <DateTime>[now.subtract(const Duration(days: 1))]);
      final ThingFS open = ThingFS(id: "open", groupId: "g", name: "Open");
      final ThingFS needsCar = ThingFS(id: "needsCar", groupId: "g", name: "Needs the car", needs: <String>{"n1"});
      final ThingFS needsCarAfterDone = ThingFS(
        id: "needsCarAfterDone",
        groupId: "g",
        name: "Needs the car, waits for Done",
        needs: <String>{"n1"},
        dependencies: <Dependency>{dependencyOn("done", "g")},
      );
      // Its open dependency blocks it with or without the car, so the Need does not hold it back.
      final ThingFS needsCarAfterOpen = ThingFS(
        id: "needsCarAfterOpen",
        groupId: "g",
        name: "Needs the car, waits for Open",
        needs: <String>{"n1"},
        dependencies: <Dependency>{dependencyOn("open", "g")},
      );
      final Set<ThingFS> things = <ThingFS>{done, open, needsCar, needsCarAfterDone, needsCarAfterOpen};
      Set<ThingFS> heldBack({ThingLookup? lookup}) => Prioritization.heldBackByUnmetNeeds(
        user: userWithoutCar,
        allThings: things,
        lookup: lookup,
        groups: <GroupFS>[groupWithNeed],
        date: now,
        availableTime: hour,
      );

      ThingLookup.buildCount = 0;
      expect(heldBack(), <ThingFS>{needsCar, needsCarAfterDone});
      expect(ThingLookup.buildCount, 1);

      final ThingLookup lookup = ThingLookup(things);
      ThingLookup.buildCount = 0;
      expect(heldBack(lookup: lookup), <ThingFS>{needsCar, needsCarAfterDone});
      expect(ThingLookup.buildCount, 0);
    });

    test("getThingsToDo builds no lookup when it does not check what can be done now", () {
      final Set<ThingFS> things = chain(20);
      ThingLookup.buildCount = 0;

      expect(thingsToDo(things, onlyDoableNow: false), things);
      expect(ThingLookup.buildCount, 0);
    });

    // A lookup of other Things would answer for them, and nothing in the result would show it.
    test("each call refuses a lookup that was built from another set of Things", () {
      final Set<ThingFS> things = chain(20);
      final ThingLookup stale = ThingLookup(chain(20));

      expect(() => thingsToDo(things, onlyDoableNow: true, lookup: stale), throwsA(isA<AssertionError>()));
      expect(() => best(things, lookup: stale), throwsA(isA<AssertionError>()));
      expect(
        () => Prioritization.heldBackByUnmetNeeds(
          user: user,
          allThings: things,
          lookup: stale,
          groups: <GroupFS>[groupOfChain],
          date: now,
          availableTime: hour,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    // No Thing reads the lookup on these paths. With no dependency check, only the check at the start of getThingsToDo can
    // refuse it; the pick and heldBackByUnmetNeeds rely on the checks of the calls that they make.
    test("each call refuses a stale lookup even when no Thing reads it", () {
      final Set<ThingFS> things = chain(20);
      expect(() => thingsToDo(things, onlyDoableNow: false, lookup: ThingLookup(chain(20))), throwsA(isA<AssertionError>()));

      Set<ThingFS> withoutDependencies() => <ThingFS>{for (int i = 0; i < 20; i++) ThingFS(id: "t$i", groupId: "g", name: "t$i")};
      final Set<ThingFS> freeThings = withoutDependencies();
      final ThingLookup stale = ThingLookup(withoutDependencies());

      expect(() => best(freeThings, lookup: stale), throwsA(isA<AssertionError>()));
      expect(
        () => Prioritization.heldBackByUnmetNeeds(
          user: user,
          allThings: freeThings,
          lookup: stale,
          groups: <GroupFS>[groupOfChain],
          date: now,
          availableTime: hour,
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
