import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class RejectCommand extends ThingsCommand {
  RejectCommand(super.context, {required super.jsonMode}) {
    argParser.addFlag(
      "delete",
      negatable: false,
      help: "Delete the Thing instead of rejecting it, like the delete choice of the app's rejection page. The app can restore it.",
    );
  }

  @override
  String get name => "reject";

  @override
  String get description =>
      "Say \"not now\" to a Thing, like the Reject button of the app. The app does not pick it again for 15 minutes. "
      "If it is your active Thing, it stops being active.";

  @override
  String get invocation => "things reject <thing> [--delete]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = context.now();
    final bool delete = argResults!.flag("delete");
    final bool clearActive = library.user.activeThing == thing.id;

    // Each choice writes in the app's order, in one atomic commit so that both writes happen or neither does.
    final Map<String, dynamic> fields;
    final List<DocumentUpdate> updates;
    if (delete) {
      // Same as ThingRepository.deleteSoftSwitch(forceDeleted: true): clear the active Thing first, then delete.
      fields = ThingMutations.softDeleteSwitch(thing: thing, forceDeleted: true, now: now);
      updates = <DocumentUpdate>[
        if (clearActive)
          userUpdate(library, UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: true, now: now)),
        thingUpdate(thing, fields),
      ];
    } else {
      // Same as the rejection page's _rejectThing: record the rejection first, then clear the active Thing.
      fields = ThingMutations.reject(now: now);
      updates = <DocumentUpdate>[
        thingUpdate(thing, fields),
        if (clearActive)
          userUpdate(library, UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: false, now: now)),
      ];
    }
    await commitUpdates(updates);

    final ThingState state = ThingState(
      withFields(thing, fields),
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "deleted": delete,
        "clearedActiveThing": clearActive,
      },
      text: "${delete ? "Deleted" : "Rejected"}: ${state.toLine()}",
    );
  }
}
