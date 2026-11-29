import "dart:convert";

import "package:args/args.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/dependency_options.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/time/run_zone.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_options.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The `--avoidance` values, in the order of the app's group preference.
const Map<String, GroupAvoidanceType> avoidanceTypes = <String, GroupAvoidanceType>{
  "deprioritize": GroupAvoidanceType.deprioritize,
  "avoid": GroupAvoidanceType.avoid,
  "completely-avoid": GroupAvoidanceType.completelyAvoid,
};

class SettingsCommand extends ThingsCommand {
  SettingsCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption(
        "session",
        valueHelp: "minutes",
        help: "Start a session of this many minutes now, like the app's session length. 0 ends the session.",
      )
      ..addMultiOption("avoid-group", valueHelp: "id or name", splitCommas: false, help: "Avoid this group. Repeat it for more.")
      ..addMultiOption("prefer-group", valueHelp: "id or name", splitCommas: false, help: "Stop avoiding this group. Repeat it for more.")
      ..addOption(
        "avoidance",
        allowed: avoidanceTypes.keys,
        help: "How the pick treats avoided groups: deprioritize (a little less), avoid (only when nothing else), completely-avoid (never).",
      )
      ..addOption("group", valueHelp: "id or name", help: "The group of --unmet-need and --met-need.")
      ..addMultiOption("unmet-need", valueHelp: "id or name", splitCommas: false, help: "Mark this Need of --group as unmet now. Repeat it for more.")
      ..addMultiOption("met-need", valueHelp: "id or name", splitCommas: false, help: "Mark this Need of --group as met again. Repeat it for more.")
      ..addFlag("clear-unmet-needs", negatable: false, help: "Mark every Need of every group as met, like the start of a session in the app.")
      ..addOption(
        "minimum-importance",
        allowed: ImportanceLevel.values.map((ImportanceLevel level) => level.name),
        help: "The pick proposes only Things of this importance or more.",
      )
      ..addFlag("start-with-short-task", defaultsTo: null, help: "Start each session with a short Thing (the app's setting).");
  }

  @override
  String get name => "settings";

  @override
  String get description =>
      "Show or change the settings that the pick of the next Thing reads: the session, avoided groups, unmet Needs and minimum importance.";

  @override
  Future<CommandOutput> execute() async {
    final ArgResults results = argResults!;
    final String? sessionOption = results.option("session");
    final List<String> avoid = results.multiOption("avoid-group");
    final List<String> prefer = results.multiOption("prefer-group");
    final String? groupOption = results.option("group");
    final List<String> unmet = results.multiOption("unmet-need");
    final List<String> met = results.multiOption("met-need");
    final bool clearUnmet = results.flag("clear-unmet-needs");
    const List<String> changeOptions = <String>[
      "session",
      "avoid-group",
      "prefer-group",
      "avoidance",
      "group",
      "unmet-need",
      "met-need",
      "clear-unmet-needs",
      "minimum-importance",
      "start-with-short-task",
    ];
    final bool changeAsked = changeOptions.any(results.wasParsed);
    if ((unmet.isNotEmpty || met.isNotEmpty) != (groupOption != null)) {
      throw thingOptionUsage("Pass --group together with --unmet-need or --met-need, and only with them.");
    }
    if (clearUnmet && (unmet.isNotEmpty || met.isNotEmpty)) {
      throw thingOptionUsage("Do not combine --clear-unmet-needs with --unmet-need or --met-need.");
    }
    if (avoid.any(prefer.contains) || unmet.any(met.contains)) throw thingOptionUsage("Do not add and remove the same group or Need in one command.");
    Duration? session;
    if (sessionOption != null) {
      final int? minutes = int.tryParse(sessionOption);
      if (minutes == null || minutes < 0) throw thingOptionUsage("--session must be a whole number of minutes, 0 or more.");
      session = Duration(minutes: minutes);
    }

    final ThingsLibrary library = await loadLibrary();
    final UserFS user = library.user;
    final DateTime now = zonedNow();
    final Map<String, dynamic> fields = <String, dynamic>{};
    final Map<String, dynamic> before = user.toMap();
    void addIfChanged(Map<String, dynamic> change) {
      if (change.entries.any((MapEntry<String, dynamic> entry) => jsonEncode(before[entry.key]) != jsonEncode(entry.value))) fields.addAll(change);
    }

    // A new session always starts now, even with the same length, like the app's session length.
    if (session != null) fields.addAll(UserMutations.sessionDuration(sessionDuration: session, now: now));
    if (avoid.isNotEmpty || prefer.isNotEmpty) {
      // Resolve every name first, so a typo fails. A stored id matches as it is, so a group that the person left can still be preferred again.
      final Set<String> preferIds = <String>{for (final String g in prefer) user.avoidedGroups.contains(g) ? g : resolveGroup(g, library).id!};
      final Set<String> avoidIds = <String>{for (final String g in avoid) resolveGroup(g, library).id!};
      final Set<String> avoided = <String>{...user.avoidedGroups.where((String id) => !preferIds.contains(id)), ...avoidIds};
      addIfChanged(UserMutations.avoidedGroups(avoidedGroups: avoided));
    }
    final String? avoidance = results.option("avoidance");
    if (avoidance != null) addIfChanged(UserMutations.groupAvoidanceType(groupAvoidanceType: avoidanceTypes[avoidance]!));
    if (clearUnmet) addIfChanged(UserMutations.unmetNeeds(unmetNeeds: <String, Set<String>>{}));
    if (groupOption != null) {
      final GroupFS group = resolveGroup(groupOption, library);
      final Set<String> current = user.unmetNeeds[group.id] ?? <String>{};
      // A Need to mark as met may be one that the group no longer defines, so the stored id matches first.
      final Set<String> metIds = met.map((String need) => current.contains(need) ? need : needIdOf(group, need)).toSet();
      final Set<String> unmetIds = <String>{...current.difference(metIds), ...unmet.map((String need) => needIdOf(group, need))};
      addIfChanged(
        UserMutations.unmetNeeds(
          unmetNeeds: UserMutations.unmetNeedsForGroup(user: user, groupId: group.id!, unmetNeedIds: unmetIds),
        ),
      );
    }
    final String? minimum = results.option("minimum-importance");
    if (minimum != null) addIfChanged(UserMutations.minimumImportanceRequired(minimumImportance: ImportanceLevel.values.byName(minimum).value));
    final bool? shortTask = results.wasParsed("start-with-short-task") ? results.flag("start-with-short-task") : null;
    if (shortTask != null) addIfChanged(UserMutations.startSessionWithShortTask(startSessionWithShortTask: shortTask));

    if (fields.isNotEmpty) {
      // The avoided groups and the unmet Needs are rewritten from the loaded copy, so a change in between must fail the write.
      final bool rewritesList = fields.containsKey("avoidedGroups") || fields.containsKey("unmetGroupNeeds");
      await commitUpdates(<DocumentWrite>[
        userUpdate(library, fields, precondition: rewritesList),
      ], notFound: const CliException(ErrorCode.userNotFound, "Your settings no longer exist. Open the app and log in once; it creates them."));
    }

    final UserFS saved = userInZone(UserFSMapper.fromMap(<String, dynamic>{...before, ...fields}), zone);
    final Map<String, Object?> settings = _settingsJson(saved, library, now);
    final List<String> changed = fields.keys.toList();
    return CommandOutput(
      json: <String, Object?>{"settings": settings, if (changeAsked) "changedFields": changed},
      text: <String>[
        if (fields.isEmpty && changeAsked) "Nothing changed.",
        if (changed.isNotEmpty) "Changed ${changed.join(", ")}.",
        _settingsText(settings),
      ].join("\n"),
    );
  }

  Map<String, Object?> _settingsJson(UserFS user, ThingsLibrary library, DateTime now) => <String, Object?>{
    "session": <String, Object?>{
      "start": user.sessionStart?.toUtc().toIso8601String(),
      "durationMinutes": user.sessionDuration == null ? null : minutesOf(user.sessionDuration!),
      "remainingMinutes": minutesOf(user.getRemainingSessionTime(date: now)),
    },
    "avoidedGroups": <Object?>[
      for (final String id in user.avoidedGroups) <String, Object?>{"id": id, "name": library.groupName(id)},
    ],
    "groupAvoidance": avoidanceTypes.entries.firstWhere((MapEntry<String, GroupAvoidanceType> e) => e.value == user.groupAvoidanceType).key,
    "unmetNeeds": <Object?>[
      for (final MapEntry<String, Set<String>> entry in user.unmetNeeds.entries)
        if (entry.value.isNotEmpty)
          <String, Object?>{
            "groupId": entry.key,
            "groupName": library.groupName(entry.key),
            "needs": <Object?>[
              for (final String id in entry.value) <String, Object?>{"id": id, "name": library.groupNeedName(entry.key, id)},
            ],
          },
    ],
    "minimumImportance": ImportanceLevel.of(user.minimumImportanceRequired).name,
    "startSessionWithShortTask": user.startSessionWithShortTask,
  };

  String _settingsText(Map<String, Object?> settings) {
    final Map<String, Object?> session = settings["session"]! as Map<String, Object?>;
    String names(Object? items) {
      final List<Map<String, Object?>> list = (items! as List<Object?>).cast<Map<String, Object?>>();
      return list.isEmpty ? "none" : list.map((Map<String, Object?> item) => item["name"] ?? item["id"]).join(", ");
    }

    final List<Map<String, Object?>> unmet = (settings["unmetNeeds"]! as List<Object?>).cast<Map<String, Object?>>();
    final String unmetText = unmet.isEmpty
        ? "none"
        : unmet.map((Map<String, Object?> group) => "${group["groupName"] ?? group["groupId"]}: ${names(group["needs"])}").join("; ");
    return <String>[
      "Session: ${session["remainingMinutes"]} of ${session["durationMinutes"] ?? 0} minutes left",
      "Avoided groups: ${names(settings["avoidedGroups"])} (${settings["groupAvoidance"]})",
      "Unmet Needs: $unmetText",
      "Minimum importance: ${settings["minimumImportance"]}",
      "Start with a short task: ${settings["startSessionWithShortTask"]}",
    ].join("\n");
  }
}
