import "fake_firestore.dart";

/// The test clock of every Thing command test: 2026-01-01 12:00 UTC.
final DateTime libraryNow = DateTime.utc(2026, 1, 1, 12);

const int minuteMicroseconds = 60000000;

/// A realistic library of one person, in the stored form of the app (see `packages/things_core/test/fixtures`).
///
/// - Group `g1` "Home" and `g2` "Work" have the person as member; `g3` does not.
/// - `g1/t1` is ready, and has a Need that the person marked as unmet.
/// - `g1/t2` starts in the future (blocked), `g1/t3` is fully finished, `g1/t4` is deleted.
/// - `g2/t5` is ready and is the active Thing.
/// - `dup` exists in both groups, so a bare `dup` is ambiguous.
void seedLibrary(FakeFirestore firestore) {
  final Map<String, Map<String, Object?>> fixtures = coreFixtures();
  final Map<String, Object?> user = fixtures["user_full"]!..remove("id");
  user
    ..["activeThing"] = "t5"
    ..["activeThingGroup"] = "g2"
    ..["activeThingSetDate"] = "2026-01-01T11:00:00.000Z"
    ..["sessionStart"] = "2026-01-01T11:50:00.000Z"
    ..["sessionDuration"] = 60 * minuteMicroseconds
    ..["avoidedGroups"] = <Object?>[]
    ..["groupAvoidanceType"] = 0
    ..["minimumImportanceRequired"] = 0
    ..["unmetGroupNeeds"] = <String, Object?>{
      "g1": <Object?>["n1"],
    }
    ..["startSessionWithShortTask"] = true;
  firestore.documents["users/$fakeUid"] = user;

  Map<String, Object?> group(String name, List<String> members) => <String, Object?>{
    "creationId": "",
    "name": name,
    "description": null,
    "members": members,
    "needs": <Object?>[
      <String, Object?>{"id": "n1", "name": "Car"},
    ],
    "documentType": "Group",
  };
  firestore.documents["groups/g1"] = group("Home", <String>[fakeUid, "other"]);
  firestore.documents["groups/g2"] = group("Work", <String>[fakeUid]);
  firestore.documents["groups/g3"] = group("Not mine", <String>["other"]);

  Map<String, Object?> thing(String name, [Map<String, Object?> fields = const <String, Object?>{}]) => <String, Object?>{
    "creationId": "c-$name",
    "name": name,
    "documentType": "Thing",
    ...fields,
  };
  firestore.documents["groups/g1/things/t1"] = thing("Water the plants", <String, Object?>{
    "description": "Both balconies",
    "importance": 0.6666666666666666,
    "needs": <Object?>["n1"],
    "durationMin": 5 * minuteMicroseconds,
    "durationMax": 10 * minuteMicroseconds,
  });
  // The web app writes JavaScript numbers, so a whole importance arrives as an integerValue.
  firestore.documents["groups/g1/things/t2"] = thing("Read a book", <String, Object?>{"importance": 1, "startDate": "2026-02-01T00:00:00.000Z"});
  firestore.documents["groups/g1/things/t3"] = thing("Old task", <String, Object?>{
    "completionDates": <Object?>["2025-12-30T10:00:00.000Z"],
  });
  firestore.documents["groups/g1/things/t4"] = thing("Deleted task", <String, Object?>{"deletionDate": "2025-12-31T00:00:00.000Z"});
  firestore.documents["groups/g1/things/dup"] = thing("Same id at home", <String, Object?>{"importance": 0.1});
  firestore.documents["groups/g2/things/t5"] = thing("Write the report", <String, Object?>{"importance": 0.34});
  firestore.documents["groups/g2/things/dup"] = thing("Same id at work", <String, Object?>{"importance": 0.1});
  firestore.documents["groups/g3/things/t9"] = thing("Somebody else's");
}
