import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class ListCommand extends ThingsCommand {
  ListCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("group", valueHelp: "id or name", help: "Only the Things of this group.")
      ..addOption(
        "state",
        allowed: ThingStateFilter.values.map((ThingStateFilter filter) => filter.option),
        help: "Only the Things in this state. Without it, every Thing that is not deleted.",
      );
  }

  @override
  String get name => "list";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "List your Things: tasks, habits, reminders, ideas, and things to enjoy some day, across all your groups.";

  @override
  Future<CommandOutput> execute() async {
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = zonedNow();
    final DateTime endAvailableTime = now.add(library.user.getRemainingSessionTime(date: now));
    final String? groupOption = argResults!.option("group");
    final String? groupId = groupOption == null ? null : resolveGroup(groupOption, library).id;
    final String? stateOption = argResults!.option("state");
    final ThingStateFilter? filter = stateOption == null ? null : ThingStateFilter.fromOption(stateOption);

    final List<ThingState> states = library
        .sorted(library.things.where((ThingFS thing) => groupId == null || thing.groupId == groupId))
        .map((ThingFS thing) => ThingState(thing, library: library, now: now, endAvailableTime: endAvailableTime))
        .where((ThingState state) => state.matches(filter))
        .toList();
    final String? instanceUrl = session.credentials.instanceUrl;
    return CommandOutput(
      json: <String, Object?>{"things": states.map((ThingState state) => state.toJson(instanceUrl: instanceUrl)).toList()},
      text: states.isEmpty ? "No Things match." : states.map((ThingState state) => state.toLine()).join("\n"),
    );
  }
}
