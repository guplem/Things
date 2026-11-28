import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 11, 28, 10);
  const String nowStored = "2026-11-28T10:00:00.000Z";

  ThingFS thingIn(String groupId, String id, {Set<Dependency> dependencies = const <Dependency>{}}) =>
      ThingFS(id: id, groupId: groupId, name: id, dependencies: dependencies);
  Dependency on(String groupId, String thingId, String dependantId) =>
      Dependency(thingId: thingId, groupId: groupId, completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: dependantId);

  group("GroupDeletion.commits", () {
    test("splits writes into commits of at most maxThingWritesPerCommit", () {
      expect(GroupDeletion.maxThingWritesPerCommit, 10);
      expect(GroupDeletion.commits(<int>[for (int i = 0; i < 23; i++) i]).map((List<int> c) => c.length), <int>[10, 10, 3]);
      expect(GroupDeletion.commits(<int>[]), isEmpty);
    });
  });

  group("GroupDeletion.dependantsOf", () {
    test("finds the Things in the person's other groups with a dependency on the group, never the group's own Things", () {
      final ThingFS dependant = thingIn("g2", "d", dependencies: <Dependency>{on("g1", "t1", "d")});
      final ThingFS sameGroup = thingIn("g1", "t2", dependencies: <Dependency>{on("g1", "t1", "t2")});
      final ThingFS unrelated = thingIn("g3", "u", dependencies: <Dependency>{on("g3", "x", "u")});
      expect(
        GroupDeletion.dependantsOf(groupId: "g1", things: <ThingFS>[dependant, sameGroup, unrelated], memberGroupIds: <String>{"g1", "g2", "g3"}),
        <ThingFS>[dependant],
      );
    });

    test("skips a Thing of a group that the person is no longer a member of (a stale cache)", () {
      final ThingFS left = thingIn("left", "d", dependencies: <Dependency>{on("g1", "t1", "d")});
      expect(GroupDeletion.dependantsOf(groupId: "g1", things: <ThingFS>[left], memberGroupIds: <String>{"g1"}), isEmpty);
    });

    test("finds nothing in an empty list", () {
      expect(GroupDeletion.dependantsOf(groupId: "g1", things: <ThingFS>[], memberGroupIds: <String>{"g1"}), isEmpty);
    });
  });

  group("GroupDeletion.dependantFields", () {
    test("drops each dependency on the group, also on a Thing that a failed earlier run already deleted", () {
      final ThingFS dependant = thingIn("g2", "d", dependencies: <Dependency>{on("g1", "t1", "d"), on("g1", "gone", "d"), on("g3", "keep", "d")});
      expect(GroupDeletion.dependantFields(dependant: dependant, groupId: "g1", now: now), <String, dynamic>{
        "dependencies": <Map<String, dynamic>>[on("g3", "keep", "d").toMap()],
        "updateDate": nowStored,
      });
    });

    test("computed from a fresh copy, keeps a dependency that someone added after the stale copy was read", () {
      final ThingFS fresh = thingIn("g2", "d", dependencies: <Dependency>{on("g1", "t1", "d"), on("g4", "added-meanwhile", "d")});
      expect(GroupDeletion.dependantFields(dependant: fresh, groupId: "g1", now: now)!["dependencies"], <Map<String, dynamic>>[
        on("g4", "added-meanwhile", "d").toMap(),
      ]);
    });

    test("is null when the fresh copy no longer depends on the group, so nothing is written", () {
      expect(GroupDeletion.dependantFields(dependant: thingIn("g2", "d"), groupId: "g1", now: now), isNull);
    });
  });

  group("GroupDeletion.userChanges", () {
    test("clears the active Thing of the group and names the references to remove", () {
      final UserFS user = UserFS(
        id: "u1",
        activeThing: "t1",
        activeThingGroup: "g1",
        avoidedGroups: <String>{"g1", "g2"},
        unmetNeeds: <String, Set<String>>{
          "g1": <String>{"n1"},
        },
      );
      final GroupDeletionUserChanges changes = GroupDeletion.userChanges(user: user, groupId: "g1", now: now);
      expect(changes.activeThingFields, <String, dynamic>{"activeThing": null, "activeThingGroup": null, "activeThingSetDate": nowStored});
      expect(changes.removeFromAvoidedGroups, isTrue);
      expect(changes.removeUnmetNeeds, isTrue);
      expect(changes.isEmpty, isFalse);
    });

    test("changes nothing when the user does not refer to the group", () {
      final UserFS user = UserFS(id: "u1", activeThing: "x", activeThingGroup: "g2", avoidedGroups: <String>{"g2"});
      expect(GroupDeletion.userChanges(user: user, groupId: "g1", now: now).isEmpty, isTrue);
    });

    test("the field names are the stored keys of the user document", () {
      final Map<String, dynamic> stored = UserFS(
        id: "u1",
        avoidedGroups: <String>{"g1"},
        unmetNeeds: <String, Set<String>>{"g1": <String>{}},
      ).toMap();
      expect(stored.keys, containsAll(<String>[GroupDeletion.avoidedGroupsKey, GroupDeletion.unmetNeedsKey]));
    });
  });

  group("GroupDeletion.run", () {
    // A fake group on a server: the client callbacks log what they do.
    late List<String> log;
    late List<String> serverThings;

    Future<int> runOn({List<ThingFS> dependants = const <ThingFS>[], void Function(int round)? afterList}) {
      int round = 0;
      return GroupDeletion.run(
        dependants: dependants,
        updateDependants: (List<ThingFS> commit) async => log.add("dependants ${commit.length}"),
        listThingIds: () async {
          final List<String> ids = List<String>.of(serverThings);
          afterList?.call(round++);
          return ids;
        },
        deleteThings: (List<String> commit) async {
          log.add("delete ${commit.length}");
          serverThings.removeWhere(commit.contains);
        },
        finish: () async => log.add("finish"),
      );
    }

    setUp(() {
      log = <String>[];
      serverThings = <String>[for (int i = 0; i < 23; i++) "t$i"];
    });

    test("updates the dependants first, then deletes the Things in commits of 10, then finishes", () async {
      final List<ThingFS> dependants = <ThingFS>[for (int i = 0; i < 12; i++) thingIn("g2", "d$i")];
      expect(await runOn(dependants: dependants), 23);
      expect(log, <String>["dependants 10", "dependants 2", "delete 10", "delete 10", "delete 3", "finish"]);
    });

    test("a group without Things only finishes", () async {
      serverThings.clear();
      expect(await runOn(), 0);
      expect(log, <String>["finish"]);
    });

    test("reads the Things again after the deletes, and deletes a Thing added during the run before it finishes", () async {
      expect(await runOn(afterList: (int round) => round == 0 ? serverThings.add("added-during-run") : null), 24);
      expect(log, <String>["delete 10", "delete 10", "delete 3", "delete 1", "finish"]);
      expect(serverThings, isEmpty);
    });

    test("stops without finishing when Things keep appearing", () async {
      int added = 0;
      await expectLater(runOn(afterList: (_) => serverThings.add("new${added++}")), throwsA(isA<GroupDeletionException>()));
      expect(log, isNot(contains("finish")));
      expect(log.where((String entry) => entry.startsWith("delete")), isNotEmpty);
    });

    test("a failure stops the run before the group is touched", () async {
      final Future<int> failing = GroupDeletion.run(
        dependants: const <ThingFS>[],
        updateDependants: (_) async {},
        listThingIds: () async => serverThings,
        deleteThings: (_) async => throw StateError("network lost"),
        finish: () async => log.add("finish"),
      );
      await expectLater(failing, throwsStateError);
      expect(log, isEmpty);
    });
  });
}
