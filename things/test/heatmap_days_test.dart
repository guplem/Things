import "package:flutter_test/flutter_test.dart";
import "package:things/global/widgets/heatmap/heatmap_days.dart";

/// The heat map of the completions starts at the first completion, which is a local date with its time of day.
///
/// The cases across a clock change fail only on a machine with clock changes. In Europe/Madrid the clocks go forward
/// on 2026-03-29 and back on 2026-10-25. Run them with `TZ=Europe/Madrid flutter test`.
void main() {
  List<DateTime> visibleDays(List<List<HeatMapDay>> weeks) => [
    for (final List<HeatMapDay> week in weeks)
      for (final HeatMapDay day in week)
        if (day.isVisible) day.date,
  ];

  void expectWholeWeeksOfCalendarDays(List<List<HeatMapDay>> weeks) {
    final List<DateTime> days = [for (final List<HeatMapDay> week in weeks) ...week.map((HeatMapDay day) => day.date)];
    expect(days.length, weeks.length * 7);
    expect(days.first.weekday, DateTime.sunday);
    for (int i = 0; i < days.length; i++) {
      // Each day is the midnight of the calendar day after the one before: no day twice and no day skipped.
      expect(days[i], DateTime(days.first.year, days.first.month, days.first.day + i));
    }
  }

  test("shows each day once from the day of the start to the day of the end", () {
    final List<List<HeatMapDay>> weeks = heatMapWeeks(start: DateTime(2026, 1, 13, 18, 45), end: DateTime(2026, 1, 20, 9));

    expectWholeWeeksOfCalendarDays(weeks);
    expect(visibleDays(weeks), [for (int day = 13; day <= 20; day++) DateTime(2026, 1, day)]);
    expect(weeks.first.first.date, DateTime(2026, 1, 11));
    expect(weeks.last.last.date, DateTime(2026, 1, 24));
  });

  test("shows the day of the end when the start has a later time of day", () {
    final List<List<HeatMapDay>> weeks = heatMapWeeks(start: DateTime(2026, 1, 13, 23, 30), end: DateTime(2026, 1, 15, 8));

    expect(visibleDays(weeks), [DateTime(2026, 1, 13), DateTime(2026, 1, 14), DateTime(2026, 1, 15)]);
  });

  test("skips no day when the clocks go forward after a start late in the evening", () {
    final List<List<HeatMapDay>> weeks = heatMapWeeks(start: DateTime(2026, 3, 27, 23, 30), end: DateTime(2026, 4, 2, 12));

    expectWholeWeeksOfCalendarDays(weeks);
    expect(visibleDays(weeks), [for (int day = 27; day <= 33; day++) DateTime(2026, 3, day)]);
  });

  test("shows no day twice when the clocks go back after a start early in the night", () {
    final List<List<HeatMapDay>> weeks = heatMapWeeks(start: DateTime(2026, 10, 23, 0, 30), end: DateTime(2026, 10, 28, 12));

    expectWholeWeeksOfCalendarDays(weeks);
    expect(visibleDays(weeks), [for (int day = 23; day <= 28; day++) DateTime(2026, 10, day)]);
  });

  test("shows one day when the start and the end are on the same day", () {
    expect(visibleDays(heatMapWeeks(start: DateTime(2026, 1, 13, 18), end: DateTime(2026, 1, 13, 9))), [DateTime(2026, 1, 13)]);
  });
}
