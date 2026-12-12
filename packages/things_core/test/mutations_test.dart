// Tests for the pure part of each mutation: given the current data and `now`,
// the core returns the document, or the stored fields, to write. The app (and a
// CLI) only send the result to Firestore.

import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2000, 10, 10, 10);
  const Duration day = Duration(days: 1);
  String stored(DateTime date) => date.toUtc().toIso8601String();

  group("ThingMutations.create", () {
    test("builds a new Thing with the trimmed name and the update date", () {
      final ThingFS thing = ThingMutations.create(groupId: "g", name: "  Water the plants ", now: now);
      expect(thing.id, isNull);
      expect(thing.groupId, "g");
      expect(thing.name, "Water the plants");
      expect(thing.updateDate, now);
    });

    test("stores a blank name as null", () {
      expect(ThingMutations.create(groupId: "g", name: "   ", now: now).name, isNull);
    });
  });

  group("ThingMutations.complete", () {
    test("adds the completion date, keeps the dates sorted, and sets the update date", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g", completionDates: [now, now.subtract(day * 2)]);
      final Map<String, dynamic> fields = ThingMutations.complete(thing: thing, completionDate: now.subtract(day), now: now);
      expect(fields, {
        "completionDates": [stored(now.subtract(day * 2)), stored(now.subtract(day)), stored(now)],
        "updateDate": stored(now),
      });
    });

    test("does not change the given Thing", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g");
      ThingMutations.complete(thing: thing, completionDate: now, now: now);
      expect(thing.completionDates, isEmpty);
    });

    test("the written fields make the Thing finished when read back", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g");
      final Map<String, dynamic> fields = ThingMutations.complete(thing: thing, completionDate: now, now: now);
      final ThingFS updated = ThingFSMapper.fromMap({...thing.toMap(), ...fields});
      expect(updated.fullyFinished(date: now.add(day)), isTrue);
    });
  });

  group("ThingMutations.removeCompletion", () {
    test("removes the given completion date and sets the update date", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g", completionDates: [now.subtract(day), now]);
      expect(ThingMutations.removeCompletion(thing: thing, completionDate: now.subtract(day), now: now), {
        "completionDates": [stored(now)],
        "updateDate": stored(now),
      });
    });
  });

  group("ThingMutations.reject", () {
    test("sets the last rejection and the update date to now", () {
      expect(ThingMutations.reject(now: now), {"lastRejection": stored(now), "updateDate": stored(now)});
    });
  });

  group("ThingMutations.softDeleteSwitch", () {
    test("deletes a Thing that is not deleted", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g");
      expect(ThingMutations.softDeleteSwitch(thing: thing, now: now), {"deletionDate": stored(now), "updateDate": stored(now)});
    });

    test("restores a deleted Thing", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g", deletionDate: now.subtract(day));
      expect(ThingMutations.softDeleteSwitch(thing: thing, now: now), {"deletionDate": null, "updateDate": stored(now)});
    });

    test("forceDeleted deletes even a deleted Thing again", () {
      final ThingFS thing = ThingFS(id: "t", groupId: "g", deletionDate: now.subtract(day));
      expect(ThingMutations.softDeleteSwitch(thing: thing, forceDeleted: true, now: now), {"deletionDate": stored(now), "updateDate": stored(now)});
    });
  });

  group("ThingMutations.deletionStage", () {
    ThingDeletionStage stage(ThingFS thing) =>
        ThingMutations.deletionStage(thing: thing, daysFromFinalizedUntilSoftDeleted: 7, daysFromSoftDeletedToPermanentlyDeleted: 30, now: now);

    test("soft deletes a Thing finished longer ago than the limit", () {
      expect(stage(ThingFS(id: "t", groupId: "g", completionDates: [now.subtract(day * 8)])), ThingDeletionStage.softDelete);
    });

    test("keeps a Thing finished more recently than the limit", () {
      expect(stage(ThingFS(id: "t", groupId: "g", completionDates: [now.subtract(day * 6)])), ThingDeletionStage.none);
    });

    test("keeps a Thing that is not finished", () {
      expect(
        stage(ThingFS(id: "t", groupId: "g", repetitionsUnit: TimePeriod.day, completionDates: [now.subtract(day * 8)])),
        ThingDeletionStage.none,
      );
    });

    test("keeps a finished Thing that was never completed (it has no completion date to count from)", () {
      expect(stage(ThingFS(id: "t", groupId: "g", repetitionsUnit: TimePeriod.day, finishDate: now.subtract(day * 100))), ThingDeletionStage.none);
    });

    test("permanently deletes a Thing soft deleted longer ago than the limit", () {
      expect(stage(ThingFS(id: "t", groupId: "g", deletionDate: now.subtract(day * 31))), ThingDeletionStage.hardDelete);
    });

    test("keeps a Thing soft deleted more recently than the limit", () {
      expect(stage(ThingFS(id: "t", groupId: "g", deletionDate: now.subtract(day * 29))), ThingDeletionStage.none);
    });
  });

  group("ThingMutations.dependantsWithoutDependencyOn", () {
    test("removes the dependency on the deleted Thing from each dependant and keeps the other dependencies", () {
      final Dependency onDeleted = Dependency(thingId: "deleted", groupId: "g", completionCriteria: FinishedStatus.fullyFinished);
      final Dependency onOther = Dependency(thingId: "other", groupId: "g", completionCriteria: FinishedStatus.temporallyFinished);
      final ThingFS dependant = ThingFS(id: "a", groupId: "g", dependencies: {onDeleted, onOther});
      final ThingFS unrelated = ThingFS(id: "b", groupId: "g", dependencies: {onOther});

      final Set<ThingFS> result = ThingMutations.dependantsWithoutDependencyOn(
        reference: ThingRef(thingId: "deleted", groupId: "g"),
        allThings: {dependant, unrelated},
      );

      expect(result.length, 1);
      expect(result.single.id, "a");
      expect(result.single.dependencies, {onOther});
    });

    // A Thing id is unique only inside its group (issue #93). The delete of g1/t1 must not touch a dependency on g2/t1.
    test("keeps a dependency on a Thing of another group that has the same id", () {
      final Dependency onDeleted = Dependency(thingId: "t1", groupId: "g1", completionCriteria: FinishedStatus.fullyFinished);
      final Dependency onSameIdOtherGroup = Dependency(thingId: "t1", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished);
      final ThingFS dependsOnBoth = ThingFS(id: "a", groupId: "g1", dependencies: {onDeleted, onSameIdOtherGroup});
      final ThingFS dependsOnOtherGroupOnly = ThingFS(id: "b", groupId: "g2", dependencies: {onSameIdOtherGroup});

      final Set<ThingFS> result = ThingMutations.dependantsWithoutDependencyOn(
        reference: ThingRef(thingId: "t1", groupId: "g1"),
        allThings: {dependsOnBoth, dependsOnOtherGroupOnly},
      );

      expect(result.map((ThingFS thing) => thing.id), ["a"]);
      expect(result.single.dependencies, {onSameIdOtherGroup});
    });
  });

  group("UserMutations.setActiveThing", () {
    final ThingFS thing = ThingFS(id: "t", groupId: "g");

    test("sets the new active Thing and the date it was set", () {
      expect(UserMutations.setActiveThing(user: UserFS(), newThing: thing, removeActiveThingIfEqualsGivenThing: false, now: now), {
        "activeThing": "t",
        "activeThingGroup": "g",
        "activeThingSetDate": stored(now),
      });
    });

    test("clears the active Thing when there is no new Thing", () {
      expect(
        UserMutations.setActiveThing(
          user: UserFS(activeThing: "t"),
          newThing: null,
          removeActiveThingIfEqualsGivenThing: true,
          now: now,
        ),
        {"activeThing": null, "activeThingGroup": null, "activeThingSetDate": stored(now)},
      );
    });

    test("clears the active Thing when it is the given Thing and removal is asked", () {
      final Map<String, dynamic> fields = UserMutations.setActiveThing(
        user: UserFS(activeThing: "t", activeThingGroup: "g"),
        newThing: thing,
        removeActiveThingIfEqualsGivenThing: true,
        now: now,
      );
      expect(fields["activeThing"], isNull);
      expect(fields["activeThingGroup"], isNull);
      expect(fields["activeThingSetDate"], stored(now));
    });
  });
}
