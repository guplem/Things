import "package:args/args.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/things/dependency_options.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/time/run_zone.dart";
import "package:things_core/things_core.dart";

/// The options that set the fields of a Thing, shared by `add` and `edit`, so both read them the same way.
void addThingFieldOptions(ArgParser parser, {required bool forEdit}) {
  final String keep = forEdit ? " Without it, the value stays." : "";
  parser
    ..addOption("name", help: forEdit ? "The new name.$keep" : "The name of the new Thing. Required, like in the app.")
    ..addOption("description", help: "A longer description.$keep")
    ..addOption(
      "importance",
      allowed: ImportanceLevel.values.map((ImportanceLevel level) => level.name),
      help: forEdit ? "One of the app's importance levels.$keep" : "One of the app's importance levels. Default: mandatory, like the app.",
    )
    ..addOption("duration-min", valueHelp: "minutes", help: "The shortest time that it takes.${forEdit ? keep : " Default: 0."}")
    ..addOption("duration-max", valueHelp: "minutes", help: "The longest time that it takes.${forEdit ? keep : " Default: 5."}")
    ..addOption(
      "start",
      valueHelp: "date",
      help: "Do not do it before this date, for example 2026-03-01 or 2026-03-01T09:00 (in --tz), or 2026-03-01T09:00+01:00.$keep",
    )
    ..addOption(
      "finish",
      valueHelp: "date",
      help: "The deadline, for example 2026-03-31 or 2026-03-31T18:00 (in --tz), or 2026-03-31T18:00+02:00.$keep",
    )
    ..addOption(
      "repetitions",
      valueHelp: "count",
      help: "How many times to do it in each --repetitions-unit, 1 or more.${forEdit ? keep : " Default: 1."}",
    )
    ..addOption(
      "repetitions-unit",
      allowed: repetitionsUnits.keys,
      help:
          "The period of --repetitions: total (only that many times ever), any-time (no limit), or a calendar period.${forEdit ? keep : " Default: total."}",
    )
    ..addOption(
      "wait",
      valueHelp: "count",
      help: "How long to wait after each completion, in --wait-unit, 0 or more.${forEdit ? keep : " Default: 0."}",
    )
    ..addOption("wait-unit", allowed: waitUnits.keys, help: "The unit of --wait.${forEdit ? keep : " Default: day."}")
    ..addMultiOption(
      "schedule",
      valueHelp: "days HH:MM-HH:MM",
      splitCommas: false,
      help:
          "A weekly time window when Things may propose it, for example \"mon-fri 09:00-17:00\" or \"sat,sun 10:00-12:00\" "
          "(days: mon..sun, weekdays, weekends, daily). Repeat it for more.${forEdit ? " It replaces every window that the Thing has." : ""}",
    )
    ..addMultiOption(
      "depends-on",
      valueHelp: "thing",
      splitCommas: false,
      help: "${forEdit ? "Add a dependency" : "A dependency"}: Things proposes this Thing only after that one is done (for now). Repeat it for more.",
    )
    ..addMultiOption(
      "depends-on-fully",
      valueHelp: "thing",
      splitCommas: false,
      help:
          "Like --depends-on, but that Thing must be fully finished (no repetition left).${forEdit ? " It also changes the rule of an existing dependency." : ""}",
    )
    ..addMultiOption(
      "need",
      valueHelp: "id or name",
      splitCommas: false,
      help: "${forEdit ? "Add a Need" : "A Need"} of the group (see `things group needs`), for example a car. Repeat it for more.",
    );
  if (forEdit) {
    parser
      ..addMultiOption("remove-dependency", valueHelp: "thing", splitCommas: false, help: "Remove the dependency on this Thing. Repeat it for more.")
      ..addMultiOption("remove-need", valueHelp: "id or name", splitCommas: false, help: "Remove this Need. Repeat it for more.")
      ..addMultiOption(
        "dependency-rule",
        valueHelp: "thing=rule",
        splitCommas: false,
        help: "Change the rule of an existing dependency: fully-finished or temporarily-finished, for example g1/t1=fully-finished.",
      );
  }
}

