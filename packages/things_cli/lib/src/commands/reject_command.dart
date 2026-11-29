import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class RejectCommand extends ThingsCommand {
  RejectCommand(super.context, {required super.jsonMode}) {
    argParser.addFlag(
      "delete",
      negatable: false,
      help: "Delete the Thing instead of rejecting it, like the delete choice of the app's rejection page. `things restore` restores it.",
    );
    addRejectionReasonOptions(argParser);
  }

  @override
  String get name => "reject";

  @override
  bool get needsTimeZone => true;

  @override
  String get description =>
      "Say \"not now\" to a Thing, like the Reject button of the app. The app does not pick it again for 15 minutes. "
      "If it is your active Thing, it stops being active. The options change the Thing first, like the reasons of the app's rejection page.";

  @override
  String get invocation => "things reject <thing> [--delete | reason options]";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = zonedNow();
    final bool delete = argResults!.flag("delete");
    final bool clearActive = library.user.activeThing == thing.id;
    final ThingFS edited = rejectionEdited(argResults!, thing, library, newId: context.newId, zone: zone);
    final bool changesThing = !identical(edited, thing);
    if (delete && changesThing) throw thingOptionUsage("Pass --delete alone: a deleted Thing keeps no other change, like in the app.");

    // Each choice writes in the app's order, in one atomic commit so that both writes happen or neither does.
    final Map<String, dynamic> fields;
    final List<DocumentUpdate> updates;
    Map<String, dynamic> changed = <String, dynamic>{};
    if (delete) {
      // Same as ThingRepository.deleteSoftSwitch(forceDeleted: true): clear the active Thing first, then delete.
      fields = ThingMutations.softDeleteSwitch(thing: thing, forceDeleted: true, now: now);
      updates = <DocumentUpdate>[
        if (clearActive)
          userUpdate(library, UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: true, now: now)),
        thingUpdate(thing, fields),
      ];
    } else {
      // Same as the rejection page: save the changes of the reasons (to the Thing and to your settings), then _rejectThing
      // records the rejection and clears the active Thing. The CLI merges them into one write per document.
      changed = ThingMutations.edit(thing: thing, edited: edited, now: now);
      // The "too often" reason: like the rejection page, a repeating frequency means the Thing was done now, unless it already is.
      final bool recordsCompletion =
          frequencyOptions.any(argResults!.wasParsed) &&
          ThingMutations.rejectionFrequencyMeansDone(FrequencyData.fromThing(edited)) &&
          !thing.temporallyOrFullyFinished(date: now);
      fields = <String, dynamic>{
        ...changed,
        if (recordsCompletion) ...ThingMutations.complete(thing: thing, completionDate: now, now: now),
        ...ThingMutations.reject(now: now),
      };
      final Map<String, dynamic> userFields = <String, dynamic>{
        ...UserMutations.rejectionChanges(user: library.user, thing: thing, edited: edited, now: now),
        if (clearActive) ...UserMutations.setActiveThing(user: library.user, newThing: null, removeActiveThingIfEqualsGivenThing: false, now: now),
      };
      // A list rewritten from the loaded copy (dependencies, Needs, schedule, the whole frequency, unmet Needs) must not overwrite a change made in between.
      final bool rewritesThingList = <String>[
        "dependencies",
        "needs",
        "weeklySchedule",
        "completionDates",
        ...ThingMutations.frequencyKeys,
      ].any(fields.containsKey);
      updates = <DocumentUpdate>[
        thingUpdate(thing, fields, updateTime: rewritesThingList ? library.updateTimeOf(thing) : null),
        if (userFields.isNotEmpty) userUpdate(library, userFields, precondition: userFields.containsKey("unmetGroupNeeds")),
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
        if (!delete) "changedFields": changed.keys.where((String key) => key != "updateDate" && key != "priority").toList(),
        "clearedActiveThing": clearActive,
      },
      text: "${delete ? "Deleted" : "Rejected"}: ${state.toLine()}",
    );
  }
}
