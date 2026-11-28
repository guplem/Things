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

  test("without an exact match, accepts one match that ignores case, surrounding space, emoji, brackets and quotes", () {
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

  test("keeps accents: a name in decomposed form (NFD) equals the composed one, but a name without the accent does not", () {
    final ThingsLibrary cafe = libraryWith(<String, String>{"g1": "Caf\u00e9"});
    expect(resolveGroup("CAFE\u0301", cafe).id, "g1");
    expect(() => resolveGroup("Cafe", cafe), failsWith(ErrorCode.groupNotFound));
  });

  test("never merges names that differ by a symbol such as C++, C# and C", () {
    final ThingsLibrary languages = libraryWith(<String, String>{"g1": "C++", "g2": "C#", "g3": "C"});
    expect(resolveGroup("c++", languages).id, "g1");
    expect(resolveGroup("c#", languages).id, "g2");
    expect(resolveGroup("c", languages).id, "g3");
    expect(() => resolveGroup("C", libraryWith(<String, String>{"g1": "C++", "g2": "C#"})), failsWith(ErrorCode.groupNotFound));
    expect(() => resolveGroup("C#", libraryWith(<String, String>{"g1": "C++"})), failsWith(ErrorCode.groupNotFound));
  });

  group("exact only (for commands that delete or remove)", () {
    test("accepts an id or an exact name", () {
      expect(resolveGroup("g4", library, exactOnly: true).id, "g4");
      expect(resolveGroup("Work", library, exactOnly: true).id, "g2");
    });

    test("refuses a loose match with group_not_found, and names the candidate with its id", () {
      expect(
        () => resolveGroup("HOME", library, exactOnly: true),
        failsWith(ErrorCode.groupNotFound, message: allOf(contains("\"Home\""), contains("g4"))),
      );
    });

    test("refuses an ambiguous loose match and names every candidate with its id", () {
      expect(
        () => resolveGroup("WORK", library, exactOnly: true),
        failsWith(ErrorCode.groupNotFound, message: allOf(contains("g2"), contains("g3"))),
      );
    });
  });
}