/// The `--repetitions-unit` values, in the order of the app's frequency editor.
const Map<String, TimePeriod> repetitionsUnits = <String, TimePeriod>{
  "any-time": TimePeriod.anyTime,
  "total": TimePeriod.total,
  "hour": TimePeriod.hour,
  "day": TimePeriod.day,
  "week": TimePeriod.week,
  "month": TimePeriod.month,
  "year": TimePeriod.year,
};

/// The `--wait-unit` values, as the app's frequency editor offers them.
const Map<String, TimePeriod> waitUnits = <String, TimePeriod>{
  "minute": TimePeriod.minute,
  "hour": TimePeriod.hour,
  "day": TimePeriod.day,
  "week": TimePeriod.week,
  "month": TimePeriod.month,
  "year": TimePeriod.year,
};

/// The option name of [period], the same in `--repetitions-unit`, `--wait-unit` and the JSON output.
String timePeriodName(TimePeriod period) => period == TimePeriod.anyTime ? "any-time" : period.name;

/// The options that set the frequency.
const List<String> frequencyOptions = <String>["repetitions", "repetitions-unit", "wait", "wait-unit"];

/// [thing] with the frequency options that [results] holds. An absent option keeps the value of [thing].
ThingFS withFrequencyOptions(ArgResults results, ThingFS thing) {
  final int? repetitions = _countOption(results, "repetitions", minimum: 1);
  final int? wait = _countOption(results, "wait", minimum: 0);
  final String? repetitionsUnit = results.option("repetitions-unit");
  final String? waitUnit = results.option("wait-unit");
  return thing.copyWith(
    repetitions: repetitions,
    repetitionsUnit: repetitionsUnit == null ? null : repetitionsUnits[repetitionsUnit],
    wait: wait,
    waitUnit: waitUnit == null ? null : waitUnits[waitUnit],
  );
}

int? _countOption(ArgResults results, String option, {required int minimum}) {
  final String? raw = results.option(option);
  if (raw == null) return null;
  final int? value = int.tryParse(raw);
  if (value == null || value < minimum) throw thingOptionUsage("--$option must be a whole number, $minimum or more.");
  return value;
}

const List<String> _dayNames = <String>["mon", "tue", "wed", "thu", "fri", "sat", "sun"];

/// The weekly schedule of the `--schedule` windows [specs], or null when there is none.
///
/// A window equal to one of [current] (same days and times) keeps its id, so an unchanged window stays the same in the stored list.
/// A new window takes its id from [newId].
WeeklySchedule? weeklyScheduleOf(List<String> specs, WeeklySchedule? current, {required String Function() newId}) {
  if (specs.isEmpty) return null;
  final List<WeekSchedule> available = <WeekSchedule>[...?current?.list];
  final List<WeekSchedule> windows = <WeekSchedule>[];
  for (final String spec in specs) {
    final WeekSchedule parsed = _parseWindow(spec, newId);
    final WeekSchedule? same = available.where((WeekSchedule w) => _sameWindow(w, parsed)).firstOrNull;
    if (same != null) available.remove(same);
    windows.add(same ?? parsed);
  }
  return WeeklySchedule(windows);
}

bool _sameWindow(WeekSchedule a, WeekSchedule b) =>
    a.timeFrame.start == b.timeFrame.start &&
    a.timeFrame.end == b.timeFrame.end &&
    <int>[for (int day = 1; day <= 7; day++) day].every((int day) => a.isDayIncluded(day) == b.isDayIncluded(day));

