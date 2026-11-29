import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/cli_runner.dart";
import "package:things_cli/src/commands/move_command.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The commands that undo a completion or a deletion, like the app's Thing page.
abstract class ThingLifecycleCommand extends ThingsCommand {
  ThingLifecycleCommand(super.context, {required super.jsonMode});

  ThingState stateOf(ThingFS thing, ThingsLibrary library, DateTime now) => ThingState(
    thing,
    library: library,
    now: now,
    endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
  );
}

class UncompleteCommand extends ThingLifecycleCommand {
  UncompleteCommand(super.context, {required super.jsonMode}) {
    argParser.addOption(
      "at",
      valueHelp: "date",
      help: "The completion to remove, as `completionDates` of the Thing lists it. Default: the last completion.",
    );
  }

  @override
  String get name => "uncomplete";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "Remove one completion of a Thing, like the app's completion calendar. Without --at, it removes the last one.";

  @override
  String get invocation => "things uncomplete <thing> [--at <date>]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final DateTime? at = dateOption(argResults!, "at", zone);
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = zonedNow();

    // The stored dates are UTC; compare moments, so a date given in another time zone still matches.
    final DateTime? removed = at == null
        // The latest by date, not the last stored: an old document may hold an unsorted list.
        ? thing.lastCompletionDate
        : thing.completionDates.where((DateTime date) => date.isAtSameMomentAs(at)).firstOrNull;
    if (removed == null) {
      throw CliException(
        ErrorCode.completionNotFound,
        at == null
            ? "${thing.nameFormatted} has no completion to remove."
            : "${thing.nameFormatted} has no completion at ${zone.format(at)}. `things show` lists its completionDates.",
      );
    }
    final Map<String, dynamic> fields = ThingMutations.removeCompletion(thing: thing, completionDate: removed, now: now);
    // The completion dates are rewritten from the loaded copy, so a completion recorded in between must not be lost.
    await commitUpdates(<DocumentUpdate>[thingUpdate(thing, fields, updateTime: library.updateTimeOf(thing))]);

    final ThingState state = stateOf(withFields(thing, fields), library, now);
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "removedCompletion": removed.toUtc().toIso8601String(),
      },
      text: "Removed the completion of ${zone.format(removed)}: ${state.toLine()}",
    );
  }
}

class RestoreCommand extends ThingLifecycleCommand {
  RestoreCommand(super.context, {required super.jsonMode});

  @override
  String get name => "restore";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "Restore a deleted Thing, like the app's restore button. `things list --state deleted` lists deleted Things.";

  @override
  String get invocation => "things restore <thing>";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = zonedNow();

    final bool restore = thing.deletionDate != null;
    // Same as the app's ThingRepository.deleteSoftSwitch(forceDeleted: false). The dependencies on it were kept, so they come back too.
    final Map<String, dynamic> fields = restore ? ThingMutations.softDeleteSwitch(thing: thing, forceDeleted: false, now: now) : <String, dynamic>{};
    if (restore) await commitUpdates(<DocumentUpdate>[thingUpdate(thing, fields)]);

    final ThingState state = stateOf(withFields(thing, fields), library, now);
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "restored": restore,
      },
      text: "${restore ? "Restored" : "Not deleted, nothing changed"}: ${state.toLine()}",
    );
  }
}

class PurgeCommand extends ThingLifecycleCommand {
  PurgeCommand(super.context, {required super.jsonMode}) {
    argParser.addFlag("yes", negatable: false, help: "Confirm the change. An assistant asks the person before it passes this flag.");
  }

  @override
  String get name => "purge";

  @override
  String get description =>
      "Delete a deleted Thing for good, like the app's delete button on a deleted Thing. The Things that depend on it lose that dependency.";

  @override
  String get invocation => "things purge <thing> --yes";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    // Purge compares moments only (is it deleted?), so it needs no zone.
    final DateTime now = context.now();
    // The app offers the permanent delete only on a deleted Thing, so a Thing in use always goes to the bin first.
    if (!thing.deleted(date: now)) {
      throw CliException(
        ErrorCode.thingNotDeleted,
        "${thing.nameFormatted} is not deleted. Delete it first with `things reject ${thing.groupId}/${thing.id} --delete`.",
      );
    }
    final List<ThingFS> dependants = library.sorted(
      library.things.where((ThingFS t) => t.dependencies.any((Dependency d) => d.thingId == thing.id && d.groupId == thing.groupId)),
    );
    if (dependants.length + 1 > maxCommitWrites) {
      throw const CliException(ErrorCode.tooManyWrites, "Too many Things depend on this Thing for one atomic write. Delete it in the app.");
    }
    if (!argResults!.flag("yes")) {
      throw CliException(
        ErrorCode.confirmationRequired,
        "This command erases ${thing.nameFormatted} (${thing.groupId}/${thing.id}) for good: nobody can restore it. "
        "${dependants.length} Thing${dependants.length == 1 ? "" : "s"} that depend on it lose that dependency. "
        "Show this to the person and ask first. Run it again with --yes only if they agree.",
        exitCode: usageExitCode,
      );
    }

    // Like the app's ThingRepository.deleteHard: remove the dependencies on it from its dependants, then erase it.
    // The CLI sends only each dependant's dependency list, under a precondition, instead of the app's whole document.
    await commitUpdates(<DocumentWrite>[
      for (final ThingFS dependant in dependants)
        thingUpdate(
          dependant,
          ThingMutations.dependenciesChange(
            dependencies: ThingMutations.withoutDependencyOn(thing: dependant, reference: thing.asRef()),
            now: now,
          ),
          updateTime: library.updateTimeOf(dependant),
        ),
      DocumentDelete(path: "groups/${thing.groupId}/things/${thing.id}", updateTime: library.updateTimeOf(thing)),
    ]);

    return CommandOutput(
      json: <String, Object?>{"purged": "${thing.groupId}/${thing.id}", "updatedDependants": dependants.length},
      text: "Erased ${thing.nameFormatted} (${thing.groupId}/${thing.id}). ${dependants.length} dependant(s) updated.",
    );
  }
}
