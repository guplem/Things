import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  test("the four levels have the exact values of the app's slider (0 to 1 in 3 divisions)", () {
    expect(ImportanceLevel.values.map((ImportanceLevel level) => level.value), <double>[0, 1 / 3, 2 / 3, 1]);
  });

  test("the default importance of a new Thing is the mandatory level", () {
    expect(ThingFS(groupId: "g").importance, ImportanceLevel.mandatory.value);
  });

  test("of() groups any value like the app's labels", () {
    expect(ImportanceLevel.of(0.0), ImportanceLevel.negligible);
    expect(ImportanceLevel.of(0.24), ImportanceLevel.negligible);
    expect(ImportanceLevel.of(0.25), ImportanceLevel.desirable);
    expect(ImportanceLevel.of(1 / 3), ImportanceLevel.desirable);
    expect(ImportanceLevel.of(0.5), ImportanceLevel.mandatory);
    expect(ImportanceLevel.of(2 / 3), ImportanceLevel.mandatory);
    expect(ImportanceLevel.of(0.75), ImportanceLevel.critical);
    expect(ImportanceLevel.of(1.0), ImportanceLevel.critical);
  });
}
