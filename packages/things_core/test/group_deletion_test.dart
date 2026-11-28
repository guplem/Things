import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 11, 28, 10);
  const String nowStored = "2026-11-28T10:00:00.000Z";

  ThingFS thingIn(String groupId, String id, {Set<Dependency> dependencies = const <Dependency>{}}) =>
      ThingFS(id: id, groupId: groupId, name: id, dependencies: dependencies);
  Dependency on(String groupId, String thingId, String dependantId) =>
      Dependency(thingId: thingId, groupId: groupId, completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: dependantId);

  group("GroupDeletion.plan: the Things to delete", () {
    test("deletes every Thing of the group, in batches of at most maxThingWritesPerCommit", () {
      final Set<ThingFS> things = <ThingFS>{for (int i = 0; i < 23; i++) thingIn("g1", "t$i"), thingIn("g2", "other")};
      final GroupDeletionPlan plan = GroupDeletion.plan(
        groupId: "g1",
        allThings: things,
        user: UserFS(id: "u1"),
        now: now,
      );
      expect(plan.thingDeleteBatches.map((List<ThingFS> batch) => batch.length), <int>[10, 10, 3]);
      expect(plan.thingsToDelete.map((ThingFS t) => t.id).toSet(), <String>{for (int i = 0; i < 23; i++) "t$i"});
      expect(GroupDeletion.maxThingWritesPerCommit, 10);
    });

    test("a group without Things deletes nothing but the group", () {
      final GroupDeletionPlan plan = GroupDeletion.plan(
        groupId: "g1",
        allThings: <ThingFS>{thingIn("g2", "x")},
        user: UserFS(id: "u1"),
        now: now,
      );
      expect(plan.thingDeleteBatches, isEmpty);
      expect(plan.dependantUpdates, isEmpty);
    });
  });

  group("GroupDeletion.plan: dependants in other groups", () {
    test("drops each dependency on the deleted group, also on a Thing that a failed earlier try already deleted", () {
      final ThingFS dependant = thingIn("g2", "d", dependencies: <Dependency>{on("g1", "t1", "d"), on("g1", "gone", "d"), on("g3", "keep", "d")});
      final ThingFS sameGroup = thingIn("g1", "t2", dependencies: <Dependency>{on("g1", "t1", "t2")});
      final GroupDeletionPlan plan = GroupDeletion.plan(
        groupId: "g1",
        allThings: <ThingFS>{thingIn("g1", "t1"), sameGroup, dependant, thingIn("g3", "keep")},
        user: UserFS(id: "u1"),
        now: now,
      );
      // The Things of the deleted group are deleted, not rewritten.
      expect(plan.dependantUpdates.keys.map((ThingFS t) => t.id), <String>["d"]);
      expect(plan.dependantUpdates.values.single, <String, dynamic>{
        "dependencies": <Map<String, dynamic>>[on("g3", "keep", "d").toMap()],
        "updateDate": nowStored,
      });
    });
  });

  group("GroupDeletion.plan: the user document", () {
    test("clears the active Thing of the deleted group and prunes the group from avoidedGroups and unmetGroupNeeds", () {
      final UserFS user = UserFS(
        id: "u1",
        activeThing: "t1",
        activeThingGroup: "g1",
        avoidedGroups: <String>{"g1", "g2"},
        unmetNeeds: <String, Set<String>>{
          "g1": <String>{"n1"},
          "g2": <String>{"n2"},
        },
      );
      final GroupDeletionPlan plan = GroupDeletion.plan(groupId: "g1", allThings: <ThingFS>{thingIn("g1", "t1")}, user: user, now: now);
      expect(plan.userFields, <String, dynamic>{
        "activeThing": null,
        "activeThingGroup": null,
        "activeThingSetDate": nowStored,
        "avoidedGroups": <String>["g2"],
        "unmetGroupNeeds": <String, dynamic>{
          "g2": <String>["n2"],
        },
      });
    });

    test("changes nothing when the user does not refer to the group", () {
      final UserFS user = UserFS(id: "u1", activeThing: "x", activeThingGroup: "g2", avoidedGroups: <String>{"g2"});
      expect(GroupDeletion.plan(groupId: "g1", allThings: <ThingFS>{}, user: user, now: now).userFields, isEmpty);
    });
  });
}
