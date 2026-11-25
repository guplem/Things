import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

class NextCommand extends ThingsCommand {
  NextCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("minutes", help: "The time that you have from now, in minutes. Default: what is left of your session in the app.")
      ..addOption("groups", valueHelp: "a,b", help: "Consider only these groups (ids or names).")
      ..addOption("exclude-groups", valueHelp: "a,b", help: "Do not consider these groups (ids or names).")
      ..addFlag("set-active", negatable: false, help: "Also store the picked Thing as your active Thing, like the app does.");
  }

  @override
  String get name => "next";

  @override
  String get description =>
      "Pick the best Thing to do now, with the same rules and your same settings as the app. The options apply to this call only.";

  @override
  Future<CommandOutput> execute() async {
    final Duration? minutesOption = _minutesOption();
    final ThingsLibrary library = await loadLibrary();
    final DateTime now = context.now();
    final UserFS user = library.user;
    final Duration availableTime = minutesOption ?? user.getRemainingSessionTime(date: now);

    final String? groupsOption = argResults!.option("groups");
    final String? excludedOption = argResults!.option("exclude-groups");
    final Set<String> allowedGroups = groupsOption == null
        ? library.groups.map((GroupFS group) => group.id!).toSet()
        : resolveGroupList(groupsOption, library);
    if (excludedOption != null) allowedGroups.removeAll(resolveGroupList(excludedOption, library));

    String? reason;
    ThingFS? best;
    DateTime? nextAvailableAt;
    if (availableTime <= Duration.zero) {
      // The app opens its session start flow here instead of picking a Thing.
      reason = "noAvailableTime";
    } else {
      best = Prioritization.getBest(
        allThings: library.things,
        avoidSelecting: library.things.where((ThingFS thing) => !allowedGroups.contains(thing.groupId)).toSet(),
        date: now,
        availableTime: availableTime,
        avoidedGroups: user.avoidedGroups,
        groupAvoidanceType: user.groupAvoidanceType,
        // The app's PrioritizationAlgorithm.updateActiveThing passes no unmet Needs, so they do not block a Thing there either.
        unmetNeeds: null,
        minimumImportance: user.minimumImportanceRequired,
        validNeedIdsByGroup: Prioritization.validNeedIdsByGroup(library.groups),
      );
      if (best == null) {
        reason = "nothingAvailable";
        nextAvailableAt = Prioritization.nextAvailabilityDate(
          things: library.things.where((ThingFS thing) => allowedGroups.contains(thing.groupId) && !thing.deleted(date: now)).toSet(),
          after: now,
        );
      }
    }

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
        "availableMinutes": minutesOf(availableTime < Duration.zero ? Duration.zero : availableTime),
        "nextAvailableAt": nextAvailableAt?.toUtc().toIso8601String(),
        "activeThingSet": setActive,
      },
      text: switch (reason) {
        "noAvailableTime" => "Your session has no time left. Start a session in the app, or pass --minutes.",
        "nothingAvailable" =>
          nextAvailableAt == null
              ? "Nothing to do now."
              : "Nothing to do now. The next Thing becomes available at ${nextAvailableAt.toLocal().toIso8601String()}.",
        _ => setActive ? "${state!.toLine()}\nIt is now your active Thing." : state!.toLine(),
      },
    );
  }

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
