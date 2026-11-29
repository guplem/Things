import "package:things_cli/src/cli_exception.dart";
import "package:things_core/things_core.dart";
import "package:timezone/data/latest_all.dart" as tz_data;
import "package:timezone/timezone.dart" as tz;

/// The exit code for a wrong command line, from the BSD `sysexits.h` convention (the same as `usageExitCode`).
const int _usageExitCode = 64;

/// The time zone of one run of the CLI: the zone in which it reads and writes every wall-clock time.
///
/// The CLI never uses the zone of the machine: it runs on servers in UTC for people who live and travel elsewhere. The
/// only source of the zone is the `--tz` option (see [runZoneOption]): no environment variable and no stored default,
/// so every call says which zone it means.
///
/// Every date that the CLI gives to the core is a `TZDateTime` in this zone, so the core reads the days, the hours and
/// the weekdays of this zone (the core builds new dates in the zone of the dates that it receives).
class RunZone {
  RunZone._(this.name, this.location);

  /// Reads a zone: an IANA name in any case (`Europe/Madrid`, `europe/madrid`; right for daylight saving on any date),
  /// `UTC` or `Z` in any case, or a fixed offset (`+01:00`, `-0330`, `+05`). A fixed offset has no summer time, so an
  /// IANA name is better whenever the place is known. Fails with `time_zone_unknown`.
  factory RunZone.parse(String text) {
    final String trimmed = text.trim();
    if (trimmed.toUpperCase() == "Z" || trimmed.toUpperCase() == "UTC") return RunZone._("UTC", tz.UTC);
    final RegExpMatch? offset = RegExp(r"^([+-])(\d{2})(?::?(\d{2}))?$").firstMatch(trimmed);
    if (offset != null) {
      final int hours = int.parse(offset[2]!);
      final int minutes = int.parse(offset[3] ?? "0");
      if (hours > 14 || minutes > 59 || (hours == 14 && minutes > 0)) throw _unknown(text);
      final String name = "${offset[1]}${_twoDigits(hours)}:${_twoDigits(minutes)}";
      final Duration duration = Duration(hours: hours, minutes: minutes) * (offset[1] == "-" ? -1 : 1);
      // One zone and no transition: the same offset at every moment.
      return RunZone._(name, tz.Location(name, <int>[], <int>[], <tz.TimeZone>[tz.TimeZone(duration, isDst: false, abbreviation: name)]));
    }
    final tz.Location? location = _locationsByLowerCaseName()[trimmed.toLowerCase()];
    if (location == null) throw _unknown(text);
    return RunZone._(location.name, location);
  }

  /// The zone as the person gave it: an IANA name, `UTC`, or an offset such as `+01:00`.
  final String name;

  final tz.Location location;

  static Map<String, tz.Location>? _byLowerCaseName;

  // Only a named zone needs the database. Reading it takes about 10 ms, so a run reads it once, and only when it needs it.
  // The IANA names differ in more than case, so a lookup in lower case finds exactly one zone.
  static Map<String, tz.Location> _locationsByLowerCaseName() {
    if (_byLowerCaseName == null) {
      tz_data.initializeTimeZones();
      _byLowerCaseName = <String, tz.Location>{
        for (final MapEntry<String, tz.Location> entry in tz.timeZoneDatabase.locations.entries) entry.key.toLowerCase(): entry.value,
      };
    }
    return _byLowerCaseName!;
  }

  static CliException _unknown(String text) => CliException(
    ErrorCode.timeZoneUnknown,
    "Unknown time zone \"$text\". Use an IANA name such as Europe/Madrid or America/New_York, UTC, or an offset such as +01:00 "
    "(an offset has no summer time).",
    exitCode: _usageExitCode,
  );

  /// [instant] in this zone.
  tz.TZDateTime at(DateTime instant) => tz.TZDateTime.from(instant, location);

  /// The offset from UTC of this zone at [instant], in minutes.
  int utcOffsetMinutesAt(DateTime instant) => at(instant).timeZoneOffset.inMinutes;

