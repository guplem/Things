import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final NeedDefinition need = NeedDefinition(id: "n1", name: "Need");
  final GroupFS base = GroupFS(id: "g1", name: "G", description: "D", members: <String>{"me", "a"}, needs: <NeedDefinition>{need});

  group("GroupMutations.changedFields", () {
    test("returns only the stored fields that changed, never members", () {
      final GroupFS edited = base.copyWith(name: "New", members: <String>{"me", "a", "b"});
      expect(GroupMutations.changedFields(before: base, after: edited), <String, dynamic>{"name": "New"});
    });

    test("writes null for a cleared description, and the whole needs list when needs changed", () {
      final GroupFS edited = base.copyWith(
        description: null,
        needs: <NeedDefinition>{
          need,
          NeedDefinition(id: "n2", name: "Other"),
        },
      );
      expect(
        GroupMutations.changedFields(
          before: base.copyWith(description: "D"),
          after: base.copyWith(description: ""),
        ),
        <String, dynamic>{"description": ""},
      );
      expect(GroupMutations.changedFields(before: base, after: edited)["needs"], <Map<String, dynamic>>[
        <String, dynamic>{"id": "n1", "name": "Need"},
        <String, dynamic>{"id": "n2", "name": "Other"},
      ]);
    });

    test("returns nothing when nothing but members changed", () {
      expect(
        GroupMutations.changedFields(
          before: base,
          after: base.copyWith(members: <String>{"me"}),
        ),
        isEmpty,
      );
    });
  });

  group("GroupMutations.need", () {
    test("is the stored form of one Need, for an arrayUnion of the group's needs", () {
      expect(GroupMutations.need(need), <String, dynamic>{"id": "n1", "name": "Need"});
    });
  });

  group("GroupMembership.removedMembers", () {
    test("returns the people in before who are not in after, the writer included", () {
      expect(GroupMembership.removedMembers(before: <String>["me", "a", "b"], after: <String>["a"]), <String>{"me", "b"});
      expect(GroupMembership.removedMembers(before: <String>["me"], after: <String>["me", "x"]), isEmpty);
    });
  });
}
