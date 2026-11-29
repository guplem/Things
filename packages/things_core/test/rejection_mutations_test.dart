import "package:test/test.dart";
import "package:things_core/things_core.dart";

void main() {
  final DateTime now = DateTime.utc(2026, 11, 29, 10);
  const String nowStored = "2026-11-29T10:00:00.000Z";
  final ThingFS thing = ThingFS(
    id: "t1",
    groupId: "g1",
    name: "Drive to the shop",
    importance: 1 / 3,
    durationMin: const Duration(minutes: 10),
    durationMax: const Duration(minutes: 40),
    needs: <String>{"n1"},
  );
  final UserFS user = UserFS(
    id: "u1",
    sessionDuration: const Duration(minutes: 60),
    minimumImportanceRequired: 0,
    unmetNeeds: <String, Set<String>>{
      "g1": <String>{"n0"},
    },
  );

  Map<String, dynamic> changes(ThingFS edited, {UserFS? of}) =>
      UserMutations.rejectionChanges(user: of ?? user, thing: thing, edited: edited, now: now);

  test("no change to the Thing changes nothing of the person", () {
    expect(changes(thing), isEmpty);
  });

  test("a new Need of the Thing is marked as unmet for the person, like the rejection page", () {
    expect(changes(thing.copyWith(needs: <String>{"n1", "n2"})), <String, dynamic>{
      "unmetGroupNeeds": <String, dynamic>{
        "g1": <String>["n0", "n2"],
      },
    });
  });

  test("new durations shorten a longer session to the new expected duration, and restart it", () {
    final ThingFS shorter = thing.copyWith(durationMin: const Duration(minutes: 5), durationMax: const Duration(minutes: 20));
    expect(changes(shorter), <String, dynamic>{"sessionDuration": shorter.expectedDuration.inMicroseconds, "sessionStart": nowStored});
    // A session that is already shorter stays.
    expect(changes(shorter, of: user.copyWith(sessionDuration: const Duration(minutes: 5))), isEmpty);
    // The rejection page also sets a session when there is none.
    expect(changes(shorter, of: UserFS(id: "u1")).keys, <String>["sessionDuration", "sessionStart"]);
  });

  test("a higher importance raises the minimum importance to it; a lower one does not", () {
    expect(changes(thing.copyWith(importance: 1)), <String, dynamic>{"minimumImportanceRequired": 1});
    expect(changes(thing.copyWith(importance: 0), of: user.copyWith(minimumImportanceRequired: 0.5)), isEmpty);
  });

  group("ThingMutations.rejectionFrequencyMeansDone, the rejection page's \"too often\" reason", () {
    test("a frequency that repeats means the Thing was done now and comes back after its wait", () {
      expect(ThingMutations.rejectionFrequencyMeansDone(const FrequencyData(repetitions: 1, repetitionsUnit: TimePeriod.week)), isTrue);
      expect(ThingMutations.rejectionFrequencyMeansDone(const FrequencyData(repetitions: 3, repetitionsUnit: TimePeriod.total)), isTrue);
    });

    test("a frequency that does not repeat, or no frequency, records nothing", () {
      expect(ThingMutations.rejectionFrequencyMeansDone(const FrequencyData(repetitions: 1, repetitionsUnit: TimePeriod.total)), isFalse);
      expect(ThingMutations.rejectionFrequencyMeansDone(const FrequencyData(repetitions: 1, repetitionsUnit: TimePeriod.anyTime)), isFalse);
      expect(ThingMutations.rejectionFrequencyMeansDone(null), isFalse);
    });
  });

  test("a frequency change built from the editor's data keeps the Thing's finish date (the rejection page's fix)", () {
    final ThingFS withDeadline = thing.copyWith(finishDate: DateTime.utc(2026, 12, 31));
    final FrequencyData edited = FrequencyData.fromThing(withDeadline).copyWith(repetitions: 2, repetitionsUnit: TimePeriod.week);
    expect(ThingMutations.frequencyChange(frequency: edited, now: now)["finishDate"], "2026-12-31T00:00:00.000Z");
  });
}
