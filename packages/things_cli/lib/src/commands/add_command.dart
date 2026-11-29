import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/dependency_options.dart";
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
  bool get needsTimeZone => true;

  @override
  String get description => "Add a Thing: a task, a habit, a reminder, an idea, or something to enjoy some day.";

  @override
  Future<CommandOutput> execute() async {
    final String? groupOption = argResults!.option("group");
    final String? nameOption = argResults!.option("name");
    if (groupOption == null || nameOption == null) throw thingOptionUsage("Pass --group and --name.");
    final DateTime now = zonedNow();
    final Duration? durationMin = minutesOption(argResults!, "duration-min");
    final Duration? durationMax = minutesOption(argResults!, "duration-max");
    final double? importance = importanceOption(argResults!);
    final DateTime? start = dateOption(argResults!, "start", zone);
    final DateTime? finish = dateOption(argResults!, "finish", zone);

    checkDependencyOptions(dependsOn: argResults!.multiOption("depends-on"), dependsOnFully: argResults!.multiOption("depends-on-fully"));
    final ThingsLibrary library = await loadLibrary();
    final GroupFS group = resolveGroup(groupOption, library);

    // Same start as the app's thing_creation.dart, then the optional fields. Omitted options keep the core defaults.
    final ThingFS base = ThingMutations.create(groupId: group.id!, name: nameOption, now: now);
    // The CLI picks the id before the write, so each new dependency can name its dependant, as in the app.
    final String id = context.newDocumentId();
    ThingFS thing = withFrequencyOptions(
      argResults!,
      base.copyWith(
        id: id,
        creationId: context.newId(),
        description: trimmedOrNull(argResults!.option("description")),
        importance: importance,
        durationMin: durationMin,
        durationMax: durationMax,
        startDate: start,
        finishDate: finish,
        weeklySchedule: weeklyScheduleOf(argResults!.multiOption("schedule"), null, newId: context.newId),
      ),
    );
    thing = thing.copyWith(dependencies: dependenciesWithAdded(thing, argResults!.multiOption("depends-on"), library));
    thing = thing.copyWith(
      dependencies: dependenciesWithAdded(
        thing,
        argResults!.multiOption("depends-on-fully"),
        library,
        completionCriteria: FinishedStatus.fullyFinished,
      ),
      needs: needsWithChanges(group, thing.needs, add: argResults!.multiOption("need")),
    );
    checkThingFields(thing);
    checkThingValid(thing, <ThingFS>{...library.things, thing});

    // Firestore keeps the id and the group id in the path, so the app removes them before a write. Firestore picks the id.
    final Map<String, dynamic> fields = thing.toMap()
      ..remove("id")
      ..remove("groupId");
    await firestore().createDocument("groups/${group.id}/things", fields, documentId: id);

    final ThingFS saved = thing;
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