WeekSchedule _parseWindow(String spec, String Function() newId) {
  final CliException invalid = thingOptionUsage(
    "--schedule \"$spec\" must be \"<days> <HH:MM>-<HH:MM>\", for example \"mon-fri 09:00-17:00\". Days: mon..sun, weekdays, weekends, daily.",
  );
  final List<String> parts = spec.trim().toLowerCase().split(RegExp(r"\s+"));
  if (parts.length != 2) throw invalid;
  final Set<int> days = <int>{};
  for (final String token in parts[0].split(",")) {
    final List<String> range = token.split("-");
    if (token == "weekdays") {
      days.addAll(<int>[1, 2, 3, 4, 5]);
    } else if (token == "weekends") {
      days.addAll(<int>[6, 7]);
    } else if (token == "daily") {
      days.addAll(<int>[1, 2, 3, 4, 5, 6, 7]);
    } else if (range.length == 2 && _dayNames.contains(range[0]) && _dayNames.contains(range[1])) {
      final int from = _dayNames.indexOf(range[0]) + 1;
      final int to = _dayNames.indexOf(range[1]) + 1;
      if (to < from) throw invalid;
      days.addAll(<int>[for (int day = from; day <= to; day++) day]);
    } else if (_dayNames.contains(token)) {
      days.add(_dayNames.indexOf(token) + 1);
    } else {
      throw invalid;
    }
  }
  final RegExpMatch? times = RegExp(r"^(\d{1,2}):(\d{2})-(\d{1,2}):(\d{2})$").firstMatch(parts[1]);
  if (times == null) throw invalid;
  final List<int> numbers = <int>[for (int i = 1; i <= 4; i++) int.parse(times.group(i)!)];
  if (numbers[0] > 23 || numbers[2] > 23 || numbers[1] > 59 || numbers[3] > 59) throw invalid;
  final DayTime start = DayTime(hour: numbers[0], minute: numbers[1]);
  final DayTime end = DayTime(hour: numbers[2], minute: numbers[3]);
  // The core includes a moment only strictly between the start and the end, so a window that does not end after it starts never matches.
  if (!end.isAfter(start)) throw thingOptionUsage("--schedule \"$spec\": the end time must be after the start time.");
  return WeekSchedule(
    DayTimeFrame(start: start, end: end),
    monday: days.contains(1),
    tuesday: days.contains(2),
    wednesday: days.contains(3),
    thursday: days.contains(4),
    friday: days.contains(5),
    saturday: days.contains(6),
    sunday: days.contains(7),
    id: newId(),
  );
}

/// The JSON form of [schedule]: one entry per window, with the days in the `--schedule` names.
List<Object?> weeklyScheduleJson(WeeklySchedule? schedule) => <Object?>[
  for (final WeekSchedule window in schedule?.list ?? <WeekSchedule>[])
    <String, Object?>{
      "id": window.id,
      "days": <String>[
        for (int day = 1; day <= 7; day++)
          if (window.isDayIncluded(day)) _dayNames[day - 1],
      ],
      "start": window.timeFrame.start.toStringFormatted,
      "end": window.timeFrame.end.toStringFormatted,
    },
];

/// A usage error (exit code 64) with [message].
CliException thingOptionUsage(String message) => CliException(ErrorCode.usage, message, exitCode: 64);

/// The minutes of [option], or null when it is absent.
Duration? minutesOption(ArgResults results, String option) {
  final String? raw = results.option(option);
  if (raw == null) return null;
  final int? minutes = int.tryParse(raw);
  if (minutes == null || minutes < 0) throw thingOptionUsage("--$option must be a whole number of minutes, 0 or more.");
  return Duration(minutes: minutes);
}

// The app's slider stores only the exact value of a level, so the CLI takes a level name, never a number.
double? importanceOption(ArgResults results) {
  final String? raw = results.option("importance");
  return raw == null ? null : ImportanceLevel.values.byName(raw).value;
}

/// The date of [option] in [zone], or null when it is absent. A date without an offset is that wall-clock time in [zone],
/// like the dates that a person picks in the app on their own device (see [RunZone.parseOption]).
DateTime? dateOption(ArgResults results, String option, RunZone zone) {
  final String? raw = results.option(option);
  return raw == null ? null : zone.parseOption(raw, option: option);
}

