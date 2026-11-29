import "package:args/command_runner.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/group_command.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_core/things_core.dart";

/// `things allow-list <subcommand>`: the emails of the people who may add the person to a group, like the app's Settings editor.
class AllowListCommand extends Command<int> {
  AllowListCommand(this.context, {required this.jsonMode}) {
    addCommonOptions(argParser);
    addSubcommand(AllowListListCommand(context, jsonMode: jsonMode));
    addSubcommand(AllowListAddCommand(context, jsonMode: jsonMode));
    addSubcommand(AllowListRemoveCommand(context, jsonMode: jsonMode));
  }

  final CliContext context;
  final bool jsonMode;

  @override
  String get name => "allow-list";

  @override
  String get description => "List, add or remove the emails of the people who may add you to a group.";

  @override
  void printUsage() => printHelp(context.terminal, usage, json: jsonMode);
}

abstract class _AllowListSubcommand extends ThingsCommand {
  _AllowListSubcommand(super.context, {required super.jsonMode});

  // The allow-list holds emails only: it never loads the person's Things, so it needs no zone.
  @override
  bool get needsTimeZone => false;

  String get collectionPath => "users/${session.credentials.uid}/${UserDirectory.invitersCollection}";

  /// The normalized email from the one positional argument. Fails with `invalid_email` for a text that is not an email.
  String emailArgument() {
    final String raw = singleArgument("email");
    final String? email = UserDirectory.normalizedEmail(raw);
    if (email == null) throw CliException(ErrorCode.invalidEmail, "\"${raw.trim()}\" is not an email.");
    return email;
  }
}

class AllowListListCommand extends _AllowListSubcommand {
  AllowListListCommand(super.context, {required super.jsonMode});

  @override
  String get name => "list";

  @override
  String get description => "List the emails that may add you to a group.";

  @override
  Future<CommandOutput> execute() async {
    final List<RemoteDocument> documents = await firestore().listDocuments(collectionPath);
    final List<String> emails = documents.map((RemoteDocument d) => d.id).toList()..sort();
    return CommandOutput(json: <String, Object?>{"emails": emails}, text: emails.isEmpty ? "Nobody may add you to a group yet." : emails.join("\n"));
  }
}

class AllowListAddCommand extends _AllowListSubcommand {
  AllowListAddCommand(super.context, {required super.jsonMode});

  @override
  String get name => "add";

  @override
  String get invocation => "things allow-list add <email>";

  @override
  String get description => "Allow the person with this email to add you to a group.";

  @override
  Future<CommandOutput> execute() async {
    final String email = emailArgument();
    final String ownerEmail = await readVerifiedEmail(this);
    final Map<String, dynamic>? fields = UserDirectory.inviterFields(email: email, ownerEmail: ownerEmail);
    if (fields == null) throw CliException(ErrorCode.invalidEmail, "\"$email\" is not an email.");
    await commitUpdates(<DocumentWrite>[DocumentSet(path: "$collectionPath/${fields["email"]}", data: fields)]);
    return CommandOutput(json: <String, Object?>{"email": fields["email"]}, text: "${fields["email"]} may now add you to a group.");
  }
}

class AllowListRemoveCommand extends _AllowListSubcommand {
  AllowListRemoveCommand(super.context, {required super.jsonMode});

  @override
  String get name => "remove";

  @override
  String get invocation => "things allow-list remove <email>";

  @override
  String get description => "Stop allowing the person with this email to add you to a group. It does not remove you from any group.";

  @override
  Future<CommandOutput> execute() async {
    final String email = emailArgument();
    await commitUpdates(<DocumentWrite>[DocumentDelete(path: "$collectionPath/$email", mustExist: false)]);
    return CommandOutput(json: <String, Object?>{"removed": email}, text: "$email may no longer add you to a group.");
  }
}
