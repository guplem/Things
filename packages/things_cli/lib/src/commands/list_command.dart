import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class ListCommand extends ThingsCommand {
  ListCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("group", valueHelp: "id or name", help: "Only the Things of this group. Adds to --groups.")
      ..addOption("groups", valueHelp: "a,b", help: "Only the Things of these groups (ids or names).")
      ..addOption("exclude-groups", valueHelp: "a,b", help: "Leave out the Things of these groups (ids or names).")
      ..addOption(
        "state",
        allowed: ThingStateFilter.values.map((ThingStateFilter filter) => filter.option),
        help: "Only the Things in this state. Without it, every Thing that is not deleted.",
      );
  }

  @override
  String get name => "list";

  @override
  String get description => "List your Things: tasks, habits, reminders, ideas, and things to enjoy some day, across all your groups.";

  @override
  Future<CommandOutput> execute() async {
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = zonedNow();
    final DateTime endAvailableTime = now.add(library.user.getRemainingSessionTime(date: now));
    // --group stays for older scripts and is never split: a group name can hold a comma.
    final String? groupOption = argResults!.option("group");
    final String? groupsOption = argResults!.option("groups");
    final String? excludedOption = argResults!.option("exclude-groups");
    final Set<String> groupIds = groupOption == null && groupsOption == null
        ? library.groups.map((GroupFS group) => group.id!).toSet()
        : <String>{
            if (groupOption != null) resolveGroup(groupOption, library).id!,
            if (groupsOption != null) ...resolveGroupList(groupsOption, library),
          };
    if (excludedOption != null) groupIds.removeAll(resolveGroupList(excludedOption, library));
    final String? stateOption = argResults!.option("state");
    final ThingStateFilter? filter = stateOption == null ? null : ThingStateFilter.fromOption(stateOption);

    final List<ThingState> states = library
        .sorted(library.things.where((ThingFS thing) => groupIds.contains(thing.groupId)))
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
