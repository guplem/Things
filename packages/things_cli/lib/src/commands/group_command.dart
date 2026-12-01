import "package:args/command_runner.dart";
import "package:things_cli/src/auth/token_claims.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/cli_runner.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/time/run_zone.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

/// The text that the app shows for a member who has no public profile yet.
const String memberWithoutProfile = "Has not opened the app since the last update";

/// `things group <subcommand>`: create, change and leave groups, and manage their members and Needs.
class GroupCommand extends Command<int> {
  GroupCommand(this.context, {required this.jsonMode}) {
    addCommonOptions(argParser);
    for (final ThingsCommand command in <ThingsCommand>[
      GroupCreateCommand(context, jsonMode: jsonMode),
      GroupEditCommand(context, jsonMode: jsonMode),
      GroupDeleteCommand(context, jsonMode: jsonMode),
      GroupLeaveCommand(context, jsonMode: jsonMode),
      GroupMembersCommand(context, jsonMode: jsonMode),
      GroupAllowedMeCommand(context, jsonMode: jsonMode),
      GroupAddMemberCommand(context, jsonMode: jsonMode),
      GroupRemoveMemberCommand(context, jsonMode: jsonMode),
      GroupNeedsCommand(context, jsonMode: jsonMode),
      GroupAddNeedCommand(context, jsonMode: jsonMode),
      GroupRemoveNeedCommand(context, jsonMode: jsonMode),
    ]) {
      addSubcommand(command);
    }
  }

  final CliContext context;
  final bool jsonMode;

  @override
  String get name => "group";

  @override
  String get description => "Create, change, delete or leave a group, and manage its members and Needs. `things groups` lists your groups.";

  @override
  void printUsage() => printHelp(context.terminal, usage, json: jsonMode);
}

/// The JSON form of a group that the group commands print.
Map<String, Object?> groupJson(GroupFS group, String? instanceUrl) => <String, Object?>{
  "id": group.id,
  "name": group.name,
  "description": group.description,
  "memberCount": group.members.length,
  "url": ?groupUrl(instanceUrl, group.id!),
};

String _groupText(GroupFS group, String? instanceUrl) {
  final String? url = groupUrl(instanceUrl, group.id!);
  return <String>[
    "${group.id}  ${group.name ?? "(no name)"}",
    if (group.description != null && group.description!.isNotEmpty) "  ${group.description}",
    "  ${group.members.length} member${group.members.length == 1 ? "" : "s"}",
    if (url != null) "  $url",
  ].join("\n");
}

/// The shared parts of the subcommands that act on one existing group.
abstract class GroupSubcommand extends ThingsCommand {
  GroupSubcommand(super.context, {required super.jsonMode});

  @override
  String get invocation => "things group $name <group> [options]";

  String? get instanceUrl => session.credentials.instanceUrl;

  /// Loads the library and finds the group from the one positional argument (an id, or a name for a person at a terminal).
  /// With [exactOnly], for a command that deletes or removes data, a loose name is refused.
  Future<({ThingsLibrary library, GroupFS group})> loadGroup({bool exactOnly = false}) async {
    final String reference = singleArgument("group (its id or name)");
    final ThingsLibrary library = await loadLibrary();
    return (library: library, group: resolveGroup(reference, library, exactOnly: exactOnly));
  }

  String groupPath(GroupFS group) => "groups/${group.id}";

  /// Fails with `confirmation_required` unless `--yes` was passed.
  void requireConfirmation(String what) {
    if (!argResults!.flag("yes")) {
      throw CliException(
        ErrorCode.confirmationRequired,
        "This command $what. Show this to the person and ask first. Run it again with --yes only if they agree.",
        exitCode: usageExitCode,
      );
    }
  }

  void addYesFlag() =>
      argParser.addFlag("yes", negatable: false, help: "Confirm the change. An assistant asks the person before it passes this flag.");

  /// The person's email from the ID token, normalized. Fails with `email_not_verified` when the token says that it is not
  /// verified: `firestore.rules` refuse allow-lists and added members for an unverified email.
  Future<String> verifiedEmail() => readVerifiedEmail(this);
}

