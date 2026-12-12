extension DateTimeExtensions on DateTime {
  bool isSameDay(DateTime other) {
    return other.year == year && other.month == month && other.day == day;
  }

  bool isSameWeek(DateTime other) {
    DateTime startWeek = firstMomentOfWeek();
    DateTime endWeek = lastMomentOfWeek();
    return !startWeek.isAfter(other) && !endWeek.isBefore(other);
  }

  bool isSameMonth(DateTime other) {
    return other.year == year && other.month == month;
  }

  bool isSameYear(DateTime other) {
    return other.year == year;
  }

  // Altered version of in_date_utils package
  /// Returns start of the first day of the week
  ///
  /// For example: (2020, 4, 9, 15, 16) -> (2020, 4, 6, 0, 0, 0, 0).
  ///
  /// You can define first weekday (Monday, Sunday or Saturday) with
  /// parameter [firstWeekday]. It should be one of the constant values
  /// [DateTime.monday], ..., [DateTime.sunday].
  ///
  /// By default it's [DateTime.monday].
  DateTime firstMomentOfWeek({int? firstWeekday}) {
    assert(firstWeekday == null || firstWeekday > 0 && firstWeekday < 8);

    var days = weekday - (firstWeekday ?? DateTime.monday);
    if (days < 0) days += DateTime.daysPerWeek;

    return atSameZone(year, month, day - days, 0, 0, 0, 0, 0);
  }

  // Altered version of in_date_utils package
  /// Returns start of the last day of the week
  ///
  /// For example: (2020, 4, 9, 15, 16) -> (2020, 4, 12, 23, 59, 59, 999, 999).
  ///
  /// You can define first weekday (Monday, Sunday or Saturday) with
  /// parameter [firstWeekday]. It should be one of the constant values
  /// [DateTime.monday], ..., [DateTime.sunday].
  ///
  /// By default it's [DateTime.monday],
  /// so the last day will be [DateTime.sunday].
  DateTime lastMomentOfWeek({int? firstWeekday}) {
    assert(firstWeekday == null || firstWeekday > 0 && firstWeekday < 8);

    var days = (firstWeekday ?? DateTime.monday) - 1 - weekday;
    if (days < 0) days += DateTime.daysPerWeek;

    return atSameZone(year, month, day + days, 23, 59, 59, 999, 999);
  }

  bool get isLeapYear {
    // A leap year is divisible by 4, but not by 100 unless it is also divisible by 400.
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  int get daysInMonth {
    switch (month) {
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        return isLeapYear ? 29 : 28;
      default:
        return 31;
    }
  }

  int get daysInYear {
    return isLeapYear ? 366 : 365;
  }
}

/// Builds and changes dates in the zone of a date that the core receives, so the core never picks a zone itself.
///
/// The core reads calendar fields (the day, the hour, the weekday) from the dates that a client passes, so the zone of
/// those dates is the zone of every answer. The app passes plain local `DateTime` values, in the device's zone (it moves
/// each stored date there first): for them, these helpers give exactly what the `DateTime` constructor and `copyWith` give. The CLI passes `TZDateTime` values
/// (package `timezone`) in the person's zone, never in the zone of the machine: for them, the helpers move the date with
/// [add], which keeps its zone, until its fields match.
extension ZonedDateTimeExtensions on DateTime {
  // A subtype (for example TZDateTime) carries its own zone; `DateTime` itself knows only the machine's zone and UTC.
  // The types come from real dates, because a compiler (for example for the web) can give a plain date its own class.
  static final Set<Type> _plainTypes = <Type>{DateTime.fromMicrosecondsSinceEpoch(0).runtimeType, DateTime.utc(1970).runtimeType};

  bool get _isPlain => _plainTypes.contains(runtimeType);

  /// The date with these calendar fields in the zone of this date. Values out of range carry over, like in the `DateTime`
  /// constructor (day 32 of January is 1 February).
  ///
  /// A plain `DateTime` gives the local date of the `DateTime` constructor, also for a UTC date, as the core always did.
  /// For a zoned date, a time that the clocks skip at a daylight-saving change moves forward, like the constructor does.
  DateTime atSameZone(
    int year, [
    int month = 1,
    int day = 1,
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
    int microsecond = 0,
  ]) {
    if (_isPlain) return DateTime(year, month, day, hour, minute, second, millisecond, microsecond);
    final DateTime target = DateTime.utc(year, month, day, hour, minute, second, millisecond, microsecond);
    DateTime result = this;
    DateTime previous = this;
    // Each step corrects the offset of the step before. Two steps reach any time that exists; more never help.
    for (int step = 0; step < 4; step++) {
      final Duration gap = target.difference(_wallClock(result));
      if (gap == Duration.zero) return result;
      previous = result;
      result = result.add(gap);
    }
    // The time does not exist, so the steps jump between the moments just before and just after the skipped hour.
    return _wallClock(result).isAfter(target) ? result : previous;
  }

  /// This date with the given fields changed, in the zone of this date. A plain `DateTime` gives the same as `copyWith`.
  DateTime copyWithSameZone({int? year, int? month, int? day, int? hour, int? minute, int? second, int? millisecond, int? microsecond}) {
    if (_isPlain) {
      return copyWith(
        year: year,
        month: month,
        day: day,
        hour: hour,
        minute: minute,
        second: second,
        millisecond: millisecond,
        microsecond: microsecond,
      );
    }
    return atSameZone(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
      hour ?? this.hour,
      minute ?? this.minute,
      second ?? this.second,
      millisecond ?? this.millisecond,
      microsecond ?? this.microsecond,
    );
  }

  static DateTime _wallClock(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day, date.hour, date.minute, date.second, date.millisecond, date.microsecond);
}
