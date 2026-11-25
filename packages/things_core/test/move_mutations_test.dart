import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1, 12);

  group("ThingMutations.reconcileNeeds", () {
    final GroupFS source = GroupFS(
      id: "g1",
      needs: <NeedDefinition>{
        NeedDefinition(id: "n1", name: "Car"),
        NeedDefinition(id: "n2", name: "Laptop"),
      },
    );
    final GroupFS target = GroupFS(
      id: "g2",
      needs: <NeedDefinition>{NeedDefinition(id: "m1", name: "  car ")},
    );

    test("maps each Need by its normalized name and creates the missing ones for the target group", () {
      final NeedReconciliation result = ThingMutations.reconcileNeeds(thingNeeds: <String>{"n1", "n2"}, sourceGroup: source, targetGroup: target);

      expect(result.needsToAdd.map((NeedDefinition need) => need.name), <String>["Laptop"]);
      expect(result.needIds, <String>{"m1", result.needsToAdd.single.id});
    });

    test("drops a Need that the source group does not define", () {
      final NeedReconciliation result = ThingMutations.reconcileNeeds(thingNeeds: <String>{"ghost"}, sourceGroup: source, targetGroup: target);
      expect(result.needIds, isEmpty);
      expect(result.needsToAdd, isEmpty);
    });
  });

  group("ThingMutations.dependantsPointedTo", () {
    test("points the dependencies on the old Thing to its new place, with a new updateDate, and keeps the others", () {
      final Dependency onOld = Dependency(thingId: "t1", groupId: "g1", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "d1");
      final Dependency onOther = Dependency(thingId: "t9", groupId: "g1", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "d1");
      final ThingFS dependant = ThingFS(id: "d1", groupId: "g1", dependencies: <Dependency>{onOld, onOther});
      final ThingFS unrelated = ThingFS(id: "u1", groupId: "g1", dependencies: <Dependency>{onOther});
      final ThingFS moved = ThingFS(id: "t1", groupId: "g1");

      final Set<ThingFS> result = ThingMutations.dependantsPointedTo(
        oldReference: ThingRef(thingId: "t1", groupId: "g1"),
        newReference: ThingRef(thingId: "t2", groupId: "g2"),
        allThings: <ThingFS>{dependant, unrelated, moved},
        now: now,
      );

      expect(result.single.id, "d1");
      expect(result.single.updateDate, now);
      expect(result.single.dependencies, <Dependency>{
        Dependency(thingId: "t2", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "d1"),
        onOther,
      });
    });
  });
}
