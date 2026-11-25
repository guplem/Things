import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The fields that `--clear` can remove. A cleared duration goes back to the default of a new Thing.
const List<String> clearableFields = <String>["description", "start", "finish", "duration-min", "duration-max"];

class EditCommand extends ThingsCommand {
  EditCommand(super.context, {required super.jsonMode}) {
    addThingFieldOptions(argParser, forEdit: true);
    argParser.addMultiOption(
      "clear",
      allowed: clearableFields,
      help: "Remove these values (comma-separated). A cleared duration goes back to the default of a new Thing (0 and 5 minutes).",
    );
  }

  @override
  String get name => "edit";

  @override
  String get description => "Change a Thing: its name, description, importance, durations, or start and finish dates. Only the given fields change.";

  @override
  String get invocation => "things edit <thing> [options]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final List<String> clear = argResults!.multiOption("clear");
    const List<String> valueOptions = <String>["name", "description", "importance", "duration-min", "duration-max", "start", "finish"];
    final List<String> given = valueOptions.where((String option) => argResults!.wasParsed(option)).toList();
    if (given.isEmpty && clear.isEmpty) throw thingOptionUsage("Pass at least one field to change, or --clear.");
    final List<String> both = given.where(clear.contains).toList();
    if (both.isNotEmpty) throw thingOptionUsage("Do not set and clear the same field: ${both.join(", ")}.");

    final Duration? durationMin = minutesOption(argResults!, "duration-min");
    final Duration? durationMax = minutesOption(argResults!, "duration-max");
    final double? importance = importanceOption(argResults!);
    final DateTime? start = dateOption(argResults!, "start");
    final DateTime? finish = dateOption(argResults!, "finish");

    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = context.now();

    // The defaults of a new Thing, from the core, so a cleared duration matches what the app gives a new Thing.
    final ThingFS defaults = ThingFS(groupId: thing.groupId);
    ThingFS edited = thing.copyWith(
      name: given.contains("name") ? trimmedOrNull(argResults!.option("name")) : thing.name,
      description: given.contains("description") ? trimmedOrNull(argResults!.option("description")) : thing.description,
      importance: importance,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: start ?? thing.startDate,
      finishDate: finish ?? thing.finishDate,
    );
    if (clear.contains("description")) edited = edited.copyWith(description: null);
    if (clear.contains("start")) edited = edited.copyWith(startDate: null);
    if (clear.contains("finish")) edited = edited.copyWith(finishDate: null);
    if (clear.contains("duration-min")) edited = edited.copyWith(durationMin: defaults.durationMin);
    if (clear.contains("duration-max")) edited = edited.copyWith(durationMax: defaults.durationMax);

    // The same checks as the app's Thing editor before a save.
    checkThingFields(edited);
    final ThingInvalidReason? invalid = edited.invalidReason(allThings: library.things);
    if (invalid != null) throw CliException(ErrorCode.invalidThing, invalidThingMessage(invalid));

    final Map<String, dynamic> fields = ThingMutations.edit(thing: thing, edited: edited, now: now);
    if (fields.isNotEmpty) await commitUpdates(<DocumentUpdate>[thingUpdate(thing, fields)]);

    final ThingState state = ThingState(
      withFields(thing, fields),
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    final List<String> changed = fields.keys.where((String key) => key != "updateDate" && key != "priority").toList();
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "changedFields": changed,
      },
      text: changed.isEmpty ? "Nothing changed: ${state.toLine()}" : "Changed ${changed.join(", ")}: ${state.toLine()}",
    );
  }
}