/// See [GroupSubcommand.verifiedEmail].
Future<String> readVerifiedEmail(ThingsCommand command) async {
  final TokenClaims claims = TokenClaims.parse(await command.session.idToken());
  final String? email = UserDirectory.normalizedEmail(claims.email);
  if (!claims.emailVerified || email == null) {
    throw const CliException(
      ErrorCode.emailNotVerified,
      "Your email is not verified. Verify it from the app (or the email that it sent), then log in again with `things login`.",
    );
  }
  return email;
}

class GroupCreateCommand extends GroupSubcommand {
  GroupCreateCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("name", help: "The name of the group (required).")
      ..addOption("description", help: "A short description.");
  }

  @override
  String get name => "create";

  // Never loads the person's Things, so it needs no zone. It writes a new group with no Thing and no date.
  @override
  bool get needsTimeZone => false;

  @override
  String get invocation => "things group create --name <name> [--description <text>]";

  @override
  String get description => "Create a group with you as its only member, and print its link.";

  @override
  Future<CommandOutput> execute() async {
    if (argResults!.rest.isNotEmpty) usageException("Pass the name with --name.");
    final String? groupName = argResults!.option("name")?.trim();
    if (groupName == null || groupName.isEmpty) usageException("Pass the name of the group with --name.");
    final String? text = argResults!.option("description")?.trim();
    final String uid = session.credentials.uid;
    final String id = context.newDocumentId();
    final GroupFS group = GroupFS(
      creationId: context.newId(),
      name: groupName,
      description: text == null || text.isEmpty ? null : text,
      members: <String>{uid},
    );
    // Like the app's converter: the id is the document name, not a stored field.
    final Map<String, dynamic> stored = group.toMap()..remove("id");
    await commitUpdates(<DocumentWrite>[DocumentCreate(path: "groups/$id", data: stored)]);
    final GroupFS created = group.copyWith(id: id);
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(created, instanceUrl)},
      text: "Created the group:\n${_groupText(created, instanceUrl)}",
    );
  }
}

class GroupEditCommand extends GroupSubcommand {
  GroupEditCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("name", help: "The new name.")
      ..addOption("description", help: "The new description. Pass \"\" to empty it.");
  }

  @override
  String get name => "edit";

  @override
  String get description => "Change the name or the description of a group.";

  @override
  Future<CommandOutput> execute() async {
    final String? newName = argResults!.option("name")?.trim();
    final String? newDescription = argResults!.option("description")?.trim();
    if (newName == null && newDescription == null) usageException("Pass --name, --description, or both.");
    if (newName != null && newName.isEmpty) usageException("A group needs a name.");
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup();
    final GroupFS edited = group.copyWith(name: newName ?? group.name, description: newDescription ?? group.description);
    final Map<String, dynamic> fields = GroupMutations.changedFields(before: group, after: edited);
    if (fields.isNotEmpty) {
      await commitUpdates(<DocumentWrite>[
        DocumentUpdate(path: groupPath(group), data: fields, updateMask: fields.keys.toList()),
      ], notFound: _groupGone);
    }
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(edited, instanceUrl), "changed": fields.isNotEmpty},
      text: fields.isEmpty ? "Nothing changed in ${groupLabel(group)}." : "Changed the group:\n${_groupText(edited, instanceUrl)}",
    );
  }
}

const CliException _groupGone = CliException(
  ErrorCode.groupNotFound,
  "The group no longer exists, or you are no longer a member: it changed after this command read it. Nothing was written.",
);

class GroupDeleteCommand extends GroupSubcommand {
  GroupDeleteCommand(super.context, {required super.jsonMode}) {
    addYesFlag();
  }

  @override
  String get name => "delete";

  @override
  String get description => "Delete a group where you are the only member, like the app. Needs --yes.";

