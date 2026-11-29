import "dart:convert";
import "dart:io";

import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// Writes the partial updates of the core mutations to test/fixtures/mutation_writes.json, which
/// things/firestore_rules_test/write_shapes.test.js replays against firestore.rules. So the rules tests use
/// what the code really sends and cannot drift from it. The test fails when the file is stale; to refresh it,
/// run `UPDATE_FIXTURES=1 dart test test/mutation_writes_fixture_test.dart`.
void main() {
  test("test/fixtures/mutation_writes.json matches the output of the core mutations", () {
    final DateTime now = DateTime.utc(2026, 11, 27, 10);
    final ThingFS thing = ThingFS(
      id: "t1",
      groupId: "g1",
      name: "Thing",
      description: "Old",
      completionDates: <DateTime>[DateTime.utc(2026, 1, 1)],
      startDate: DateTime.utc(2026, 1, 1),
    );
    final NeedDefinition need = NeedDefinition(id: "n1", name: "Need");
    final GroupFS group = GroupFS(id: "g1", name: "G", description: "D", members: <String>{"u1"}, needs: <NeedDefinition>{need});

    final Map<String, Map<String, dynamic>> thingWrites = <String, Map<String, dynamic>>{
      "ThingMutations.complete": ThingMutations.complete(thing: thing, completionDate: now, now: now),
      "ThingMutations.removeCompletion": ThingMutations.removeCompletion(thing: thing, completionDate: DateTime.utc(2026, 1, 1), now: now),
      "ThingMutations.reject": ThingMutations.reject(now: now),
      "ThingMutations.softDeleteSwitch (delete)": ThingMutations.softDeleteSwitch(thing: thing, now: now),
      "ThingMutations.softDeleteSwitch (restore)": ThingMutations.softDeleteSwitch(
        thing: thing.copyWith(deletionDate: now),
        now: now,
      ),
      "ThingMutations.importance (whole)": ThingMutations.importance(importance: 1, now: now),
      "ThingMutations.importance (fraction)": ThingMutations.importance(importance: 0.25, now: now),
      "ThingMutations.durations": ThingMutations.durations(durationMin: const Duration(minutes: 5), durationMax: const Duration(hours: 2), now: now),
      "ThingMutations.dependenciesChange (app's dependenciesChange)": ThingMutations.dependenciesChange(
        dependencies: <Dependency>{
          Dependency(thingId: "t2", groupId: "g2", completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: "t1"),
        },
        now: now,
      ),
      "ThingMutations.needsChange (app's needsChange)": ThingMutations.needsChange(needs: <String>{"n1"}, now: now),
      "ThingMutations.edit (CLI edit, dependencies and Needs)": ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(
          dependencies: ThingMutations.withDependencyOn(
            thing: thing,
            required: ThingFS(id: "t2", groupId: "g2"),
          ),
          needs: <String>{"n1"},
        ),
        now: now,
      ),
      "ThingMutations.edit (CLI edit, clears dates)": ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(name: "New", description: "", importance: 0, startDate: null),
        now: now,
      ),
      "ThingMutations.frequencyChange (app's frequencyChange)": ThingMutations.frequencyChange(
        frequency: FrequencyData(
          repetitions: 3,
          repetitionsUnit: TimePeriod.week,
          wait: 1,
          waitUnit: TimePeriod.day,
          finishDate: DateTime.utc(2026, 12, 31),
        ),
        now: now,
      ),
      "ThingMutations.scheduleChange (app's scheduleChange)": ThingMutations.scheduleChange(
        start: DateTime.utc(2026, 12, 1),
        weeklySchedule: WeeklySchedule(<WeekSchedule>[
          WeekSchedule(
            const DayTimeFrame(start: DayTime(hour: 9, minute: 0), end: DayTime(hour: 17, minute: 0)),
            monday: true,
            id: "w1",
          ),
        ]),
        now: now,
      ),
      "ThingMutations.scheduleChange (removes the schedule)": ThingMutations.scheduleChange(start: null, weeklySchedule: null, now: now),
      "ThingMutations.edit (CLI edit, frequency and weekly schedule)": ThingMutations.edit(
        thing: thing,
        edited: thing.copyWith(
          repetitions: 2,
          repetitionsUnit: TimePeriod.day,
          weeklySchedule: WeeklySchedule(<WeekSchedule>[
            WeekSchedule(
              const DayTimeFrame(start: DayTime(hour: 18, minute: 0), end: DayTime(hour: 20, minute: 30)),
              saturday: true,
              id: "w2",
            ),
          ]),
          dependencies: ThingMutations.withDependencyOn(
            thing: thing,
            required: ThingFS(id: "t2", groupId: "g2"),
            completionCriteria: FinishedStatus.fullyFinished,
          ),
        ),
        now: now,
      ),
      // The partial update of a dependant in another group when a group is deleted (issue #87).
      "GroupDeletion.dependantFields": GroupDeletion.dependantFields(
        dependant: thing.copyWith(
          dependencies: <Dependency>{
            Dependency(thingId: "t0", groupId: "doomed", completionCriteria: FinishedStatus.temporallyFinished, dependantThingId: "t1"),
            Dependency(thingId: "x", groupId: "g2", completionCriteria: FinishedStatus.fullyFinished, dependantThingId: "t1"),
          },
        ),
        groupId: "doomed",
        now: now,
      )!,
    };
    final Map<String, Map<String, dynamic>> userWrites = <String, Map<String, dynamic>>{
      "UserMutations.setActiveThing (set)": UserMutations.setActiveThing(
        user: UserFS(id: "u1"),
        newThing: thing,
        removeActiveThingIfEqualsGivenThing: false,
        now: now,
      ),
      "UserMutations.setActiveThing (clear)": UserMutations.setActiveThing(
        user: UserFS(id: "u1"),
        newThing: null,
        removeActiveThingIfEqualsGivenThing: false,
        now: now,
      ),
      "UserMutations.sessionDuration": UserMutations.sessionDuration(sessionDuration: const Duration(minutes: 90), now: now),
      "UserMutations.sessionDuration (ends the session)": UserMutations.sessionDuration(sessionDuration: Duration.zero, now: now),
      "UserMutations.avoidedGroups": UserMutations.avoidedGroups(avoidedGroups: <String>{"g1", "g2"}),
      "UserMutations.groupAvoidanceType": UserMutations.groupAvoidanceType(groupAvoidanceType: GroupAvoidanceType.completelyAvoid),
      "UserMutations.unmetNeeds": UserMutations.unmetNeeds(
        unmetNeeds: <String, Set<String>>{
          "g1": <String>{"n1"},
        },
      ),
      "UserMutations.unmetNeeds (none)": UserMutations.unmetNeeds(unmetNeeds: <String, Set<String>>{}),
      "UserMutations.minimumImportanceRequired": UserMutations.minimumImportanceRequired(minimumImportance: 1 / 3),
      "UserMutations.startSessionWithShortTask": UserMutations.startSessionWithShortTask(startSessionWithShortTask: false),
    };
    final Map<String, Map<String, dynamic>> groupWrites = <String, Map<String, dynamic>>{
      "GroupMutations.changedFields (rename, clear description)": GroupMutations.changedFields(
        before: group,
        after: group.copyWith(name: "New", description: null),
      ),
      "GroupMutations.changedFields (needs)": GroupMutations.changedFields(
        before: group,
        after: group.copyWith(
          needs: <NeedDefinition>{
            need,
            NeedDefinition(id: "n2", name: "Other"),
          },
        ),
      ),
    };

    groupWrites["GroupMutations.changedFields (CLI group edit, emptied description)"] = GroupMutations.changedFields(
      before: group,
      after: group.copyWith(description: ""),
    );
    // The documents and array elements that `things group` and `things allow-list` send, besides the partial updates above.
    final Map<String, dynamic> cliGroupWrites = <String, dynamic>{
      "groupCreate": GroupFS(creationId: "c1", name: "New", description: "D", members: <String>{"u1"}).toMap()..remove("id"),
      "groupCreateNoDescription": GroupFS(creationId: "c2", name: "New", members: <String>{"u1"}).toMap()..remove("id"),
      "needUnionElement": GroupMutations.need(NeedDefinition(id: "n3", name: "Tools")),
      "inviter": UserDirectory.inviterFields(email: " Friend@Example.com ", ownerEmail: "U1@example.com"),
    };

    // What the deletion of the group "doomed" changes in the user document. The clients write the two references as
    // field-level operations (an array remove and the delete of one nested key), so the fixture names the keys.
    final GroupDeletionUserChanges userChanges = GroupDeletion.userChanges(
      user: UserFS(
        id: "u1",
        activeThing: "t0",
        activeThingGroup: "doomed",
        avoidedGroups: <String>{"doomed", "g2"},
        unmetNeeds: <String, Set<String>>{
          "doomed": <String>{"n1"},
        },
      ),
      groupId: "doomed",
      now: now,
    );
    final Map<String, dynamic> groupDeletion = <String, dynamic>{
      "groupId": "doomed",
      "maxThingWritesPerCommit": GroupDeletion.maxThingWritesPerCommit,
      "activeThingFields": userChanges.activeThingFields,
      if (userChanges.removeFromAvoidedGroups) "arrayRemoveFrom": GroupDeletion.avoidedGroupsKey,
      if (userChanges.removeUnmetNeeds) "deleteKeyOf": GroupDeletion.unmetNeedsKey,
    };

    final String generated = const JsonEncoder.withIndent("  ").convert(<String, dynamic>{
      "_comment": "Generated by test/mutation_writes_fixture_test.dart. Do not edit by hand.",
      "thing": thingWrites,
      "user": userWrites,
      "group": groupWrites,
      "cliGroup": cliGroupWrites,
      "groupDeletion": groupDeletion,
    });
    final File file = File("test/fixtures/mutation_writes.json");
    if (Platform.environment["UPDATE_FIXTURES"] == "1") file.writeAsStringSync("$generated\n");
    expect(
      file.existsSync() ? file.readAsStringSync().trim() : "",
      generated,
      reason: "run UPDATE_FIXTURES=1 dart test test/mutation_writes_fixture_test.dart",
    );
  });
}