  /// The date of the option `--[option]`: a date with an offset (`2026-12-01T09:00+01:00`, `...Z`) is that moment; a
  /// date without one (`2026-12-01`, `2026-12-01T09:00`) is that wall-clock time in this zone.
  ///
  /// The result keeps milliseconds, like the dates of the app (see [toMilliseconds]).
  ///
  /// A wall-clock time that does not exist here (the clocks skip it at a daylight-saving change) or that happens twice
  /// (the clocks repeat it) fails with `local_time_invalid`: the CLI never guesses which moment the person meant.
  tz.TZDateTime parseOption(String raw, {required String option}) {
    final String text = raw.trim();
    final DateTime? parsed = DateTime.tryParse(text);
    if (parsed == null) {
      throw CliException(
        ErrorCode.usage,
        "--$option must be a date, for example 2026-03-01, 2026-03-01T09:00, or 2026-03-01T09:00+01:00.",
        exitCode: _usageExitCode,
      );
    }
    // DateTime.parse returns a UTC date exactly when the text has an offset or a Z.
    if (parsed.isUtc) return at(toMilliseconds(parsed));
    final DateTime wallClock = toMilliseconds(_wallClockOf(text));
    final List<tz.TZDateTime> moments = _momentsAt(wallClock);
    if (moments.length == 1) return moments.single;
    final String local = _formatWallClock(wallClock);
    if (moments.isEmpty) {
      throw CliException(
        ErrorCode.localTimeInvalid,
        "--$option $local does not exist in $name: the clocks skip it at a daylight-saving change. Give another time.",
        exitCode: _usageExitCode,
      );
    }
    throw CliException(
      ErrorCode.localTimeInvalid,
      "--$option $local happens twice in $name: the clocks repeat it at a daylight-saving change. "
      "Add the offset of the one you mean: ${moments.map((tz.TZDateTime moment) => "$local${_offsetText(moment.timeZoneOffset)}").join(" or ")}.",
      exitCode: _usageExitCode,
    );
  }

  /// A date that an old app stored as text, as a UTC date. Text without an offset is that wall-clock time in this zone;
  /// at a daylight-saving change, the time library picks one moment, because stored data cannot be refused.
  DateTime parseStored(String text) {
    final DateTime parsed = DateTime.parse(text);
    final DateTime moment = parsed.isUtc ? parsed : _atWallClock(_wallClockOf(text));
    return DateTime.fromMicrosecondsSinceEpoch(moment.microsecondsSinceEpoch, isUtc: true);
  }

  /// [instant] for the text output: the wall-clock time in this zone with its offset, then the zone, for example
  /// `2026-12-01T09:00+01:00 (Europe/Madrid)`. `--at` and `--start` read the first part back as the same moment.
  String format(DateTime instant) {
    final tz.TZDateTime local = at(instant);
    return "${_formatWallClock(local)}${_offsetText(local.timeZoneOffset)} ($name)";
  }

  // The fields of a date text without an offset, as a UTC date, so that no step reads the zone of the machine.
  static DateTime _wallClockOf(String text) => DateTime.tryParse("${text}Z") ?? DateTime.parse("${text}T00:00Z");

  tz.TZDateTime _atWallClock(DateTime wallClock) => tz.TZDateTime(
    location,
    wallClock.year,
    wallClock.month,
    wallClock.day,
    wallClock.hour,
    wallClock.minute,
    wallClock.second,
    wallClock.millisecond,
    wallClock.microsecond,
  );

  // Every moment whose wall-clock time in this zone is [wallClock]: none in a skipped hour, two in a repeated hour.
  List<tz.TZDateTime> _momentsAt(DateTime wallClock) {
    final int wallMilliseconds = wallClock.millisecondsSinceEpoch;
    const int day = Duration.millisecondsPerDay;
    // A zone changes its offset at most a few times a year, so the offsets a day before and after cover every candidate.
    final Set<Duration> offsets = <Duration>{
      for (final int shift in <int>[-day, 0, day]) location.timeZone(wallMilliseconds + shift).offset,
    };
    final List<tz.TZDateTime> moments = <tz.TZDateTime>[
      for (final Duration offset in offsets)
        if (location.timeZone(wallMilliseconds - offset.inMilliseconds).offset == offset) at(wallClock.subtract(offset)),
    ];
    return moments..sort((tz.TZDateTime a, tz.TZDateTime b) => a.compareTo(b));
  }

