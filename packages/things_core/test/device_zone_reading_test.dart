import "package:dart_mappable/dart_mappable.dart";
import "package:test/test.dart";
import "package:things_core/things_core.dart";

/// The app stores each date as UTC text. These tests pin that a completion counts for the local day, week, month and
/// year in which it happened (issue #102).
///
/// Each test builds its dates from local fields, so it means the same on a machine in any zone. On a machine in UTC a
/// stored date already reads on the right day, so only a run in another zone can fail: `packages/check.sh` runs the
/// tests again with `TZ=Europe/Madrid`. 2026-01-18 is a Sunday.
void main() {
  // The Thing as the app gets it back: written as stored text, then read the way the app reads a stored Thing.
  ThingFS storedAndReadBack(ThingFS thing) {
    final Map<String, dynamic> stored = thing.toMap()
      ..remove("id")
      ..remove("groupId");
    return thingFromStored(stored, id: thing.id!, groupId: thing.groupId).withDates((DateTime date) => date.toLocal());
  }

  ThingFS repeatingThing(TimePeriod unit, {required DateTime completedAt}) => storedAndReadBack(
    ThingFS(id: "t1", groupId: "g1", name: "Repeats", repetitions: 1, repetitionsUnit: unit, completionDates: <DateTime>[completedAt]),
  );

  group("withDates", () {
    // The date fields of the model, from its mapper: a single date, or a list, a set or a map of dates. A date inside
    // a nested model (none today) would not show here; such a model needs its own line in withDates.
    final ClassMapperBase<ThingFS> mapper = ThingFSMapper.ensureInitialized();
    bool holdsDates(Field<ThingFS, dynamic> field) =>
        field is Field<ThingFS, DateTime?> ||
        field is Field<ThingFS, Iterable<DateTime>?> ||
        field is Field<ThingFS, Iterable<DateTime?>?> ||
        field is Field<ThingFS, Map<Object?, DateTime?>?>;
    final List<Field<ThingFS, dynamic>> dateFields = mapper.fields.values.where(holdsDates).toList();

    test("converts every date field of a Thing", () {
      const String stored = "2026-01-01T12:00:00.000Z";
      final ThingFS thing = thingFromStored(
        <String, dynamic>{
          for (final Field<ThingFS, dynamic> field in dateFields) field.key: field is Field<ThingFS, DateTime?> ? stored : <String>[stored],
        },
        id: "t1",
        groupId: "g1",
      );
      final DateTime marker = DateTime(1999, 9, 9);

      final ThingFS converted = thing.withDates((DateTime date) => marker);

      expect(dateFields, isNotEmpty);
      for (final Field<ThingFS, dynamic> field in dateFields) {
        final Object? value = field.getter!(converted);
        expect(value is Iterable<Object?> ? value : <Object?>[value], <DateTime>[marker], reason: field.key);
      }
    });

    test("keeps the moment and the stored text of each date when the client moves it to the local zone", () {
      final ThingFS thing = thingFromStored(
        <String, dynamic>{
          "completionDates": <String>["2026-01-13T23:30:00.000Z"],
          "startDate": "2026-01-01T12:00:00.000Z",
        },
        id: "t1",
        groupId: "g1",
      );

      final ThingFS local = thing.withDates((DateTime date) => date.toLocal());

      expect(local.completionDates.single.isUtc, isFalse);
      expect(local.startDate!.isUtc, isFalse);
      expect(local.completionDates.single.isAtSameMomentAs(thing.completionDates.single), isTrue);
      expect(local.toMap(), thing.toMap());
    });
  });

  bool isProposed(ThingFS thing, DateTime now) =>
      thing.blockReason(date: now, endAvailableTime: now.add(const Duration(hours: 8)), allThings: <ThingFS>{thing}) == null;

  test("a daily Thing completed at 00:30 is not proposed again before the next local midnight", () {
    final ThingFS thing = repeatingThing(TimePeriod.day, completedAt: DateTime(2026, 1, 14, 0, 30));

    expect(thing.hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: DateTime(2026, 1, 14, 10)), isTrue);
    expect(thing.nextExecutionDate(date: DateTime(2026, 1, 14, 10)), DateTime(2026, 1, 15));
    expect(isProposed(thing, DateTime(2026, 1, 14, 10)), isFalse);
    expect(isProposed(thing, DateTime(2026, 1, 14, 23, 59)), isFalse);
    expect(isProposed(thing, DateTime(2026, 1, 15, 0, 1)), isTrue);
  });

  test("a daily Thing completed at 23:30 is proposed again after the next local midnight", () {
    final ThingFS thing = repeatingThing(TimePeriod.day, completedAt: DateTime(2026, 1, 14, 23, 30));

    expect(isProposed(thing, DateTime(2026, 1, 14, 23, 45)), isFalse);
    expect(isProposed(thing, DateTime(2026, 1, 15, 0, 15)), isTrue);
  });

  test("a weekly Thing completed late on a Sunday counts for that week, not for the next one", () {
    final ThingFS thing = repeatingThing(TimePeriod.week, completedAt: DateTime(2026, 1, 18, 23, 30));

    expect(thing.hasBeenCompletedAllTheTimesItShouldHaveBeenCompletedInTheTimeFrameOfTheGivenDate(date: DateTime(2026, 1, 12, 9)), isTrue);
    expect(isProposed(thing, DateTime(2026, 1, 18, 23, 45)), isFalse);
    expect(isProposed(thing, DateTime(2026, 1, 19, 0, 15)), isTrue);
  });

  test("a weekly Thing completed early on a Monday counts for the week that starts on that Monday", () {
    final ThingFS thing = repeatingThing(TimePeriod.week, completedAt: DateTime(2026, 1, 19, 0, 30));

    expect(thing.nextExecutionDate(date: DateTime(2026, 1, 19, 10)), DateTime(2026, 1, 26));
    expect(isProposed(thing, DateTime(2026, 1, 25, 23, 45)), isFalse);
    expect(isProposed(thing, DateTime(2026, 1, 26, 0, 15)), isTrue);
  });

  test("a monthly Thing completed in the first or the last hour of a month counts for that month", () {
    final ThingFS first = repeatingThing(TimePeriod.month, completedAt: DateTime(2026, 2, 1, 0, 30));
    expect(first.nextExecutionDate(date: DateTime(2026, 2, 10)), DateTime(2026, 3));
    expect(isProposed(first, DateTime(2026, 2, 28, 23, 45)), isFalse);

    final ThingFS last = repeatingThing(TimePeriod.month, completedAt: DateTime(2026, 2, 28, 23, 30));
    expect(isProposed(last, DateTime(2026, 2, 28, 23, 45)), isFalse);
    expect(isProposed(last, DateTime(2026, 3, 1, 0, 15)), isTrue);
  });

  test("a yearly Thing completed in the first or the last hour of a year counts for that year", () {
    final ThingFS first = repeatingThing(TimePeriod.year, completedAt: DateTime(2026, 1, 1, 0, 30));
    expect(first.nextExecutionDate(date: DateTime(2026, 6, 1)), DateTime(2027));
    expect(isProposed(first, DateTime(2026, 12, 31, 23, 45)), isFalse);

    final ThingFS last = repeatingThing(TimePeriod.year, completedAt: DateTime(2026, 12, 31, 23, 30));
    expect(isProposed(last, DateTime(2026, 12, 31, 23, 45)), isFalse);
    expect(isProposed(last, DateTime(2027, 1, 1, 0, 15)), isTrue);
  });
}
