import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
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

    // Same order and condition as ThingRepository.completed in the app (clear the active Thing, then record the completion),
    // in one atomic commit so that both writes happen or neither does.
    final bool clearActive = library.user.activeThing == thing.id;
    final Map<String, dynamic> fields = ThingMutations.complete(thing: thing, completionDate: now, now: now);
    await commitUpdates(<DocumentUpdate>[
      if (clearActive)
        userUpdate(library, UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: true, now: now)),
      // The completion dates are rewritten from the loaded copy, so a completion recorded in between must not be lost.
      thingUpdate(thing, fields, updateTime: library.updateTimeOf(thing)),
    ]);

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
