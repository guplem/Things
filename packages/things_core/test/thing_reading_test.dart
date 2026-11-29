import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  group("thingFromStored", () {
    test("adds the id and the group id, which Firestore keeps in the path", () {
      final ThingFS thing = thingFromStored(<String, dynamic>{"name": "Read", "documentType": "Thing"}, id: "t1", groupId: "g1");
      expect(thing.id, "t1");
      expect(thing.groupId, "g1");
      expect(thing.name, "Read");
    });

    test("reads the legacy priority field as the importance, like the app always did", () {
      final ThingFS thing = thingFromStored(<String, dynamic>{"priority": 0.9, "importance": 0.2}, id: "t1", groupId: "g1");
      expect(thing.importance, 0.9);
    });

    test("reads a whole legacy priority that the web SDK stored as an integer", () {
      final ThingFS thing = thingFromStored(<String, dynamic>{"priority": 1}, id: "t1", groupId: "g1");
      expect(thing.importance, 1.0);
      expect(thing.importance, isA<double>());
    });

    test("adds the legacy single completionDate to the completion dates once", () {
      final ThingFS added = thingFromStored(
        <String, dynamic>{
          "completionDate": "2024-03-05T06:07:08.009Z",
          "completionDates": <dynamic>["2024-03-01T00:00:00.000Z"],
        },
        id: "t1",
        groupId: "g1",
      );
      expect(added.completionDates, <DateTime>[DateTime.utc(2024, 3, 1), DateTime.utc(2024, 3, 5, 6, 7, 8, 9)]);

      final ThingFS kept = thingFromStored(
        <String, dynamic>{
          "completionDate": "2024-03-05T06:07:08.009Z",
          "completionDates": <dynamic>["2024-03-05T06:07:08.009Z"],
        },
        id: "t1",
        groupId: "g1",
      );
      expect(kept.completionDates, hasLength(1));
    });

    test("reads a legacy completionDate with parseDate, so a client can read a date without an offset in its own zone", () {
      final ThingFS thing = thingFromStored(
        <String, dynamic>{"completionDate": "2024-03-05T06:07:08", "completionDates": <dynamic>[]},
        id: "t1",
        groupId: "g1",
        // Like the CLI: the wall-clock time in a zone of UTC+1, as a UTC instant.
        parseDate: (String text) => DateTime.parse("${text}Z").subtract(const Duration(hours: 1)),
      );
      expect(thing.completionDates, <DateTime>[DateTime.utc(2024, 3, 5, 5, 7, 8)]);
    });
  });

  group("whole numbers in double fields", () {
    // The web SDK stores a whole double (for example 1.0) as an integer, so the mappers must read an int as a double.
    test("ThingFS reads an integer importance as a double", () {
      final ThingFS thing = thingFromStored(<String, dynamic>{"importance": 1}, id: "t1", groupId: "g1");
      expect(thing.importance, isA<double>());
      expect(thing.importance, 1.0);
      expect(thing.toMap()["importance"], 1.0);
    });

    test("UserFS reads an integer minimum importance as a double", () {
      final UserFS user = UserFSMapper.fromMap(<String, dynamic>{"id": "u1", "minimumImportanceRequired": 0});
      expect(user.minimumImportanceRequired, isA<double>());
      expect(user.minimumImportanceRequired, 0.0);
    });
  });

  group("stored dates", () {
    // The app and the CLI pass local and UTC times; both must store the same text for the same instant.
    test("a local and a UTC DateTime of the same instant store the same UTC text with Z, in any time zone", () {
      final DateTime utc = DateTime.utc(2026, 1, 1, 12, 0, 0, 5);
      expect(ThingFS(groupId: "g", updateDate: utc.toLocal()).toMap()["updateDate"], "2026-01-01T12:00:00.005Z");
      expect(ThingFS(groupId: "g", updateDate: utc).toMap()["updateDate"], "2026-01-01T12:00:00.005Z");
      expect(ThingMutations.reject(now: utc.toLocal())["lastRejection"], "2026-01-01T12:00:00.005Z");
    });
  });
}
