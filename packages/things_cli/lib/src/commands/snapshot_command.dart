import "dart:convert";

import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/next_pick.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The version of the snapshot format. Raise it only for a change that can break a reader (a removed or renamed field).
/// The package README documents the format.
const int snapshotFormatVersion = 1;

class SnapshotCommand extends ThingsCommand {
  SnapshotCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption(
        "out",
        valueHelp: "file",
        help: "The JSON file to write. Required. The CLI replaces it atomically. With -, it prints the document on stdout and writes no file.",
      )
      ..addOption("limit", defaultsTo: "50", help: "The most Things ready to do to include.");
  }

  @override
  String get name => "snapshot";

  @override
  bool get needsTimeZone => true;

  @override
  String get description =>
      "Write one JSON file for a read-only dashboard: your active Thing, the Thing that `next` would pick, your groups, and your Things ready to do.";

  @override
  Future<CommandOutput> execute() async {
    final String? out = argResults!.option("out");
    if (out == null || out.isEmpty) throw const CliException(ErrorCode.usage, "Pass --out with the file to write.", exitCode: 64);
    final int? limit = int.tryParse(argResults!.option("limit")!);
    if (limit == null || limit < 0) throw const CliException(ErrorCode.usage, "--limit must be a whole number, 0 or more.", exitCode: 64);

    final ThingsLibrary library = await loadLibrary();
    final DateTime now = zonedNow();
    final String? instanceUrl = session.credentials.instanceUrl;
    final Duration sessionTime = library.user.getRemainingSessionTime(date: now);
    final DateTime endAvailableTime = now.add(sessionTime);
    ThingState stateOf(ThingFS thing) => ThingState(thing, library: library, now: now, endAvailableTime: endAvailableTime);

    final List<ThingState> ready = library
        .sorted(library.things)
        .map(stateOf)
        .where((ThingState state) => state.matches(ThingStateFilter.ready))
        .toList();
    final NextPick next = NextPick.compute(
      library: library,
      now: now,
      availableTime: sessionTime,
      allowedGroups: library.groups.map((GroupFS group) => group.id!).toSet(),
    );
    final ThingRef? activeReference = library.user.activeThingRef;
    final ThingFS? active = activeReference == null
        ? null
        : library.things.where((ThingFS t) => t.id == activeReference.thingId && t.groupId == activeReference.groupId).firstOrNull;

    final Map<String, Object?> snapshot = <String, Object?>{
      "version": snapshotFormatVersion,
      "generatedAt": now.toUtc().toIso8601String(),
      ...timeZoneJson(zone, now),
      "instanceUrl": instanceUrl,
      "availableMinutes": minutesOf(next.availableTime),
      "activeThing": active == null ? null : stateOf(active).toJson(instanceUrl: instanceUrl),
      "activeThingSince": active == null ? null : library.user.activeThingSetDate?.toUtc().toIso8601String(),
      "nextThing": next.thing == null ? null : stateOf(next.thing!).toJson(instanceUrl: instanceUrl),
      "nextThingReason": next.reason,
      "nextAvailableAt": next.nextAvailableAt?.toUtc().toIso8601String(),
      "groups": <Object?>[
        for (final GroupFS group in library.groups)
          <String, Object?>{
            "id": group.id,
            "name": group.name,
            "url": groupUrl(instanceUrl, group.id!),
            "readyThingCount": ready.where((ThingState state) => state.thing.groupId == group.id).length,
          },
      ],
      "readyThingCount": ready.length,
      "readyThingsTruncated": ready.length > limit,
      "readyThings": ready.take(limit).map((ThingState state) => state.toJson(instanceUrl: instanceUrl)).toList(),
    };
    final String document = const JsonEncoder.withIndent("  ").convert(snapshot);
    // A reader that runs the CLI itself (for example a live dashboard) takes the document from stdout, so nothing else goes there.
    if (out == "-") return CommandOutput(json: snapshot, text: document, raw: document);
    context.fileSystem.writePublicString(out, document);

    final int written = ready.length < limit ? ready.length : limit;
    return CommandOutput(
      json: <String, Object?>{"path": out, "version": snapshotFormatVersion, "readyThingCount": ready.length, "readyThingsWritten": written},
      text: "Wrote $out with $written of ${ready.length} Things ready to do.",
    );
  }
}
