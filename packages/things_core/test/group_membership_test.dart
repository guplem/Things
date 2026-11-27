import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  group("GroupMembership.addedMembers", () {
    test("returns the people that a write adds, without the writer", () {
      expect(GroupMembership.addedMembers(before: <String>["me", "a"], after: <String>["me", "a", "b", "c"], writerId: "me"), <String>{"b", "c"});
    });

    test("a new group: everyone but the creator counts as added", () {
      expect(GroupMembership.addedMembers(before: <String>[], after: <String>["me", "b"], writerId: "me"), <String>{"b"});
    });

    test("removing or keeping members adds nobody", () {
      expect(GroupMembership.addedMembers(before: <String>["me", "a", "b"], after: <String>["b", "me"], writerId: "me"), isEmpty);
    });
  });

  group("GroupMembership.addsTooMany", () {
    test("allows up to maxAddedPerWrite people in one write, as firestore.rules does", () {
      final List<String> five = <String>["me", "1", "2", "3", "4", "5"];
      expect(GroupMembership.maxAddedPerWrite, 5);
      expect(GroupMembership.addsTooMany(before: <String>["me"], after: five, writerId: "me"), isFalse);
      expect(GroupMembership.addsTooMany(before: <String>["me"], after: <String>[...five, "6"], writerId: "me"), isTrue);
    });
  });
}
