import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/next_pick.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class NextCommand extends ThingsCommand {
  NextCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("minutes", help: "The time that you have from now, in minutes. Default: what is left of your session in the app.")
      ..addOption("groups", valueHelp: "a,b", help: "Consider only these groups (ids or names).")
      ..addOption("exclude-groups", valueHelp: "a,b", help: "Do not consider these groups (ids or names).")
      ..addFlag("set-active", negatable: false, help: "Also store the picked Thing as your active Thing, like the app does.")
      ..addFlag(
        "session-start",
        negatable: false,
        help: "This is the first pick of a new session: prefer a short Thing when your setting \"start with a short task\" is on, like the app.",
      );
  }

  @override
  String get name => "next";

  @override
  bool get needsTimeZone => true;

  @override
  String get description =>
      "Pick the best Thing to do now, with the same rules and your same settings as the app. The options apply to this call only.";

  @override
  Future<CommandOutput> execute() async {
    final Duration? minutesOption = _minutesOption();
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = zonedNow();
    final UserFS user = library.user;
    final Duration availableTime = minutesOption ?? user.getRemainingSessionTime(date: now);

    final String? groupsOption = argResults!.option("groups");
    final String? excludedOption = argResults!.option("exclude-groups");
    final Set<String> allowedGroups = groupsOption == null
        ? library.groups.map((GroupFS group) => group.id!).toSet()
        : resolveGroupList(groupsOption, library);
    if (excludedOption != null) allowedGroups.removeAll(resolveGroupList(excludedOption, library));

    final NextPick pick = NextPick.compute(
      library: library,
      now: now,
      availableTime: availableTime,
      allowedGroups: allowedGroups,
      sessionStart: argResults!.flag("session-start"),
    );
    final ThingFS? best = pick.thing;
    final String? reason = pick.reason;
    final DateTime? nextAvailableAt = pick.nextAvailableAt;

    final bool setActive = best != null && argResults!.flag("set-active");
    if (setActive) {
      await commitUpdates(<DocumentUpdate>[
        userUpdate(library, UserMutations.setActiveThing(user: user, newThing: best, removeActiveThingIfEqualsGivenThing: false, now: now)),
      ], notFound: const CliException(ErrorCode.userNotFound, "Your settings no longer exist. Open the app and log in once."));
    }

    final ThingState? state = best == null ? null : ThingState(best, library: library, now: now, endAvailableTime: now.add(availableTime));
    return CommandOutput(
      json: <String, Object?>{
        "thing": state?.toJson(instanceUrl: session.credentials.instanceUrl),
        "reason": reason,
        "availableMinutes": minutesOf(pick.availableTime),
        "nextAvailableAt": nextAvailableAt?.toUtc().toIso8601String(),
        "heldBackByUnmetNeeds": pick.heldBackByUnmetNeeds,
        "activeThingSet": setActive,
        ...timeZoneJson(zone, now),
      },
      text: switch (reason) {
        "noAvailableTime" => "Your session has no time left. Start a session in the app, or pass --minutes.",
        "nothingAvailable" =>
          (nextAvailableAt == null
                  ? "Nothing to do now."
                  : "Nothing to do now. The next Thing becomes available at ${zone.format(nextAvailableAt)}.") +
              _heldBackText(pick.heldBackByUnmetNeeds),
        _ => setActive ? "${state!.toLine()}\nIt is now your active Thing." : state!.toLine(),
      },
    );
  }

  static String _heldBackText(int count) => count == 0
      ? ""
      : " ${count == 1 ? "1 Thing waits" : "$count Things wait"} for a Need that you marked as unmet. Mark it as met in the app to make it available.";

  Duration? _minutesOption() {
    final String? raw = argResults!.option("minutes");
    if (raw == null) return null;
    final int? minutes = int.tryParse(raw);
    if (minutes == null || minutes <= 0) {
      throw const CliException(ErrorCode.usage, "--minutes must be a whole number above 0.", exitCode: 64);
    }
    return Duration(minutes: minutes);
  }
}