/// [text] trimmed, or null when nothing is left.
String? trimmedOrNull(String? text) {
  final String? trimmed = text?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

/// Checks the rules that the app's editors enforce in their controls: the minimum duration is not longer than the
/// maximum, and the finish is not before the start.
void checkThingFields(ThingFS thing) {
  if (thing.durationMin > thing.durationMax) throw thingOptionUsage("The minimum duration must not be longer than the maximum duration.");
  final DateTime? start = thing.startDate;
  final DateTime? finish = thing.finishDate;
  if (start != null && finish != null && finish.isBefore(start)) throw thingOptionUsage("The finish date must not be before the start date.");
}

/// Fails when the core refuses [thing], with the same check as the app's Thing editor before a save.
/// [allThings] must hold [thing] in its new form, so the cycle check sees the new dependencies.
void checkThingValid(ThingFS thing, Set<ThingFS> allThings) {
  final ThingInvalidReason? reason = thing.invalidReason(allThings: allThings);
  switch (reason) {
    case null:
      return;
    case ThingInvalidReason.nameOrDescriptionRequired:
      throw const CliException(ErrorCode.invalidThing, "A Thing needs a name or a description.");
    case ThingInvalidReason.incompatibleDependencies:
      throw const CliException(ErrorCode.dependencyIncompatible, "A dependency requires that a Thing which never ends is fully finished.");
    case ThingInvalidReason.circularDependencies:
      throw const CliException(ErrorCode.dependencyCycle, "The dependencies would make a circle: a Thing would wait for itself.");
  }
}

/// The options of `reject` that change the Thing first, one per reason of the app's rejection page: what it needs, what
/// it waits for, how long it takes, when it can be done, how often, and how important it is.
void addRejectionReasonOptions(ArgParser parser) {
  parser
    ..addMultiOption(
      "need",
      valueHelp: "id or name",
      splitCommas: false,
      help: "It needs this Need of its group, which you do not have now. Repeat it for more.",
    )
    ..addMultiOption("depends-on", valueHelp: "thing", splitCommas: false, help: "It must wait for this Thing. Repeat it for more.")
    ..addMultiOption("depends-on-fully", valueHelp: "thing", splitCommas: false, help: "It must wait until this Thing is fully finished.")
    ..addOption("duration-min", valueHelp: "minutes", help: "Its new shortest time.")
    ..addOption("duration-max", valueHelp: "minutes", help: "Its new longest time.")
    ..addOption("start", valueHelp: "date", help: "Do not propose it before this date.")
    ..addMultiOption("schedule", valueHelp: "days HH:MM-HH:MM", splitCommas: false, help: "Its new weekly time windows, like `edit --schedule`.")
    ..addOption(
      "repetitions",
      valueHelp: "count",
      help:
          "Its new repetitions, like `edit`. A frequency that repeats means it was done recently: it counts as done now and comes back after its wait.",
    )
    ..addOption("repetitions-unit", allowed: repetitionsUnits.keys, help: "Its new repetitions unit, like `edit`.")
    ..addOption("wait", valueHelp: "count", help: "Its new wait after each completion, like `edit`.")
    ..addOption("wait-unit", allowed: waitUnits.keys, help: "Its new wait unit, like `edit`.")
    ..addOption(
      "importance",
      allowed: ImportanceLevel.values.map((ImportanceLevel level) => level.name),
      help: "Its new importance. When it is above your minimum importance, it becomes your new minimum, like in the app.",
    );
}

/// [thing] with the reason options of `reject` (see [addRejectionReasonOptions]), checked like the app's rejection page.
/// It returns [thing] itself when no option is given.
ThingFS rejectionEdited(ArgResults results, ThingFS thing, ThingsLibrary library, {required String Function() newId, required RunZone zone}) {
  const List<String> options = <String>[
    "need",
    "depends-on",
    "depends-on-fully",
    "duration-min",
    "duration-max",
    "start",
    "schedule",
    ...frequencyOptions,
    "importance",
  ];
  if (!options.any(results.wasParsed)) return thing;
  checkDependencyOptions(dependsOn: results.multiOption("depends-on"), dependsOnFully: results.multiOption("depends-on-fully"));
  final List<String> schedule = results.multiOption("schedule");
  ThingFS edited = withFrequencyOptions(results, thing).copyWith(
    importance: importanceOption(results),
    durationMin: minutesOption(results, "duration-min"),
    durationMax: minutesOption(results, "duration-max"),
    startDate: dateOption(results, "start", zone) ?? thing.startDate,
    weeklySchedule: schedule.isEmpty ? thing.weeklySchedule : weeklyScheduleOf(schedule, thing.weeklySchedule, newId: newId),
  );
  edited = edited.copyWith(dependencies: dependenciesWithAdded(edited, results.multiOption("depends-on"), library));
  edited = edited.copyWith(
    dependencies: dependenciesWithAdded(edited, results.multiOption("depends-on-fully"), library, completionCriteria: FinishedStatus.fullyFinished),
    needs: needsWithChanges(groupOf(thing, library), edited.needs, add: results.multiOption("need")),
  );
  checkThingFields(edited);
  checkThingValid(edited, <ThingFS>{...library.things.where((ThingFS t) => !(t.id == thing.id && t.groupId == thing.groupId)), edited});
  return edited;
}
