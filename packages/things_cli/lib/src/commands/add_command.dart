import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class AddCommand extends ThingsCommand {
  AddCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("group", valueHelp: "id or name", help: "The group of the new Thing. Required.")
      ..addOption("name", help: "The name of the new Thing. Required, like in the app.")
      ..addOption("description", help: "A longer description.")
      ..addOption(
        "importance",
        allowed: ImportanceLevel.values.map((ImportanceLevel level) => level.name),
        help: "One of the app's importance levels. Default: mandatory, like the app.",
      )
      ..addOption("duration-min", valueHelp: "minutes", help: "The shortest time that it takes. Default: 0.")
      ..addOption("duration-max", valueHelp: "minutes", help: "The longest time that it takes. Default: 5.")
      ..addOption("start", valueHelp: "date", help: "Do not do it before this date, for example 2026-03-01 or 2026-03-01T09:00.")
      ..addOption("finish", valueHelp: "date", help: "The deadline, for example 2026-03-31 or 2026-03-31T18:00.");
  }

  @override
  String get name => "add";

  @override
  String get description => "Add a Thing: a task, a habit, a reminder, an idea, or something to enjoy some day.";

  @override
  Future<CommandOutput> execute() async {
    final String? groupOption = argResults!.option("group");
    final String? nameOption = argResults!.option("name");
    if (groupOption == null || nameOption == null) throw _usage("Pass --group and --name.");
    final DateTime now = context.now();
    final Duration? durationMin = _minutes("duration-min");
    final Duration? durationMax = _minutes("duration-max");
    final double? importance = _importance();
    final DateTime? start = _date("start");
    final DateTime? finish = _date("finish");
    if ((durationMin ?? Duration.zero) > (durationMax ?? const Duration(minutes: 5))) {
      throw _usage("--duration-min must not be longer than --duration-max.");
    }
    if (start != null && finish != null && finish.isBefore(start)) throw _usage("--finish must not be before --start.");

    final ThingsLibrary library = await loadLibrary();
    final GroupFS group = resolveGroup(groupOption, library);

    // Same start as the app's thing_creation.dart, then the optional fields. Omitted options keep the core defaults.
    final ThingFS base = ThingMutations.create(groupId: group.id!, name: nameOption, now: now);
    final ThingFS thing = base.copyWith(
      creationId: context.newId(),
      description: _trimToNull(argResults!.option("description")),
      importance: importance,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: start,
      finishDate: finish,
    );
    final ThingInvalidReason? invalid = thing.invalidReason(allThings: library.things);
    if (invalid != null) throw CliException(ErrorCode.invalidThing, _invalidMessage(invalid));

    // Firestore keeps the id and the group id in the path, so the app removes them before a write. Firestore picks the id.
    final Map<String, dynamic> fields = thing.toMap()
      ..remove("id")
      ..remove("groupId");
    final RemoteDocument created = await firestore().createDocument("groups/${group.id}/things", fields);

    final ThingFS saved = thing.copyWith(id: created.id);
    final ThingState state = ThingState(
      saved,
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    return CommandOutput(
      json: <String, Object?>{"thing": state.toJson(instanceUrl: session.credentials.instanceUrl)},
      text: "Added: ${state.toLine()}",
    );
  }

  static String? _trimToNull(String? text) {
    final String? trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  Duration? _minutes(String option) {
    final String? raw = argResults!.option(option);
    if (raw == null) return null;
    final int? minutes = int.tryParse(raw);
    if (minutes == null || minutes < 0) throw _usage("--$option must be a whole number of minutes, 0 or more.");
    return Duration(minutes: minutes);
  }

  // The app's slider stores only the exact value of a level, so the CLI takes a level name, never a number.
  double? _importance() {
    final String? raw = argResults!.option("importance");
    return raw == null ? null : ImportanceLevel.values.byName(raw).value;
  }

  DateTime? _date(String option) {
    final String? raw = argResults!.option(option);
    if (raw == null) return null;
    // A date without a time zone is local time, like the dates that a person picks in the app.
    final DateTime? value = DateTime.tryParse(raw);
    if (value == null) throw _usage("--$option must be a date, for example 2026-03-01 or 2026-03-01T09:00.");
    return value;
  }

  static CliException _usage(String message) => CliException(ErrorCode.usage, message, exitCode: 64);

  static String _invalidMessage(ThingInvalidReason reason) => switch (reason) {
    ThingInvalidReason.nameOrDescriptionRequired => "A Thing needs a name or a description.",
    ThingInvalidReason.incompatibleDependencies => "A dependency requires a Thing that can never be fully finished.",
    ThingInvalidReason.circularDependencies => "The Thing would depend on itself.",
  };
}
