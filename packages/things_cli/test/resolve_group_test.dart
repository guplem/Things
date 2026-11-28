import "package:test/test.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_core/things_core.dart";

void main() {
  ThingsLibrary libraryWith(Map<String, String> namesById) => ThingsLibrary(
    user: UserFS(id: "u1"),
    userExists: true,
    groups: <GroupFS>[for (final MapEntry<String, String> e in namesById.entries) GroupFS(id: e.key, name: e.value)],
    things: <ThingFS>{},
  );

  Matcher failsWith(String code, {Object? message}) => throwsA(
    isA<CliException>().having((CliException e) => e.code, "code", code).having((CliException e) => e.message, "message", message ?? anything),
  );

  final ThingsLibrary library = libraryWith(<String, String>{"g1": "Personal (Tasks) 🧔🏽", "g2": "Work", "g3": "work 💼", "g4": "Home"});

  test("an id matches first, then an exact name", () {
    expect(resolveGroup("g4", library).id, "g4");
    expect(resolveGroup("Work", library).id, "g2");
  });

  test("without an exact match, accepts one match that ignores case, surrounding space, emoji and symbols", () {
    expect(resolveGroup("Personal (Tasks)", library).id, "g1");
    expect(resolveGroup("  personal tasks ", library).id, "g1");
    expect(resolveGroup("HOME", library).id, "g4");
  });

  test("fails with group_ambiguous when the loose match finds more than one group, and names them", () {
    expect(() => resolveGroup("WORK", library), failsWith(ErrorCode.groupAmbiguous, message: allOf(contains("g2"), contains("g3"))));
  });

  test("fails with group_not_found and lists the closest names", () {
    expect(() => resolveGroup("Persnal tasks", library), failsWith(ErrorCode.groupNotFound, message: contains("Personal (Tasks) 🧔🏽")));
  });
}
