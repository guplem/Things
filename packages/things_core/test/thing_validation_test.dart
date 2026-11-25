import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  group("invalidReason", () {
    test("a Thing with a name or a description is valid", () {
      expect(ThingFS(id: "a", groupId: "g", name: "Read").invalidReason(allThings: <ThingFS>{}), isNull);
      expect(ThingFS(id: "a", groupId: "g", description: "Only a description").invalidReason(allThings: <ThingFS>{}), isNull);
    });

    test("a Thing needs a name or a description that is not only spaces", () {
      expect(
        ThingFS(id: "a", groupId: "g", name: "  ", description: "").invalidReason(allThings: <ThingFS>{}),
        ThingInvalidReason.nameOrDescriptionRequired,
      );
    });

    test("a Thing cannot depend on itself through other Things", () {
      final ThingFS a = ThingFS(
        id: "a",
        groupId: "g",
        name: "A",
        dependencies: <Dependency>{Dependency(thingId: "b", groupId: "g", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "a")},
      );
      final ThingFS b = ThingFS(
        id: "b",
        groupId: "g",
        name: "B",
        dependencies: <Dependency>{Dependency(thingId: "a", groupId: "g", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "b")},
      );
      expect(a.invalidReason(allThings: <ThingFS>{a, b}), ThingInvalidReason.circularDependencies);
    });
  });
}