  @override
  Future<CommandOutput> execute() async {
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup(exactOnly: true);
    // The app offers Delete only to the last member. With other members, the person leaves instead.
    if (group.members.length > 1) {
      throw CliException(
        ErrorCode.groupHasMembers,
        "${groupLabel(group)} has other members, so you cannot delete it. Leave it with `things group leave`.",
      );
    }
    final String groupId = group.id!;
    final List<ThingFS> dependants = GroupDeletion.dependantsOf(
      groupId: groupId,
      things: library.things,
      memberGroupIds: <String>{for (final GroupFS g in library.groups) g.id!},
    );
    final int thingCount = library.things.where((ThingFS thing) => thing.groupId == groupId).length;
    requireConfirmation(
      "deletes the group ${groupLabel(group)} and its ${_count(thingCount, "Thing")} for good: nobody can get them back. "
      "${_count(dependants.length, "Thing")} in other groups lose${dependants.length == 1 ? "s" : ""} "
      "${dependants.length == 1 ? "its dependencies" : "their dependencies"} on them",
    );
    final FirestoreClient client = firestore();
    final DateTime now = zonedNow();
    int dependantsUpdated = 0;
    bool wroteSomething = false;
    final int thingsDeleted;
    try {
      // GroupDeletion.run keeps the order: dependants, then the Things in rounds until none is left, then the user
      // and the group. Every Thing write needs the group (firestore.rules), so the group goes last, and a run that
      // stops halfway can run again to finish.
      thingsDeleted = await GroupDeletion.run(
        dependants: dependants,
        updateDependants: (List<ThingFS> commit) async {
          final int written = await _updateDependants(client, library, commit, groupId, now);
          dependantsUpdated += written;
          if (written > 0) wroteSomething = true;
        },
        listThingIds: () async => (await client.listDocuments("groups/$groupId/things")).map((RemoteDocument document) => document.id).toList(),
        deleteThings: (List<String> ids) async {
          // No precondition: a Thing that is already gone (an earlier, interrupted run) is simply skipped.
          await commitUpdates(<DocumentWrite>[
            for (final String id in ids) DocumentDelete(path: "groups/$groupId/things/$id", mustExist: false),
          ], notFound: _groupGone);
          wroteSomething = true;
        },
        finish: () => commitUpdates(<DocumentWrite>[
          ?_userCleanUp(library, GroupDeletion.userChanges(user: library.user, groupId: groupId, now: now), groupId),
          DocumentDelete(path: groupPath(group), updateTime: library.updateTimes[groupPath(group)]),
        ], notFound: _groupGone),
      );
    } on GroupDeletionException catch (e) {
      throw CliException(ErrorCode.concurrentChange, "${e.message}$_halfway");
    } on CliException catch (e) {
      if (!wroteSomething) rethrow;
      throw CliException(e.code, exitCode: e.exitCode, details: e.details, "${e.message}$_halfway");
    }
    return CommandOutput(
      json: <String, Object?>{
        "deleted": group.id,
        "group": groupJson(group, instanceUrl),
        "thingsDeleted": thingsDeleted,
        "dependantsUpdated": dependantsUpdated,
      },
      text: "Deleted the group ${groupLabel(group)} and its ${_count(thingsDeleted, "Thing")}.",
    );
  }

  static const String _halfway =
      " The deletion stopped halfway: the group still exists with the Things that are left. Run the command again to finish it.";

