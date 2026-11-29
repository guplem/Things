import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/dependency_options.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The fields that `--clear` can remove, as the app's editor can. The app cannot clear a duration.
const List<String> clearableFields = <String>["description", "start", "finish"];

class EditCommand extends ThingsCommand {
  EditCommand(super.context, {required super.jsonMode}) {
    addThingFieldOptions(argParser, forEdit: true);
    argParser.addMultiOption("clear", allowed: clearableFields, help: "Remove these values (comma-separated), as the app's editor does.");
  }

  @override
  String get name => "edit";

  @override
  String get description =>
      "Change a Thing: its name, description, importance, durations, start and finish dates, dependencies or Needs. Only the given fields change.";

  @override
  String get invocation => "things edit <thing> [options]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final List<String> clear = argResults!.multiOption("clear");
    const List<String> valueOptions = <String>["name", "description", "importance", "duration-min", "duration-max", "start", "finish"];
    final List<String> given = valueOptions.where((String option) => argResults!.wasParsed(option)).toList();
    final List<String> dependsOn = argResults!.multiOption("depends-on");
    final List<String> removeDependency = argResults!.multiOption("remove-dependency");
    final List<String> addNeed = argResults!.multiOption("need");
    final List<String> removeNeed = argResults!.multiOption("remove-need");
    final bool listChanges = dependsOn.isNotEmpty || removeDependency.isNotEmpty || addNeed.isNotEmpty || removeNeed.isNotEmpty;
    if (given.isEmpty && clear.isEmpty && !listChanges) throw thingOptionUsage("Pass at least one field to change, or --clear.");
    if (dependsOn.any(removeDependency.contains) || addNeed.any(removeNeed.contains)) {
      throw thingOptionUsage("Do not add and remove the same dependency or Need in one command.");
    }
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

    ThingFS edited = thing.copyWith(
      // The app's editor stores the trimmed text, and "" for an emptied field (not null).
      name: given.contains("name") ? argResults!.option("name")!.trim() : thing.name,
      description: given.contains("description") ? argResults!.option("description")!.trim() : thing.description,
      importance: importance,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: start ?? thing.startDate,
      finishDate: finish ?? thing.finishDate,
    );
    if (clear.contains("description")) edited = edited.copyWith(description: "");
    if (clear.contains("start")) edited = edited.copyWith(startDate: null);
    if (clear.contains("finish")) edited = edited.copyWith(finishDate: null);

    if (listChanges) {
      final ThingFS withRemoved = edited.copyWith(dependencies: dependenciesWithRemoved(edited, removeDependency));
      edited = withRemoved.copyWith(
        dependencies: dependenciesWithAdded(withRemoved, dependsOn, library),
        needs: needsWithChanges(groupOf(thing, library), edited.needs, add: addNeed, remove: removeNeed),
      );
    }

    // The same checks as the app's Thing editor before a save. The cycle check must see the new dependencies.
    checkThingFields(edited);
    checkThingValid(edited, <ThingFS>{...library.things.where((ThingFS t) => !(t.id == thing.id && t.groupId == thing.groupId)), edited});

    final Map<String, dynamic> fields = ThingMutations.edit(thing: thing, edited: edited, now: now);
    // The dependency and Need lists are rewritten from the loaded copy, so a change by someone else in between must fail the write.
    final bool rewritesList = fields.containsKey("dependencies") || fields.containsKey("needs");
    if (fields.isNotEmpty) {
      await commitUpdates(<DocumentUpdate>[thingUpdate(thing, fields, updateTime: rewritesList ? library.updateTimeOf(thing) : null)]);
    }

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
