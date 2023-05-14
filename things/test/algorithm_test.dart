import "package:flutter_test/flutter_test.dart";
import "package:things/RFPS.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

void main() {
  Uuid uuid = const Uuid();

  group("Useless tests", () {
    test("1 = 1", () {
      expect(1, 1);
    });
  });

  group("Algorithm Sorting", () {
    test("Higher priority go first", () {
      ThingFS mandatory = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0.5);
      ThingFS optional = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 0);
      ThingFS urgent = ThingFS(id: uuid.v1(), groupId: uuid.v1(), priority: 1);

      Set<ThingFS> things = {mandatory, optional, urgent};
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things, dependencies: {}, user: const UserFS());

      expect(result[0], urgent);
      expect(result[1], mandatory);
      expect(result[2], optional);
    });

    test("Longer Things go first", () {
      const int interval = 5;
      Duration short = const Duration(minutes: interval * 0); // 0
      Duration medium = const Duration(minutes: interval * 2); // 10
      Duration long = const Duration(minutes: interval * 4); // 20

      ThingFS noDuration = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      // ThingFS a = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "a", durationMin: short, durationMax: short);
      ThingFS b = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "b", durationMin: short, durationMax: medium); // 5
      // ThingFS c = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "c", durationMin: short, durationMax: long);

      // ThingFS d = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "d", durationMin: medium, durationMax: short);
      // ThingFS e = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "e", durationMin: medium, durationMax: medium);
      ThingFS f = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "f", durationMin: medium, durationMax: long); // 15

      // ThingFS g = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "g", durationMin: long, durationMax: short);
      // ThingFS h = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "h", durationMin: long, durationMax: medium);
      ThingFS i = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "i", durationMin: long, durationMax: long); // 20

      ThingFS j = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "j", durationMin: short, durationMax: null); // 0
      // ThingFS k = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "k", durationMin: medium, durationMax: null);
      // ThingFS l = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "l", durationMin: long, durationMax: null);

      // ThingFS m = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "m", durationMin: null, durationMax: short);
      // ThingFS n = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "n", durationMin: null, durationMax: medium);
      ThingFS o = ThingFS(id: uuid.v1(), groupId: uuid.v1(), name: "o", durationMin: null, durationMax: long); // 10

      List<ThingFS> things = [noDuration, b, f, i, j, o];
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things.toSet(), dependencies: {}, user: const UserFS());

      expect(result.contains(noDuration), true);
      // Debug.logDev("${result.indexOf(noDuration)}/${result.length-1}");
      // Debug.logDev(noDuration.toJson().toString());
      expect(result[0], noDuration);
      expect(result[1], i);
      expect(result[2], f);
      expect(result[3], o);
      expect(result[4], b);
      expect(result[5], j);
    });

    test("Exclude deleted Things", () {
      ThingFS deleted1 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), deletionDate: DateTime.now());
      ThingFS notDeleted = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS deleted2 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), deletionDate: DateTime.now());

      Set<ThingFS> things = {deleted1, notDeleted, deleted2};
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things, dependencies: {}, user: const UserFS());
      expect(result.length, 1);
      expect(result.first, notDeleted);
    });

    test("Exclude completed Things", () {
      ThingFS completed1 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDate: DateTime.now());
      ThingFS notCompleted = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS completed2 = ThingFS(id: uuid.v1(), groupId: uuid.v1(), completionDate: DateTime.now());

      Set<ThingFS> things = {completed1, notCompleted, completed2};
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things, dependencies: {}, user: const UserFS());
      expect(result.length, 1);
      expect(result.first, notCompleted);
    });

    test("Exclude Things with requirements", () {
      ThingFS withDependency1 = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withDependency2 = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS withoutDependency = ThingFS(id: uuid.v1(), groupId: uuid.v1());
      ThingFS dummy() => ThingFS(id: uuid.v1(), groupId: uuid.v1());

      Set<ThingFS> things = {withDependency1, withDependency2, withoutDependency};
      Set<DependencyFS> dependencies = {
        DependencyFS(dependent: withDependency1.asRef(), required: dummy().asRef()),
        DependencyFS(dependent: withDependency2.asRef(), required: dummy().asRef()),
        DependencyFS(
          dependent: ThingRef(thingId: withoutDependency.id!, groupId: uuid.v1()), // Wrong group, so [withoutDependency] should be included
          required: dummy().asRef(),
        ),
        DependencyFS(
          dependent: dummy().asRef(),
          required: withoutDependency.asRef(), // Thing is required for another thing, so [withoutDependency] should be included
        ),
      };
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things, dependencies: dependencies, user: const UserFS());
      expect(result.length, 1);
      expect(result.first, withoutDependency);
    });

    test("Exclude Things with duration that exceeds the session duration", () {
      const Duration sessionDuration = Duration(minutes: 25);
      Duration sessionUnder = sessionDuration * 0.5;
      Duration sessionAbove = sessionDuration * 1.5;

      ThingFS minUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder);
      ThingFS minAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionAbove);
      ThingFS minUnderMaxUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder, durationMax: sessionUnder);
      ThingFS minUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionUnder, durationMax: sessionAbove);
      ThingFS minAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMin: sessionAbove, durationMax: sessionAbove);
      ThingFS maxUnder = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionUnder);
      ThingFS noDuration = ThingFS(id: uuid.v1(), groupId: uuid.v1());

      ThingFS minSpeculatedUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionAbove);
      Duration tempMaxDuration = minSpeculatedUnderMaxAbove.durationMax!;
      while (minSpeculatedUnderMaxAbove.durationMinSpeculated!.compareTo(sessionDuration) > 0) {
        tempMaxDuration = tempMaxDuration - const Duration(minutes: 1);
        minSpeculatedUnderMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: tempMaxDuration);
      }
      assert(tempMaxDuration.compareTo(sessionDuration) > 0, "The max duration should be greater than the session duration");

      ThingFS minSpeculatedAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: sessionAbove);
      tempMaxDuration = minSpeculatedAboveMaxAbove.durationMax!;
      while (minSpeculatedAboveMaxAbove.durationMinSpeculated!.compareTo(sessionDuration) < 0) {
        tempMaxDuration = tempMaxDuration + const Duration(minutes: 1);
        minSpeculatedAboveMaxAbove = ThingFS(id: uuid.v1(), groupId: uuid.v1(), durationMax: tempMaxDuration);
      }

      Set<ThingFS> things = {minUnder, minAbove, minUnderMaxUnder, minUnderMaxAbove, minAboveMaxAbove, maxUnder, minSpeculatedUnderMaxAbove, minSpeculatedAboveMaxAbove, noDuration};
      List<ThingFS> result = RFPS.getPrioritizedThings(
        things: things,
        dependencies: {},
        user: UserFS(sessionStart: DateTime.now(), sessionDuration: sessionDuration),
      );

      expect(result.contains(minUnder), true);
      expect(result.contains(minAbove), false);
      expect(result.contains(minUnderMaxUnder), true);
      expect(result.contains(minUnderMaxAbove), true);
      expect(result.contains(minAboveMaxAbove), false);
      expect(result.contains(maxUnder), true);
      expect(result.contains(minSpeculatedUnderMaxAbove), true);
      expect(result.contains(minSpeculatedAboveMaxAbove), false);
      expect(result.contains(noDuration), true);

      result = RFPS.getPrioritizedThings(
        things: things,
        dependencies: {},
        user: UserFS(sessionStart: DateTime.now().subtract(sessionDuration * 2), sessionDuration: sessionDuration),
      );

      expect(result.length, 1);
      expect(result.contains(noDuration), true);
    });

    test("Longest time since last rejection go first", () {
      ThingFS a = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: DateTime.now().subtract(const Duration(days: 5)));
      ThingFS b = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: DateTime.now().subtract(const Duration(days: 3)));
      ThingFS c = ThingFS(id: uuid.v1(), groupId: uuid.v1(), lastRejection: DateTime.now().subtract(const Duration(days: 1)));

      Set<ThingFS> things = {b, c, a};
      List<ThingFS> result = RFPS.getPrioritizedThings(things: things, dependencies: {}, user: const UserFS());

      expect(result[0], a);
      expect(result[1], b);
      expect(result[2], c);
    });
  });
}
