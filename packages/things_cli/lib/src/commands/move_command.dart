import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The most writes that one Firestore commit accepts.
const int maxCommitWrites = 500;

class MoveCommand extends ThingsCommand {
  MoveCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("to", valueHelp: "id or name", help: "The group to move the Thing to. Required.");
  }

  @override
  String get name => "move";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "Move a Thing to another of your groups, like the app's move. The Thing gets a new id.";

  @override
  String get invocation => "things move <thing> --to <group>";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final String? to = argResults!.option("to");
    if (to == null) throw const CliException(ErrorCode.usage, "Pass --to with the target group.", exitCode: 64);

    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    // The move deletes the original, so a typo must never pick another group.
    final GroupFS target = resolveGroup(to, library, exactOnly: true);
    if (target.id == thing.groupId) throw const CliException(ErrorCode.usage, "The Thing is already in that group.", exitCode: 64);
    final GroupFS source = library.groups.firstWhere((GroupFS group) => group.id == thing.groupId);
    final DateTime now = zonedNow();

    // The same steps as the app's ThingRepository.moveToGroup, but in one atomic commit, so a failure moves nothing.
    final NeedReconciliation needs = ThingMutations.reconcileNeeds(thingNeeds: thing.needs, sourceGroup: source, targetGroup: target);
    final String newId = context.newDocumentId();
    final ThingRef oldReference = thing.asRef();
    final ThingRef newReference = ThingRef(thingId: newId, groupId: target.id!);
    // The app creates a copy (new creationId, same updateDate); then, when the Thing has dependencies, it rewrites them
    // with the new id as dependantThingId, which also sets updateDate.
    final ThingFS moved = thing.copyWith(
      id: newId,
      groupId: target.id,
      creationId: context.newId(),
      needs: needs.needIds,
      dependencies: thing.dependencies.map((Dependency dependency) => dependency.copyWith(dependantThingId: newId)).toSet(),
      updateDate: thing.dependencies.isEmpty ? thing.updateDate : now,
    );
    final bool moveActive = library.user.activeThing == thing.id;

    final List<DocumentWrite> writes = <DocumentWrite>[
      if (needs.needsToAdd.isNotEmpty)
        DocumentUpdate(
          path: "groups/${target.id}",
          data: <String, Object?>{
            "needs": target.copyWith(needs: <NeedDefinition>{...target.needs, ...needs.needsToAdd}).toMap()["needs"],
          },
          updateMask: const <String>["needs"],
          // The Needs are rewritten from the loaded copy, so a change to the group in between must fail, not be lost.
          updateTime: library.updateTimes["groups/${target.id}"],
        ),
      DocumentCreate(
        path: "groups/${target.id}/things/$newId",
        data: moved.toMap()
          ..remove("id")
          ..remove("groupId"),
      ),
      for (final ThingFS dependant in ThingMutations.dependantsPointedTo(
        oldReference: oldReference,
        newReference: newReference,
        allThings: library.things,
        now: now,
      ))
        // The dependencies are rewritten from the loaded copy, so a change to the dependant in between must fail, not be lost.
        thingUpdate(dependant, <String, dynamic>{
          "dependencies": dependant.toMap()["dependencies"],
          "updateDate": dependant.toMap()["updateDate"],
        }, updateTime: library.updateTimeOf(dependant)),
      if (moveActive)
        userUpdate(library, UserMutations.setActiveThing(user: library.user, newThing: moved, removeActiveThingIfEqualsGivenThing: false, now: now)),
      // The dependants already point to the new place, so the app's clean-up of a hard delete has nothing left to change.
      // The new copy is made from the loaded Thing, so an edit of the original in between must fail the move.
      DocumentDelete(path: "groups/${thing.groupId}/things/${thing.id}", updateTime: library.updateTimeOf(thing)),
    ];
    if (writes.length > maxCommitWrites) {
      throw CliException(
        ErrorCode.tooManyWrites,
        "This move needs ${writes.length} writes, but one Firestore commit allows at most $maxCommitWrites. Nothing was written. Use the app to move it.",
      );
    }
    try {
      await commitUpdates(
        writes,
        notFound: const CliException(
          ErrorCode.notFound,
          "A document that this move changes no longer exists (the Thing, a Thing that depends on it, the group, or your settings). "
          "Nothing was written. Run `things list` and try again.",
        ),
      );
    } on CliException catch (e) {
      if (e.code != ErrorCode.alreadyExists) rethrow;
      throw const CliException(ErrorCode.alreadyExists, "The new id of the Thing is already taken. Nothing was written. Run the command again.");
    }

    final ThingState state = ThingState(
      moved,
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "previous": "${thing.groupId}/${thing.id}",
        "activeThingMoved": moveActive,
        "needsAddedToGroup": needs.needsToAdd.map((NeedDefinition need) => need.name).toList(),
      },
      text: "Moved to ${target.name ?? target.id}: ${state.toLine()}",
    );
  }
}
