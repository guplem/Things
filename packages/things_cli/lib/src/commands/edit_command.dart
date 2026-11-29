import "dart:convert";

import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/dependency_options.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The fields that `--clear` can remove, as the app's editor can. The app cannot clear a duration.
const List<String> clearableFields = <String>["description", "start", "finish", "schedule"];

class EditCommand extends ThingsCommand {
  EditCommand(super.context, {required super.jsonMode}) {
    addThingFieldOptions(argParser, forEdit: true);
    argParser.addMultiOption("clear", allowed: clearableFields, help: "Remove these values (comma-separated), as the app's editor does.");
  }

  @override
  String get name => "edit";

  @override
  bool get needsTimeZone => true;

  @override
  String get description =>
      "Change a Thing: its name, description, importance, durations, dates, frequency, weekly schedule, dependencies or Needs. "
      "Only the given fields change.";

  @override
  String get invocation => "things edit <thing> [options]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final List<String> clear = argResults!.multiOption("clear");
    const List<String> valueOptions = <String>[
      "name",
      "description",
      "importance",
      "duration-min",
      "duration-max",
      "start",
      "finish",
      ...frequencyOptions,
    ];
    final List<String> given = valueOptions.where((String option) => argResults!.wasParsed(option)).toList();
    final List<String> dependsOn = argResults!.multiOption("depends-on");
    final List<String> removeDependency = argResults!.multiOption("remove-dependency");
    final List<String> addNeed = argResults!.multiOption("need");
    final List<String> removeNeed = argResults!.multiOption("remove-need");
    final List<String> dependsOnFully = argResults!.multiOption("depends-on-fully");
    final List<String> dependencyRule = argResults!.multiOption("dependency-rule");
    final List<String> schedule = argResults!.multiOption("schedule");
    final bool listChanges =
        dependsOn.isNotEmpty ||
        dependsOnFully.isNotEmpty ||
        dependencyRule.isNotEmpty ||
        removeDependency.isNotEmpty ||
        addNeed.isNotEmpty ||
        removeNeed.isNotEmpty;
    if (schedule.isNotEmpty) given.add("schedule");
    if (given.isEmpty && clear.isEmpty && !listChanges) throw thingOptionUsage("Pass at least one field to change, or --clear.");
    checkDependencyOptions(dependsOn: dependsOn, dependsOnFully: dependsOnFully, rules: dependencyRule);
    if (<String>[...dependsOn, ...dependsOnFully].any(removeDependency.contains) || addNeed.any(removeNeed.contains)) {
      throw thingOptionUsage("Do not add and remove the same dependency or Need in one command.");
    }
    final List<String> both = given.where(clear.contains).toList();
    if (both.isNotEmpty) throw thingOptionUsage("Do not set and clear the same field: ${both.join(", ")}.");

    final Duration? durationMin = minutesOption(argResults!, "duration-min");
    final Duration? durationMax = minutesOption(argResults!, "duration-max");
    final double? importance = importanceOption(argResults!);
    final DateTime? start = dateOption(argResults!, "start", zone);
    final DateTime? finish = dateOption(argResults!, "finish", zone);

    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = zonedNow();

    ThingFS edited = withFrequencyOptions(argResults!, thing).copyWith(
      // The app's editor stores the trimmed text, and "" for an emptied field (not null).
      name: given.contains("name") ? argResults!.option("name")!.trim() : thing.name,
      description: given.contains("description") ? argResults!.option("description")!.trim() : thing.description,
      importance: importance,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: start ?? thing.startDate,
      finishDate: finish ?? thing.finishDate,
      weeklySchedule: schedule.isEmpty ? thing.weeklySchedule : weeklyScheduleOf(schedule, thing.weeklySchedule, newId: context.newId),
    );
    if (clear.contains("description")) edited = edited.copyWith(description: "");
    if (clear.contains("start")) edited = edited.copyWith(startDate: null);
    if (clear.contains("finish")) edited = edited.copyWith(finishDate: null);
    if (clear.contains("schedule")) edited = edited.copyWith(weeklySchedule: null);

    if (listChanges) {
      edited = edited.copyWith(dependencies: dependenciesWithRemoved(edited, removeDependency));
      edited = edited.copyWith(dependencies: dependenciesWithRules(edited, dependencyRule));
      edited = edited.copyWith(dependencies: dependenciesWithAdded(edited, dependsOn, library));
      edited = edited.copyWith(
        dependencies: dependenciesWithAdded(edited, dependsOnFully, library, completionCriteria: FinishedStatus.fullyFinished),
        needs: needsWithChanges(groupOf(thing, library), edited.needs, add: addNeed, remove: removeNeed),
      );
    }

    // The same checks as the app's Thing editor before a save. The cycle check must see the new dependencies.
    checkThingFields(edited);
    checkThingValid(edited, <ThingFS>{...library.things.where((ThingFS t) => !(t.id == thing.id && t.groupId == thing.groupId)), edited});

    final Map<String, dynamic> fields = ThingMutations.edit(thing: thing, edited: edited, now: now);
    // The dependency, Need and schedule lists are rewritten from the loaded copy, so a change by someone else in between must fail the write.
    // The core also writes the whole frequency (four fields and finishDate) from the loaded copy when one part changes.
    final bool rewritesList = <String>["dependencies", "needs", "weeklySchedule", ...ThingMutations.frequencyKeys].any(fields.containsKey);
    if (fields.isNotEmpty) {
      await commitUpdates(<DocumentUpdate>[thingUpdate(thing, fields, updateTime: rewritesList ? library.updateTimeOf(thing) : null)]);
    }

    final ThingState state = ThingState(
      withFields(thing, fields),
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    // The core writes the whole frequency when one part of it changes, so compare each key to name only the changed ones.
    final Map<String, dynamic> before = thing.toMap();
    final List<String> changed = fields.keys
        .where((String key) => key != "updateDate" && key != "priority" && jsonEncode(before[key]) != jsonEncode(fields[key]))
        .toList();
    final List<String> warnings = changed.any(ThingMutations.frequencyKeys.contains) ? dependantWarnings(edited, library) : <String>[];
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "changedFields": changed,
        if (warnings.isNotEmpty) "warnings": warnings,
      },
      text: <String>[
        changed.isEmpty ? "Nothing changed: ${state.toLine()}" : "Changed ${changed.join(", ")}: ${state.toLine()}",
        for (final String warning in warnings) "Warning: $warning",
      ].join("\n"),
    );
  }
}
