import "dart:convert";

import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class ShowCommand extends ThingsCommand {
  ShowCommand(super.context, {required super.jsonMode});

  @override
  String get name => "show";

  @override
  bool get needsTimeZone => true;

  @override
  String get description => "Show one Thing with its state and every stored field. Pass groupId/thingId, or a thingId that is unique.";

  @override
  String get invocation => "things show <thing>";

  @override
  Future<CommandOutput> execute() async {
    final String reference = singleArgument("Thing");
    final ThingsLibrary library = await loadLibrary();
    final ThingFS thing = resolveThing(reference, library);
    final DateTime now = zonedNow();
    final ThingState state = ThingState(
      thing,
      library: library,
      now: now,
      endAvailableTime: now.add(library.user.getRemainingSessionTime(date: now)),
    );
    // The stored form is what the app writes to Firestore, without the id and group id that live in the path.
    final Map<String, Object?> stored = thing.toMap()
      ..remove("id")
      ..remove("groupId");
    return CommandOutput(
      json: <String, Object?>{
        "thing": state.toJson(instanceUrl: session.credentials.instanceUrl),
        "stored": stored,
      },
      text: "${state.toLine()}\n${const JsonEncoder.withIndent("  ").convert(stored)}",
    );
  }
}