  /// Writes one commit of dependants, each only if unchanged since the load. If one changed or is gone, reads each
  /// again, computes its write from the fresh copy, and tries again: a dependant that is gone, that the person can no
  /// longer read, or that no longer depends on the group is skipped. Returns the number of dependants written.
  Future<int> _updateDependants(FirestoreClient client, ThingsLibrary library, List<ThingFS> loaded, String groupId, DateTime now) async {
    List<(ThingFS, String?)> copies = <(ThingFS, String?)>[for (final ThingFS thing in loaded) (thing, library.updateTimeOf(thing))];
    for (int attempt = 0; ; attempt++) {
      final List<DocumentWrite> writes = <DocumentWrite>[
        for (final (ThingFS thing, String? updateTime) in copies)
          if (GroupDeletion.dependantFields(dependant: thing, groupId: groupId, now: now) case final Map<String, dynamic> fields)
            thingUpdate(thing, fields, updateTime: updateTime),
      ];
      if (writes.isEmpty) return 0;
      try {
        await client.commit(writes);
        return writes.length;
      } on CliException catch (e) {
        if (e.code != ErrorCode.notFound && e.code != ErrorCode.concurrentChange) rethrow;
        if (attempt == 2) {
          throw const CliException(
            ErrorCode.concurrentChange,
            "Things in other groups that depend on this group kept changing while the command ran. Run the command again.",
          );
        }
      }
      copies = <(ThingFS, String?)>[
        for (final ThingFS thing in loaded)
          if (await _readFresh(client, thing) case final RemoteDocument fresh)
            (thingInZone(thingFromStored(fresh.data, id: fresh.id, groupId: thing.groupId, parseDate: zone.parseStored), zone), fresh.updateTimeText),
      ];
    }
  }

  static Future<RemoteDocument?> _readFresh(FirestoreClient client, ThingFS thing) async {
    try {
      return await client.getDocument("groups/${thing.groupId}/things/${thing.id}");
    } on CliException catch (e) {
      // The person left that group (or it was deleted) since the load: nobody here can fix that dependant.
      if (e.code == ErrorCode.permissionDenied) return null;
      rethrow;
    }
  }

  /// The clean-up of the user document, or null when the user does not refer to the group. Field-level operations
  /// (an array remove and the delete of one nested key) cannot lose a change made elsewhere; the active Thing fields
  /// are written only if the document is unchanged since the load (`concurrent_change` otherwise).
  DocumentUpdate? _userCleanUp(ThingsLibrary library, GroupDeletionUserChanges changes, String groupId) {
    if (changes.isEmpty) return null;
    final DocumentUpdate fields = userUpdate(library, changes.activeThingFields);
    return DocumentUpdate(
      path: fields.path,
      data: fields.data,
      updateMask: <String>[
        ...fields.updateMask,
        if (changes.removeUnmetNeeds) fieldPath(<String>[GroupDeletion.unmetNeedsKey, groupId]),
      ],
      arrayRemoves: <String, List<Object?>>{
        if (changes.removeFromAvoidedGroups) GroupDeletion.avoidedGroupsKey: <Object?>[groupId],
      },
      updateTime: changes.activeThingFields.isEmpty ? null : library.updateTimes[fields.path],
    );
  }
}

class GroupLeaveCommand extends GroupSubcommand {
  GroupLeaveCommand(super.context, {required super.jsonMode}) {
    addYesFlag();
  }

  @override
  String get name => "leave";

  @override
  String get description => "Leave a group that has other members. Needs --yes.";

  @override
  Future<CommandOutput> execute() async {
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup(exactOnly: true);
    final String uid = session.credentials.uid;
    if (group.members.length <= 1) {
      throw CliException(
        ErrorCode.lastMember,
        "You are the only member of ${groupLabel(group)}, so you cannot leave it. Delete it with `things group delete`.",
      );
    }
    requireConfirmation("removes you from the group ${groupLabel(group)}. You can come back only if a member adds you again");
    // The update time makes two leaves (or a leave and a removal) at once fail instead of emptying members.
    await commitUpdates(<DocumentWrite>[
      DocumentArrayRemove(path: groupPath(group), field: "members", values: <Object?>[uid], updateTime: library.updateTimes[groupPath(group)]),
    ], notFound: _groupGone);
    final GroupFS after = group.copyWith(members: <String>{...group.members}..remove(uid));
    return CommandOutput(
      json: <String, Object?>{"left": group.id, "group": groupJson(after, instanceUrl)},
      text: "You left the group ${groupLabel(group)}.",
    );
  }
}

class GroupMembersCommand extends GroupSubcommand {
  GroupMembersCommand(super.context, {required super.jsonMode});

  @override
  String get name => "members";

  @override
  String get description => "List the members of a group.";

