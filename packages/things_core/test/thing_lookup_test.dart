import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// The lookup walks the whole library, so a check of many Things must not build one per Thing (issue #40).
/// The result of a check cannot show how many lookups it built, so these tests read [ThingLookup.buildCount].
void main() {
  final DateTime now = DateTime(2026, 5, 13, 10);
  final DateTime endAvailableTime = now.add(const Duration(hours: 8));

  final ThingFS required = ThingFS(id: "required", groupId: "g", name: "Required");
  final ThingFS free = ThingFS(id: "free", groupId: "g", name: "Free");
  final ThingFS dependant = ThingFS(
    id: "dependant",
    groupId: "g",
    name: "Dependant",
    dependencies: <Dependency>{Dependency(thingId: "required", groupId: "g", completionCriteria: FinishedStatus.fullyFinished)},
  );
  final Set<ThingFS> allThings = <ThingFS>{required, free, dependant};

  setUp(() => ThingLookup.buildCount = 0);

  test("a Thing with no dependencies builds no lookup", () {
    expect(free.blockReason(date: now, endAvailableTime: endAvailableTime, allThings: allThings), isNull);
    expect(free.hasUnfinishedDependency(date: now, allThings: allThings), isFalse);
    expect(free.dependenciesThings(allThings: allThings), isEmpty);
    expect(ThingLookup.buildCount, 0);
  });

  test("a Thing with a dependency builds one lookup when the caller passes none", () {
    expect(dependant.blockReason(date: now, endAvailableTime: endAvailableTime, allThings: allThings), ThingBlockReason.dependency);
    expect(ThingLookup.buildCount, 1);
  });

  test("a check uses the lookup that the caller passes and builds none", () {
    final ThingLookup lookup = ThingLookup(allThings);
    ThingLookup.buildCount = 0;

    expect(dependant.blockReason(date: now, endAvailableTime: endAvailableTime, allThings: allThings, lookup: lookup), ThingBlockReason.dependency);
    expect(dependant.blocked(date: now, endAvailableTime: endAvailableTime, allThings: allThings, lookup: lookup), isTrue);
    expect(dependant.readyToDo(date: now, endAvailableTime: endAvailableTime, allThings: allThings, lookup: lookup), isFalse);
    expect(dependant.hasUnfinishedDependency(date: now, allThings: allThings, lookup: lookup), isTrue);
    expect(dependant.dependenciesThings(allThings: allThings, lookup: lookup).values, <ThingFS>[required]);
    expect(ThingLookup.buildCount, 0);
  });

  // A lookup of other Things would answer for them, and nothing in the result would show it.
  test("a check refuses a lookup that was built from another set of Things", () {
    final ThingFS finished = ThingFS(
      id: "required",
      groupId: "g",
      name: "Required",
      completionDates: <DateTime>[now.subtract(const Duration(hours: 1))],
    );
    final ThingLookup stale = ThingLookup(<ThingFS>{finished, free, dependant});

    expect(() => dependant.dependenciesThings(allThings: allThings, lookup: stale), throwsA(isA<AssertionError>()));
    expect(
      () => dependant.blockReason(date: now, endAvailableTime: endAvailableTime, allThings: allThings, lookup: stale),
      throwsA(isA<AssertionError>()),
    );
  });
}
