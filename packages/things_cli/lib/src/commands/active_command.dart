import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class ActiveCommand extends ThingsCommand {
  ActiveCommand(super.context, {required super.jsonMode});

  @override
  String get name => "active";

  @override
  String get description => "Show your active Thing: the one that the app shows you to do now.";

  @override
  Future<CommandOutput> execute() async {
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = context.now();
    final ThingRef? reference = library.user.activeThingRef;
    final ThingFS? thing = reference == null
        ? null
        : library.things.where((ThingFS t) => t.id == reference.thingId && t.groupId == reference.groupId).firstOrNull;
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
        "activeSince": thing == null ? null : library.user.activeThingSetDate?.toUtc().toIso8601String(),
      },
      text: state == null ? "No active Thing." : state.toLine(),
    );
  }
}