  @override
  Future<CommandOutput> execute() async {
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup();
    final FirestoreClient client = firestore();
    final String uid = session.credentials.uid;
    // The person first, then the others by uid, so the order is stable.
    final List<String> uids = <String>[uid, ...(group.members.where((String m) => m != uid).toList()..sort())];
    // The rules let a person read only their own user document; everyone else is read from publicProfiles, one get each.
    final List<RemoteDocument?> profiles = await Future.wait(
      uids.map((String member) => client.getDocument("${UserDirectory.publicProfilesCollection}/$member")),
    );
    final List<Map<String, Object?>> members = <Map<String, Object?>>[
      for (int i = 0; i < uids.length; i++)
        <String, Object?>{
          "uid": uids[i],
          "displayName": UserDirectory.userFromPublicProfile(uid: uids[i], profile: profiles[i]?.data).displayName,
          "hasProfile": profiles[i] != null,
          "you": uids[i] == uid,
        },
    ];
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(group, instanceUrl), "members": members},
      text: members
          .map((Map<String, Object?> m) {
            final String shown = m["hasProfile"] == true ? (m["displayName"] as String? ?? "(no name)") : memberWithoutProfile;
            return "${m["uid"]}  $shown${m["you"] == true ? " (you)" : ""}";
          })
          .join("\n"),
    );
  }
}

/// The people who allowed [email] to add them to a group: owner uid to owner email.
Future<Map<String, String>> peopleWhoAllowed(FirestoreClient client, String email) async {
  // The rules allow this collection-group query only with exactly this filter: the person's own verified email.
  final List<RemoteDocument> documents = await client.runQuery(
    FirestoreClient.equalsQuery(collectionId: UserDirectory.invitersCollection, field: "email", value: email, allDescendants: true),
  );
  final Map<String, String> people = <String, String>{};
  for (final RemoteDocument document in documents) {
    final List<String> segments = document.path.split("/");
    final String? ownerEmail = UserDirectory.normalizedEmail(document.data["ownerEmail"] as String?);
    // The path is users/{ownerUid}/inviters/{email}.
    if (segments.length == 4 && ownerEmail != null) people[segments[1]] = ownerEmail;
  }
  return people;
}

class GroupAllowedMeCommand extends ThingsCommand {
  GroupAllowedMeCommand(super.context, {required super.jsonMode});

  @override
  String get name => "allowed-me";

  // Never loads the person's Things, so it needs no zone. It lists people only, with no Thing and no date.
  @override
  bool get needsTimeZone => false;

  @override
  String get description => "List the people who allowed you to add them to a group. Only they can be added.";

  @override
  Future<CommandOutput> execute() async {
    final String email = await readVerifiedEmail(this);
    final Map<String, String> people = await peopleWhoAllowed(firestore(), email);
    final List<MapEntry<String, String>> sorted = people.entries.toList()
      ..sort((MapEntry<String, String> a, MapEntry<String, String> b) => a.value.compareTo(b.value));
    return CommandOutput(
      json: <String, Object?>{
        "people": <Object?>[
          for (final MapEntry<String, String> entry in sorted) <String, Object?>{"uid": entry.key, "email": entry.value},
        ],
      },
      text: sorted.isEmpty
          ? "Nobody has allowed you yet. A person allows you from the app's Settings, or with `things allow-list add <your email>`."
          : sorted.map((MapEntry<String, String> e) => "${e.value}  (${e.key})").join("\n"),
    );
  }
}

class GroupAddMemberCommand extends GroupSubcommand {
  GroupAddMemberCommand(super.context, {required super.jsonMode}) {
    argParser.addMultiOption(
      "email",
      help: "The email of a person to add. Repeat it for more people (at most ${GroupMembership.maxAddedPerWrite} at once).",
      splitCommas: false,
    );
  }

  @override
  String get name => "add-member";

  @override
  String get description => "Add people who allowed you (see `things group allowed-me`) to a group, by email.";

