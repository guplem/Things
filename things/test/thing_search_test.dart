// Tests for the fuzzy text search of `ThingRepository`.
//
// "Fuzzy search" here means comparing the typed text against the text of a Thing and
// getting a similarity score out of 100. A Thing is a match when its score reaches the
// cutoff, so a misspelled query still finds what the user meant.

import "package:flutter_test/flutter_test.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:uuid/uuid.dart";

void main() {
  LoggedUserService(); // Initialize logged user provider to be able to call its instance during tests

  const Uuid uuid = Uuid();
  String id() => uuid.v1();

  List<String> search(String searchText, Set<ThingFS> things) =>
      ThingRepository().thingsSearch(searchText: searchText, things: things).map((ThingRef result) => result.thingId).toList();

  group("thingsSearch", () {
    test("A Thing with no name and no description never matches", () {
      final String groupId = id();
      final ThingFS blank = ThingFS(id: id(), groupId: groupId);

      // The name and the description used to be interpolated into the searched text, so a Thing without either was searched
      // as the text "null null". That reached the cutoff for unrelated queries, and matched the query "null" almost exactly.
      expect(search("Buy milk", <ThingFS>{blank}), isEmpty);
      expect(search("null", <ThingFS>{blank}), isEmpty);
    });

    test("A Thing with no description is matched on its name alone", () {
      final String groupId = id();
      final ThingFS milk = ThingFS(id: id(), groupId: groupId, name: "Buy milk");

      // A missing description used to append " null" to every such Thing, which shifted the score of every query.
      expect(search("buy milk", <ThingFS>{milk}), <String>[milk.id!]);
      expect(search("null", <ThingFS>{milk}), isEmpty);
    });

    test("A misspelled query still finds the Thing", () {
      final String groupId = id();
      final ThingFS milk = ThingFS(id: id(), groupId: groupId, name: "Buy milk");
      final ThingFS dog = ThingFS(id: id(), groupId: groupId, name: "Walk the dog");

      expect(search("buy mikl", <ThingFS>{milk, dog}), contains(milk.id));
    });

    test("The description is searched too", () {
      final String groupId = id();
      final ThingFS thing = ThingFS(id: id(), groupId: groupId, name: "Errand", description: "pick up the parcel");

      expect(search("parcel", <ThingFS>{thing}), <String>[thing.id!]);
    });

    test("The search is case insensitive", () {
      final String groupId = id();
      final ThingFS milk = ThingFS(id: id(), groupId: groupId, name: "Buy Milk");

      expect(search("BUY MILK", <ThingFS>{milk}), <String>[milk.id!]);
      expect(search("buy milk", <ThingFS>{milk}), <String>[milk.id!]);
    });
  });
}
