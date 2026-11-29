import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class ActiveCommand extends ThingsCommand {
  ActiveCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("set", valueHelp: "thing", help: "Make this Thing your active Thing, like the app's Thing preview.")
      ..addFlag("clear", negatable: false, help: "Stop your active Thing without completing or rejecting it, like the app's hub.");
  }

  @override
  String get name => "active";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "Show your active Thing: the one that the app shows you to do now. --set and --clear change it.";

  @override
  Future<CommandOutput> execute() async {
    final String? setOption = argResults!.option("set");
    final bool clear = argResults!.flag("clear");
    if (setOption != null && clear) throw thingOptionUsage("Pass --set or --clear, not both.");
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = zonedNow();
    final ThingRef? reference = library.user.activeThingRef;
    ThingFS? thing = reference == null
        ? null
        : library.things.where((ThingFS t) => t.id == reference.thingId && t.groupId == reference.groupId).firstOrNull;
    if (setOption != null || clear) {
      final ThingFS? newThing = setOption == null ? null : resolveThing(setOption, library);
      if (newThing != null && newThing.deleted(date: now)) throw thingOptionUsage("${newThing.nameFormatted} is deleted. Restore it first.");
      // The same core call as the app's UserRepository.updateActiveThing(removeActiveThingIfEqualsGivenThing: false).
      final Map<String, dynamic> fields = UserMutations.setActiveThing(
        user: library.user,
        newThing: newThing,
        removeActiveThingIfEqualsGivenThing: false,
        now: now,
      );
      await commitUpdates(<DocumentUpdate>[
        userUpdate(library, fields),
      ], notFound: const CliException(ErrorCode.userNotFound, "Your settings no longer exist. Open the app and log in once; it creates them."));
      thing = newThing;
    }
    final ThingState? state = thing == null
        ? null
        : ThingState(
            thing,
            library: library,
            now: now,
            endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
          );
    return CommandOutput(
      json: <String, Object?>{
        "thing": state?.toJson(instanceUrl: session.credentials.instanceUrl),
        "activeSince": thing == null ? null : (setOption != null ? now : library.user.activeThingSetDate)?.toUtc().toIso8601String(),
      },
      text: state == null ? "No active Thing." : state.toLine(),
    );
  }
}