  @override
  Future<CommandOutput> execute() async {
    final List<String> requested = argResults!.multiOption("email");
    if (requested.isEmpty) usageException("Pass at least one --email.");
    final List<String> emails = <String>[];
    for (final String raw in requested) {
      final String? email = UserDirectory.normalizedEmail(raw);
      if (email == null) throw CliException(ErrorCode.invalidEmail, "\"${raw.trim()}\" is not an email.");
      if (!emails.contains(email)) emails.add(email);
    }
    final String myEmail = await verifiedEmail();
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup();
    final Map<String, String> allowed = await peopleWhoAllowed(firestore(), myEmail);
    final Map<String, String> uidByEmail = <String, String>{for (final MapEntry<String, String> e in allowed.entries) e.value: e.key};
    final List<String> missing = emails.where((String email) => !uidByEmail.containsKey(email)).toList();
    if (missing.isNotEmpty) {
      throw CliException(
        ErrorCode.notAllowed,
        "${missing.join(", ")} did not allow you to add them. Each person must add your email to their allow-list first "
        "(in the app's Settings). Nothing was written.",
      );
    }
    final List<String> added = <String>[
      for (final String email in emails)
        if (!group.members.contains(uidByEmail[email])) uidByEmail[email]!,
    ];
    if (GroupMembership.addsTooMany(before: group.members, after: <String>{...group.members, ...added}, writerId: session.credentials.uid)) {
      throw const CliException(
        ErrorCode.tooManyMembers,
        "You can add at most ${GroupMembership.maxAddedPerWrite} people at once. Run the command again for the rest. Nothing was written.",
      );
    }
    if (added.isNotEmpty) {
      await commitUpdates(<DocumentWrite>[DocumentArrayUnion(path: groupPath(group), field: "members", values: added)], notFound: _groupGone);
    }
    final GroupFS after = group.copyWith(members: <String>{...group.members, ...added});
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(after, instanceUrl), "added": added},
      text: added.isEmpty
          ? "They are already members of ${groupLabel(group)}. Nothing changed."
          : "Added ${_count(added.length, "member")} to ${groupLabel(group)}.",
    );
  }
}

class GroupRemoveMemberCommand extends GroupSubcommand {
  GroupRemoveMemberCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("member", valueHelp: "uid", help: "The uid of the member to remove (see `things group members`).");
    addYesFlag();
  }

  @override
  String get name => "remove-member";

  @override
  String get description => "Remove a member from a group. Needs --yes.";

  @override
  Future<CommandOutput> execute() async {
    final String? member = argResults!.option("member");
    if (member == null || member.isEmpty) usageException("Pass the member's uid with --member.");
    if (member == session.credentials.uid) usageException("To remove yourself, use `things group leave`.");
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup(exactOnly: true);
    if (!group.members.contains(member)) {
      throw CliException(
        ErrorCode.memberNotFound,
        "\"$member\" is not a member of ${groupLabel(group)}. Use `things group members` to see the uids.",
      );
    }
    requireConfirmation("removes the member $member from the group ${groupLabel(group)}");
    // See leave: the update time keeps a removal racing a leave from emptying members.
    await commitUpdates(<DocumentWrite>[
      DocumentArrayRemove(path: groupPath(group), field: "members", values: <Object?>[member], updateTime: library.updateTimes[groupPath(group)]),
    ], notFound: _groupGone);
    return CommandOutput(
      json: <String, Object?>{
        "group": groupJson(group.copyWith(members: <String>{...group.members}..remove(member)), instanceUrl),
        "removed": member,
      },
      text: "Removed $member from ${groupLabel(group)}.",
    );
  }
}

Map<String, Object?> _needJson(NeedDefinition need) => <String, Object?>{"id": need.id, "name": need.name};

class GroupNeedsCommand extends GroupSubcommand {
  GroupNeedsCommand(super.context, {required super.jsonMode});

  @override
  String get name => "needs";

  @override
  String get description => "List the Needs of a group (what a Thing can need, like a car).";

  @override
  Future<CommandOutput> execute() async {
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup();
    final List<NeedDefinition> needs = group.needs.toList()
      ..sort((NeedDefinition a, NeedDefinition b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(group, instanceUrl), "needs": needs.map(_needJson).toList()},
      text: needs.isEmpty ? "${groupLabel(group)} has no Needs." : needs.map((NeedDefinition n) => "${n.id}  ${n.name}").join("\n"),
    );
  }
}

