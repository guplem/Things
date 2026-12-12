import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// A Thing id is unique only inside its group. These tests pin that a dependency is found by group and id (issue #93).
void main() {
  Dependency dependencyOn(String groupId, String thingId, {FinishedStatus criteria = FinishedStatus.fullyFinished}) =>
      Dependency(thingId: thingId, groupId: groupId, completionCriteria: criteria);

  ThingFS thing(
    String groupId,
    String id, {
    Set<Dependency> dependencies = const <Dependency>{},
    List<DateTime> completionDates = const <DateTime>[],
  }) => ThingFS(id: id, groupId: groupId, name: "$groupId/$id", dependencies: dependencies, completionDates: completionDates);

  final DateTime now = DateTime(2026, 5, 13, 10);

  group("dependenciesThings", () {
    final ThingFS inGroup1 = thing("g1", "t1", dependencies: <Dependency>{dependencyOn("g2", "x")});
    final ThingFS inGroup2 = thing("g2", "t1");
    final Dependency dependency = dependencyOn("g1", "t1");
    final ThingFS dependant = thing("g1", "dependant", dependencies: <Dependency>{dependency});

    // Both orders: a lookup by id only keeps the last Thing with that id, so one order alone could pass by luck.
    test("finds the Thing of the same group when a Thing of another group has the same id", () {
      expect(dependant.dependenciesThings(allThings: <ThingFS>{dependant, inGroup1, inGroup2}), <Dependency, ThingFS>{dependency: inGroup1});
      expect(dependant.dependenciesThings(allThings: <ThingFS>{dependant, inGroup2, inGroup1}), <Dependency, ThingFS>{dependency: inGroup1});
    });

    test("never uses a Thing of another group when the Thing of the dependency is missing", () {
      expect(dependant.dependenciesThings(allThings: <ThingFS>{dependant, inGroup2}), isEmpty);
    });

    test("the dependant is blocked by its own dependency, not by the finished Thing that shares the id", () {
      final ThingFS unfinished = thing("g1", "t1");
      final ThingFS finished = thing("g2", "t1", completionDates: <DateTime>[now.subtract(const Duration(hours: 1))]);
      for (final Set<ThingFS> allThings in <Set<ThingFS>>[
        <ThingFS>{dependant, unfinished, finished},
        <ThingFS>{dependant, finished, unfinished},
      ]) {
        expect(dependant.hasUnfinishedDependency(date: now, allThings: allThings), isTrue);
        expect(
          dependant.blockReason(date: now, endAvailableTime: now.add(const Duration(hours: 8)), allThings: allThings),
          ThingBlockReason.dependency,
        );
      }
    });
  });

  group("dependantsOfThing", () {
    test("returns only the Things that depend on this Thing, not on a Thing of another group with the same id", () {
      final ThingFS inGroup1 = thing("g1", "t1");
      final ThingFS inGroup2 = thing("g2", "t1");
      final ThingFS dependsOnGroup1 = thing("g1", "a", dependencies: <Dependency>{dependencyOn("g1", "t1")});
      final ThingFS dependsOnGroup2 = thing("g1", "b", dependencies: <Dependency>{dependencyOn("g2", "t1")});
      final Set<ThingFS> allThings = <ThingFS>{inGroup1, inGroup2, dependsOnGroup1, dependsOnGroup2};

      expect(inGroup1.dependantsOfThing(allThings: allThings)!.values, <ThingFS>[dependsOnGroup1]);
      expect(inGroup2.dependantsOfThing(allThings: allThings)!.values, <ThingFS>[dependsOnGroup2]);
    });

    test("a Thing that repeats does not report the dependants of a Thing of another group as blocked", () {
      final ThingFS repeats = ThingFS(id: "t1", groupId: "g1", name: "Repeats", repetitionsUnit: TimePeriod.day);
      final ThingFS dependsOnOtherGroup = thing("g1", "b", dependencies: <Dependency>{dependencyOn("g2", "t1")});

      expect(repeats.getDependantsBlockedBecauseRequireThisThingToBeFullyFinished(allThings: <ThingFS>{repeats, dependsOnOtherGroup}), isEmpty);
    });
  });

  group("hasCircularDependencies", () {
    test("reports no cycle when only a Thing of another group with the same id depends back", () {
      final ThingFS start = thing("g1", "a", dependencies: <Dependency>{dependencyOn("g1", "t1")});
      final ThingFS required = thing("g1", "t1");
      final ThingFS sameIdOtherGroup = thing("g2", "t1", dependencies: <Dependency>{dependencyOn("g1", "a")});
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, required, sameIdOtherGroup}), isFalse);
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, sameIdOtherGroup, required}), isFalse);
    });

    test("reports a real cycle when a Thing of another group shares the id of a Thing in the chain", () {
      final ThingFS start = thing("g1", "a", dependencies: <Dependency>{dependencyOn("g1", "t1")});
      final ThingFS required = thing("g1", "t1", dependencies: <Dependency>{dependencyOn("g1", "a")});
      final ThingFS sameIdOtherGroup = thing("g2", "t1");
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, required, sameIdOtherGroup}), isTrue);
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, sameIdOtherGroup, required}), isTrue);
    });

    test("reports no cycle when the chain reaches a Thing of another group that shares the id of the start", () {
      final ThingFS start = thing("g1", "a", dependencies: <Dependency>{dependencyOn("g1", "b")});
      final ThingFS middle = thing("g1", "b", dependencies: <Dependency>{dependencyOn("g2", "a")});
      final ThingFS sameIdAsStart = thing("g2", "a");
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, middle, sameIdAsStart}), isFalse);
      expect(start.hasCircularDependencies(allThings: <ThingFS>{sameIdAsStart, middle, start}), isFalse);
    });

    test("a visited Thing does not hide a Thing of another group with the same id", () {
      // The search visits g1/x first. It must still visit g2/x, which closes the cycle.
      final ThingFS start = thing("g1", "a", dependencies: <Dependency>{dependencyOn("g1", "m")});
      final ThingFS middle = thing("g1", "m", dependencies: <Dependency>{dependencyOn("g1", "x"), dependencyOn("g2", "x")});
      final ThingFS deadEnd = thing("g1", "x");
      final ThingFS closesTheCycle = thing("g2", "x", dependencies: <Dependency>{dependencyOn("g1", "a")});
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, middle, closesTheCycle, deadEnd}), isTrue);
      expect(start.hasCircularDependencies(allThings: <ThingFS>{start, middle, deadEnd, closesTheCycle}), isTrue);
    });
  });
}
