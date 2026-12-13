/// One day of a heat map, at local midnight. [isVisible] is false for a day that only fills its week, before the day of
/// the start or after the day of the end.
typedef HeatMapDay = ({DateTime date, bool isVisible});

/// The weeks that a heat map shows from the day of [start] to the day of [end]. Each week holds its 7 days, Sunday first.
///
/// The function builds each day from calendar fields. A step of 24 hours skips a day or shows a day twice across a
/// clock change, because [start] can have any time of day.
List<List<HeatMapDay>> heatMapWeeks({required DateTime start, required DateTime end}) {
  final DateTime startDay = DateTime(start.year, start.month, start.day);
  final DateTime endDay = DateTime(end.year, end.month, end.day);
  final List<List<HeatMapDay>> weeks = [];

  // Start from the beginning of the week containing start
  int dayOffset = -(start.weekday % 7);

  while (!DateTime(start.year, start.month, start.day + dayOffset).isAfter(endDay)) {
    final List<HeatMapDay> week = [];
    for (int d = 0; d < 7; d++) {
      final DateTime day = DateTime(start.year, start.month, start.day + dayOffset + d);
      week.add((date: day, isVisible: !day.isBefore(startDay) && !day.isAfter(endDay)));
    }
    weeks.add(week);
    dayOffset += 7;
  }

  return weeks;
}
