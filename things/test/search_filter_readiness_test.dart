import "package:flutter_test/flutter_test.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/search/section/model/search_filter.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things_core/things_core.dart" show ThingLookup;

/// The readiness filters of the search check every Thing of the library (issue #40).
void main() {
  LoggedUserService(); // Initialize logged user provider to be able to call its instance during tests

  final DateTime now = DateTime(2000, 10, 20, 10);
  final DateTime endAvailableTime = now.add(const Duration(hours: 8));

  Dependency dependencyOn(ThingFS thing, {FinishedStatus criteria = FinishedStatus.fullyFinished}) => Dependency.ofThing(thing, criteria);

  group("SearchFilter.computeReadiness", () {
    test("pins which Things are blocked and which are ready to do", () {
      final ThingFS free = ThingFS(id: "free", groupId: "g1", name: "Free");
      final ThingFS finished = ThingFS(id: "finished", groupId: "g1", name: "Finished", completionDates: [now.subtract(const Duration(days: 1))]);
      final ThingFS notYet = ThingFS(id: "notYet", groupId: "g1", name: "Starts tomorrow", startDate: now.add(const Duration(days: 1)));
      final ThingFS rejected = ThingFS(id: "rejected", groupId: "g1", name: "Rejected", lastRejection: now.subtract(const Duration(minutes: 5)));
      final ThingFS tooLong = ThingFS(id: "tooLong", groupId: "g1", name: "Too long", durationMin: const Duration(hours: 9));
      final ThingFS waitsForFree = ThingFS(id: "waitsForFree", groupId: "g1", name: "Waits for Free", dependencies: {dependencyOn(free)});
      final ThingFS waitsForFinished = ThingFS(
        id: "waitsForFinished",
        groupId: "g2",
        name: "Waits for Finished",
        dependencies: {dependencyOn(finished)},
      );
      final ThingFS waitsForMissing = ThingFS(
        id: "waitsForMissing",
        groupId: "g2",
        name: "Waits for a missing Thing",
        dependencies: {Dependency(thingId: "missing", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished)},
      );
      // The same id as "free", in another group, and finished: it must not unblock "waitsForFree".
      final ThingFS sameIdOtherGroup = ThingFS(
        id: "free",
        groupId: "g2",
        name: "Other Free",
        completionDates: [now.subtract(const Duration(days: 1))],
      );
      final Set<ThingFS> allThings = {free, finished, notYet, rejected, tooLong, waitsForFree, waitsForFinished, waitsForMissing, sameIdOtherGroup};

      final ({Map<ThingFS, bool> blocked, Map<ThingFS, bool> readyToDo}) readiness = SearchFilter.computeReadiness(
        allThings: allThings,
        date: now,
        endAvailableTime: endAvailableTime,
      );

      Set<String> namesWhere(Map<ThingFS, bool> states) => {
        for (final MapEntry<ThingFS, bool> entry in states.entries)
          if (entry.value) entry.key.name!,
      };
      expect(readiness.blocked.keys.toSet(), allThings);
      expect(readiness.readyToDo.keys.toSet(), allThings);
      expect(namesWhere(readiness.blocked), {"Finished", "Starts tomorrow", "Rejected", "Too long", "Waits for Free", "Other Free"});
      expect(namesWhere(readiness.readyToDo), {"Free", "Waits for Finished", "Waits for a missing Thing"});
    });

    // The states alone cannot show how many lookups the call built, so this test reads the counter.
    for (final int count in [20, 200]) {
      test("builds one lookup for a library of $count Things that all have a dependency", () {
        final List<ThingFS> things = [ThingFS(id: "t0", groupId: "g", name: "Thing 0")];
        for (int i = 1; i < count; i++) {
          things.add(ThingFS(id: "t$i", groupId: "g", name: "Thing $i", dependencies: {dependencyOn(things[i - 1])}));
        }
        final Set<ThingFS> allThings = things.toSet();
        ThingLookup.buildCount = 0;

        final ({Map<ThingFS, bool> blocked, Map<ThingFS, bool> readyToDo}) readiness = SearchFilter.computeReadiness(
          allThings: allThings,
          date: now,
          endAvailableTime: endAvailableTime,
        );

        expect(ThingLookup.buildCount, 1);
        // Only the first Thing depends on nothing, so it is the one Thing that is ready.
        expect(
          readiness.readyToDo.entries.where((MapEntry<ThingFS, bool> entry) => entry.value).map((MapEntry<ThingFS, bool> entry) => entry.key.id),
          ["t0"],
        );
        expect(readiness.blocked.values.where((bool isBlocked) => isBlocked).length, count - 1);
      });
    }
  });
}
