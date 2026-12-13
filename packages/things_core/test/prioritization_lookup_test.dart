import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// The pick of the next Thing and the list of the Things to do read the dependencies of every Thing (issue #110).
/// These tests pin the results on a library that has each kind of dependency.
void main() {
  final DateTime now = DateTime(2000, 10, 10, 10);
  const Duration hour = Duration(hours: 1);

  Dependency dependencyOn(String thingId, String groupId) =>
      Dependency(thingId: thingId, groupId: groupId, completionCriteria: FinishedStatus.fullyFinished);

  ThingFS? best(Set<ThingFS> things, {Set<ThingFS> avoidSelecting = const <ThingFS>{}}) => Prioritization.getBest(
    allThings: things,
    avoidSelecting: avoidSelecting,
    date: now,
    availableTime: hour,
    avoidedGroups: const <String>{},
    groupAvoidanceType: GroupAvoidanceType.deprioritize,
    minimumImportance: 0.0,
    validNeedIdsByGroup: const <String, Set<String>>{},
  );

  Set<ThingFS> thingsToDo(Set<ThingFS> things, {required bool onlyDoableNow}) => Prioritization.getThingsToDo(
    allThings: things,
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

    test("getThingsToDo returns every Thing that needs work when it does not check what can be done now", () {
      expect(names(thingsToDo(library, onlyDoableNow: false)), names(library.difference(<ThingFS>{finished})));
    });

    test("getBest picks the Thing that the most important Thing waits for", () {
      expect(best(library), low);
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
}
