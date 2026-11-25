import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1, 12);
  const String nowStored = "2026-01-01T12:00:00.000Z";
  final ThingFS thing = ThingFS(id: "t1", groupId: "g1", name: "Case", description: "Step 1", importance: 2 / 3);

  group("ThingMutations.edit", () {
    test("returns only the stored fields that changed, plus updateDate", () {
      final Map<String, dynamic> fields = ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(description: "Step 2"),
        now: now,
      );
      expect(fields, <String, dynamic>{"description": "Step 2", "updateDate": nowStored});
    });

    test("writes null for a cleared optional field", () {
      final ThingFS dated = thing.copyWith(startDate: DateTime.utc(2026, 2, 1));
      expect(ThingMutations.edit(thing: dated, edited: dated.copyWith(startDate: null), now: now), <String, dynamic>{
        "startDate": null,
        "updateDate": nowStored,
      });
    });

    test("a new importance also clears the legacy priority, like the app's importanceChange", () {
      expect(ThingMutations.edit(thing: thing, edited: thing.copyWith(importance: 1.0), now: now), <String, dynamic>{
        "importance": 1.0,
        "priority": null,
        "updateDate": nowStored,
      });
    });

    test("returns nothing when no field changed", () {
      expect(
        ThingMutations.edit(
          thing: thing,
          edited: thing.copyWith(name: "Case"),
          now: now,
        ),
        isEmpty,
      );
    });

    test("never writes the id or the group id, which live in the document path", () {
      final Map<String, dynamic> fields = ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(id: "x", groupId: "g2"),
        now: now,
      );
      expect(fields, isEmpty);
    });
  });

  group("partial updates of the app", () {
    test("importance writes priority null, the importance and updateDate", () {
      expect(ThingMutations.importance(importance: 1 / 3, now: now), <String, dynamic>{
        "priority": null,
        "importance": 1 / 3,
        "updateDate": nowStored,
      });
    });

    test("durations write both durations and updateDate", () {
      expect(ThingMutations.durations(durationMin: const Duration(minutes: 5), durationMax: const Duration(minutes: 10), now: now), <String, dynamic>{
        "durationMin": 300000000,
        "durationMax": 600000000,
        "updateDate": nowStored,
      });
    });
  });
}
