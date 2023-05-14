import "package:flutter_test/flutter_test.dart";
import "package:things/RFPS.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

void main() {
  group("Useless tests", () {
    test("1 = 1", () {
      expect(1, 1);
    });
  });

  group("Algorithm Sorting", () {
    test("Higher priority go first", () {
      Set<ThingFS> things = {
        const ThingFS(id: "mandatory", priority: 0.5, groupId: "1"),
        const ThingFS(id: "optional", priority: 0, groupId: "1"),
        const ThingFS(id: "urgent", priority: 1, groupId: "1"),
      };

      List<ThingFS> sortedThings = RFPS.getPrioritizedThings(things: things, dependencies: {}, user: const UserFS());

      expect(sortedThings[0].id, "urgent");
      expect(sortedThings[1].id, "mandatory");
      expect(sortedThings[2].id, "optional");
    });
  });
}
