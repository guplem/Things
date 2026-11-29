import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 11, 29, 10);
  final ThingFS thing = ThingFS(id: "t1", groupId: "g1", name: "Step 2");
  final ThingFS required = ThingFS(id: "t0", groupId: "g2", name: "Step 1");

  group("ThingMutations.withDependencyOn", () {
    test("adds a dependency like the app's editor: temporarily finished, with the dependant's id", () {
      expect(ThingMutations.withDependencyOn(thing: thing, required: required), <Dependency>{
        Dependency(thingId: "t0", groupId: "g2", completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: "t1"),
      });
    });

    test("keeps an existing dependency on the same Thing as it is, with its own criterion", () {
      final Dependency existing = Dependency(thingId: "t0", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "t1");
      expect(
        ThingMutations.withDependencyOn(
          thing: thing.copyWith(dependencies: <Dependency>{existing}),
          required: required,
        ),
        <Dependency>{existing},
      );
    });
  });

  test("ThingMutations.withoutDependencyOn removes every dependency on that Thing, like the app's dependant editor", () {
    final ThingFS withTwo = thing.copyWith(
      dependencies: <Dependency>{
        Dependency.ofThing(required, FinishedStatus.fullyFinished, dependantThingId: "t1"),
        Dependency(thingId: "t9", groupId: "g1", completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: "t1"),
      },
    );
    expect(
      ThingMutations.withoutDependencyOn(
        thing: withTwo,
        reference: ThingRef(thingId: "t0", groupId: "g2"),
      ).map((Dependency d) => d.thingId),
      <String>["t9"],
    );
  });

  test("ThingMutations.dependenciesChange and needsChange write the field and updateDate, like the app's repository", () {
    final Dependency dependency = Dependency.ofThing(required, FinishedStatus.temporallyFinished, dependantThingId: "t1");
    expect(ThingMutations.dependenciesChange(dependencies: <Dependency>{dependency}, now: now), <String, dynamic>{
      "dependencies": <Object?>[
        <String, Object?>{"thingId": "t0", "groupId": "g2", "dependantThingId": "t1", "completionCriteria": 1},
      ],
      "updateDate": "2026-11-29T10:00:00.000Z",
    });
    expect(ThingMutations.needsChange(needs: <String>{"n1"}, now: now), <String, dynamic>{
      "needs": <Object?>["n1"],
      "updateDate": "2026-11-29T10:00:00.000Z",
    });
  });
}
