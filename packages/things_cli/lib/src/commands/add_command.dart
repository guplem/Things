import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class AddCommand extends ThingsCommand {
  AddCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("group", valueHelp: "id or name", help: "The group of the new Thing. Required.");
    addThingFieldOptions(argParser, forEdit: false);
  }

  @override
  String get name => "add";

  @override
  String get description => "Add a Thing: a task, a habit, a reminder, an idea, or something to enjoy some day.";

  @override
  Future<CommandOutput> execute() async {
    final String? groupOption = argResults!.option("group");
    final String? nameOption = argResults!.option("name");
    if (groupOption == null || nameOption == null) throw thingOptionUsage("Pass --group and --name.");
    final DateTime now = context.now();
    final Duration? durationMin = minutesOption(argResults!, "duration-min");
    final Duration? durationMax = minutesOption(argResults!, "duration-max");
    final double? importance = importanceOption(argResults!);
    final DateTime? start = dateOption(argResults!, "start");
    final DateTime? finish = dateOption(argResults!, "finish");

    final ThingsLibrary library = await loadLibrary();
    final GroupFS group = resolveGroup(groupOption, library);

    // Same start as the app's thing_creation.dart, then the optional fields. Omitted options keep the core defaults.
    final ThingFS base = ThingMutations.create(groupId: group.id!, name: nameOption, now: now);
    final ThingFS thing = base.copyWith(
      creationId: context.newId(),
      description: trimmedOrNull(argResults!.option("description")),
      importance: importance,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: start,
      finishDate: finish,
    );
    checkThingFields(thing);
    final ThingInvalidReason? invalid = thing.invalidReason(allThings: library.things);
    if (invalid != null) throw CliException(ErrorCode.invalidThing, invalidThingMessage(invalid));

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
}