class GroupAddNeedCommand extends GroupSubcommand {
  GroupAddNeedCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("name", help: "The name of the Need.");
  }

  @override
  String get name => "add-need";

  @override
  String get description => "Add a Need to a group. A Need with the same name is reused, like in the app.";

  @override
  Future<CommandOutput> execute() async {
    final String? needName = argResults!.option("name")?.trim();
    if (needName == null || needName.isEmpty) usageException("Pass the name of the Need with --name.");
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup();
    final NeedDefinition? existing = group.getNeedByName(needName);
    if (existing != null) {
      return CommandOutput(
        json: <String, Object?>{"group": groupJson(group, instanceUrl), "need": _needJson(existing), "existing": true},
        text: "${groupLabel(group)} already has the Need \"${existing.name}\" (${existing.id}). Nothing changed.",
      );
    }
    final NeedDefinition need = NeedDefinition(name: needName);
    await commitUpdates(<DocumentWrite>[
      DocumentArrayUnion(path: groupPath(group), field: "needs", values: <Object?>[GroupMutations.need(need)]),
    ], notFound: _groupGone);
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(group, instanceUrl), "need": _needJson(need), "existing": false},
      text: "Added the Need \"${need.name}\" (${need.id}) to ${groupLabel(group)}.",
    );
  }
}

class GroupRemoveNeedCommand extends GroupSubcommand {
  GroupRemoveNeedCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("need", valueHelp: "id or name", help: "The Need to remove.");
    addYesFlag();
  }

  @override
  String get name => "remove-need";

  @override
  String get description => "Remove a Need from a group. The Things that use it keep its id but no longer show it. Needs --yes.";

  @override
  Future<CommandOutput> execute() async {
    final String? reference = argResults!.option("need")?.trim();
    if (reference == null || reference.isEmpty) usageException("Pass the Need's id or name with --need.");
    final (:ThingsLibrary library, :GroupFS group) = await loadGroup(exactOnly: true);
    // Only the id or the exact name: a removal must never pick a Need by a loose match.
    final NeedDefinition? need = group.getNeedById(reference) ?? group.needs.where((NeedDefinition n) => n.name == reference).firstOrNull;
    if (need == null) {
      throw CliException(
        ErrorCode.needNotFound,
        "${groupLabel(group)} has no Need with the id or exact name \"$reference\". Use `things group needs` to see them.",
      );
    }
    final DateTime now = zonedNow();
    // The same count as the app's Needs manager: Things that are neither deleted nor fully finished.
    final int using = library.things
        .where(
          (ThingFS thing) =>
              thing.groupId == group.id && thing.needs.contains(need.id) && !thing.deleted(date: now) && !thing.fullyFinished(date: now),
        )
        .length;
    requireConfirmation(
      "removes the Need \"${need.name}\" (${need.id}) from the group ${groupLabel(group)}. ${_count(using, "Thing")} use${using == 1 ? "s" : ""} it",
    );
    final GroupFS after = group.copyWith(needs: <NeedDefinition>{...group.needs}..remove(need));
    final Map<String, dynamic> fields = GroupMutations.changedFields(before: group, after: after);
    // The whole list is written, as in the app, so the update fails instead of dropping a Need that someone added since the load.
    await commitUpdates(<DocumentWrite>[
      DocumentUpdate(path: groupPath(group), data: fields, updateMask: fields.keys.toList(), updateTime: library.updateTimes[groupPath(group)]),
    ], notFound: _groupGone);
    return CommandOutput(
      json: <String, Object?>{"group": groupJson(after, instanceUrl), "removed": _needJson(need), "thingsUsingIt": using},
      text: "Removed the Need \"${need.name}\" from ${groupLabel(group)} (${_count(using, "Thing")} used it).",
    );
  }
}

String _count(int n, String noun) => "$n $noun${n == 1 ? "" : "s"}";
