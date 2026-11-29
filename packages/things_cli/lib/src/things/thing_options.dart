import "package:args/args.dart";
import "package:things_cli/src/cli_exception.dart";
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
    ..addOption("start", valueHelp: "date", help: "Do not do it before this date, for example 2026-03-01 or 2026-03-01T09:00.$keep")
    ..addOption("finish", valueHelp: "date", help: "The deadline, for example 2026-03-31 or 2026-03-31T18:00.$keep")
    ..addMultiOption(
      "depends-on",
      valueHelp: "thing",
      splitCommas: false,
      help: "${forEdit ? "Add a dependency" : "A dependency"}: Things proposes this Thing only after that one is done. Repeat it for more.",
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
      ..addMultiOption("remove-need", valueHelp: "id or name", splitCommas: false, help: "Remove this Need. Repeat it for more.");
  }
}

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

/// The date of [option], or null when it is absent.
DateTime? dateOption(ArgResults results, String option) {
  final String? raw = results.option(option);
  if (raw == null) return null;
  // A date without a time zone is local time, like the dates that a person picks in the app.
  final DateTime? value = DateTime.tryParse(raw);
  if (value == null) throw thingOptionUsage("--$option must be a date, for example 2026-03-01 or 2026-03-01T09:00.");
  return value;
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
