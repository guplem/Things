// The pick of the active Thing (issue #73): the app's `updateActiveThing` and the CLI's `things next` both call
// `Prioritization.pickActiveThing` with the person's user document, so they respect the unmet Needs exactly like the
// session schedule does: a Thing that needs an unmet Need is not ready, so it is never picked.

import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime(2000, 10, 10, 10);
  const Duration hour = Duration(hours: 1);
  final GroupFS home = GroupFS(
    id: "g1",
    name: "Home",
    needs: <NeedDefinition>{NeedDefinition(id: "car", name: "Car")},
  );
  final ThingFS needsCar = ThingFS(id: "drive", groupId: "g1", name: "Drive", importance: 1, needs: <String>{"car"});
  final ThingFS other = ThingFS(id: "read", groupId: "g1", name: "Read", importance: 0.5);
  final UserFS carUnmet = UserFS(
    id: "u1",
    unmetNeeds: <String, Set<String>>{
      "g1": <String>{"car"},
    },
  );

  ThingFS? pick(UserFS user, Set<ThingFS> things) =>
      Prioritization.pickActiveThing(user: user, allThings: things, groups: <GroupFS>[home], date: now, availableTime: hour);

  group("Prioritization.pickActiveThing", () {
    test("never picks a Thing that needs a Need the person marked as unmet", () {
      expect(pick(carUnmet, <ThingFS>{needsCar, other}), other);
    });

    test("picks the same Thing as the session schedule's first entry", () {
      final List<ThingFS> schedule = Prioritization.getSchedule(
        thingsToSchedule: <ThingFS>{needsCar, other},
        start: now,
        endOfAvailableTime: now.add(hour),
        avoidedGroups: carUnmet.avoidedGroups,
        groupAvoidanceType: carUnmet.groupAvoidanceType,
        unmetNeeds: carUnmet.unmetNeeds,
        minimumImportance: carUnmet.minimumImportanceRequired,
        validNeedIdsByGroup: Prioritization.validNeedIdsByGroup(<GroupFS>[home]),
      );
      expect(pick(carUnmet, <ThingFS>{needsCar, other}), schedule.first);
    });

    test("picks the Thing when its Need is met", () {
      expect(pick(UserFS(id: "u1"), <ThingFS>{needsCar, other}), needsCar);
    });

    test("ignores an unmet Need that the group no longer defines (a ghost Need)", () {
      final ThingFS ghost = ThingFS(id: "ghost", groupId: "g1", name: "Ghost", importance: 1, needs: <String>{"gone"});
      final UserFS goneUnmet = UserFS(
        id: "u1",
        unmetNeeds: <String, Set<String>>{
          "g1": <String>{"gone"},
        },
      );
      expect(pick(goneUnmet, <ThingFS>{ghost, other}), ghost);
    });

    test("finds nothing when every candidate needs an unmet Need, and says which Things the Needs hold back", () {
      expect(pick(carUnmet, <ThingFS>{needsCar}), isNull);
      expect(
        Prioritization.heldBackByUnmetNeeds(
          user: carUnmet,
          allThings: <ThingFS>{needsCar, other},
          groups: <GroupFS>[home],
          date: now,
          availableTime: hour,
        ),
        <ThingFS>{needsCar},
      );
      expect(
        Prioritization.heldBackByUnmetNeeds(
          user: UserFS(id: "u1"),
          allThings: <ThingFS>{needsCar},
          groups: <GroupFS>[home],
          date: now,
          availableTime: hour,
        ),
        isEmpty,
      );
    });

    test("uses the person's other settings: avoided groups, avoidance type and minimum importance", () {
      final UserFS strict = UserFS(id: "u1", minimumImportanceRequired: 0.75);
      expect(pick(strict, <ThingFS>{other}), isNull);
      final UserFS avoiding = UserFS(id: "u1", avoidedGroups: <String>{"g1"}, groupAvoidanceType: GroupAvoidanceType.completelyAvoid);
      expect(pick(avoiding, <ThingFS>{other}), isNull);
    });
  });
}