  static String _formatWallClock(DateTime date) {
    final String seconds = date.second == 0 && date.millisecond == 0 && date.microsecond == 0
        ? ""
        : ":${_twoDigits(date.second)}${date.millisecond == 0 && date.microsecond == 0 ? "" : ".${date.millisecond.toString().padLeft(3, "0")}"}";
    return "${date.year.toString().padLeft(4, "0")}-${_twoDigits(date.month)}-${_twoDigits(date.day)}"
        "T${_twoDigits(date.hour)}:${_twoDigits(date.minute)}$seconds";
  }

  static String _offsetText(Duration offset) {
    final int minutes = offset.inMinutes.abs();
    return "${offset.isNegative ? "-" : "+"}${_twoDigits(minutes ~/ 60)}:${_twoDigits(minutes % 60)}";
  }

  static String _twoDigits(int n) => n.toString().padLeft(2, "0");
}

/// [date] without its microseconds, as a UTC date. The app on the web keeps milliseconds only, so the CLI records,
/// prints and compares moments to the millisecond too.
DateTime toMilliseconds(DateTime date) => DateTime.fromMillisecondsSinceEpoch(date.millisecondsSinceEpoch, isUtc: true);

/// Whether [a] and [b] are the same moment to the millisecond. A completion that an older CLI stored with microseconds
/// still matches the time that the CLI prints for it.
bool sameMillisecond(DateTime a, DateTime b) => a.millisecondsSinceEpoch == b.millisecondsSinceEpoch;

/// The zone of the `--tz` [option], or null when it is absent or empty. Never the zone of the machine.
RunZone? runZoneOption(String? option) => option == null || option.trim().isEmpty ? null : RunZone.parse(option);

/// The error of a command that needs a zone when none is set. Its message is enough to fix a script in one step.
const CliException timeZoneRequired = CliException(
  ErrorCode.timeZoneRequired,
  "This command needs your time zone: pass --tz <zone>, for example --tz Europe/Madrid (an IANA name), --tz UTC, "
  "or --tz +01:00. things never uses the zone of the machine and has no default zone.",
  exitCode: _usageExitCode,
);

/// The keys of the date fields of a Thing that [thingInZone] converts. A test checks that it lists every date field.
const List<String> thingDateKeys = <String>[
  "completionDates",
  "deletionDate",
  "startDate",
  "finishDate",
  "lastRejection",
  "lastUpdateOfDependants",
  "updateDate",
];

/// The keys of the date fields of a user that [userInZone] converts. A test checks that it lists every date field.
const List<String> userDateKeys = <String>["sessionStart", "activeThingSetDate", "calendarStartDate"];

/// [thing] with every date in [zone]. Stored dates decode as UTC dates, and the core must read them in the zone of the run.
ThingFS thingInZone(ThingFS thing, RunZone zone) {
  DateTime? inZone(DateTime? date) => date == null ? null : zone.at(date);
  return thing.copyWith(
    completionDates: thing.completionDates.map(zone.at).toList(),
    deletionDate: inZone(thing.deletionDate),
    startDate: inZone(thing.startDate),
    finishDate: inZone(thing.finishDate),
    lastRejection: inZone(thing.lastRejection),
    lastUpdateOfDependants: inZone(thing.lastUpdateOfDependants),
    updateDate: inZone(thing.updateDate),
  );
}

/// [user] with every date in [zone], like [thingInZone].
UserFS userInZone(UserFS user, RunZone zone) {
  DateTime? inZone(DateTime? date) => date == null ? null : zone.at(date);
  return user.copyWith(
    sessionStart: inZone(user.sessionStart),
    activeThingSetDate: inZone(user.activeThingSetDate),
    calendarStartDate: inZone(user.calendarStartDate),
  );
}
