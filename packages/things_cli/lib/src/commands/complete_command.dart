import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class CompleteCommand extends ThingsCommand {
  CompleteCommand(super.context, {required super.jsonMode});

  @override
  String get name => "complete";

  @override
  String get description => "Mark a Thing as done now, like the Done button of the app. If it is your active Thing, it stops being active.";

  @override
  String get invocation => "things complete <thing>";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = context.now();

    // Same order and condition as ThingRepository.completed in the app: clear the active Thing first, then record the completion.
    final bool clearActive = library.user.activeThing == thing.id;
    if (clearActive) {
      await updateUser(UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: true, now: now));
    }
    final Map<String, dynamic> fields = ThingMutations.complete(thing: thing, completionDate: now, now: now);
    await updateThing(thing, fields);

    final ThingState state = ThingState(
      withFields(thing, fields),
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "clearedActiveThing": clearActive,
      },
      text: "Completed: ${state.toLine()}",
    );
  }
}
