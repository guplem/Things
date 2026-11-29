import "dart:convert";

import "package:args/args.dart";
import "package:args/command_runner.dart";
import "package:things_cli/src/auth/auth_session.dart";
import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/config/config_dir.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/credentials.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/system/terminal.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_core/things_core.dart";

/// What a command prints: [json] with `--json`, [text] otherwise, or [raw] in both modes when it is set.
class CommandOutput {
  const CommandOutput({required this.json, required this.text, this.raw});

  final Map<String, Object?> json;
  final String text;

  /// A document that the command prints as it is, with or without `--json` (for example `snapshot --out -`).
  final String? raw;
}

/// Adds the options that every command accepts. The runner adds them too, so they also work before the command name.
void addCommonOptions(ArgParser parser) {
  parser
    ..addFlag("json", negatable: false, help: "Print one JSON document on stdout. Errors go to stderr as JSON with a stable \"code\".")
    ..addOption("config-dir", valueHelp: "folder", help: "The configuration folder. Default: \$$configDirVariable, then the platform folder.");
}

/// Prints help text, as JSON with `--json`.
void printHelp(Terminal terminal, String usage, {required bool json}) =>
    terminal.writeOut(json ? jsonEncode(<String, Object?>{"help": usage}) : usage);

/// The base of every `things` command.
///
/// A subclass implements [execute] and returns its output. It throws a CliException for an error; the runner prints it.
abstract class ThingsCommand extends Command<int> {
  ThingsCommand(this.context, {required this.jsonMode}) {
    addCommonOptions(argParser);
  }

  final CliContext context;

  /// Whether the arguments contain `--json`. The runner decides it from the raw arguments,
  /// because `things help <command>` prints this command's help before this command parses anything.
  final bool jsonMode;

  Future<CommandOutput> execute();

  String get configDir => resolveConfigDir(
    option: argResults!.option("config-dir") ?? globalResults?.option("config-dir"),
    environment: context.environment,
    isWindows: context.isWindows,
  );

  CredentialsStore get credentialsStore => CredentialsStore(fileSystem: context.fileSystem, configDir: configDir, separator: context.pathSeparator);

  FirebaseAuthClient get authClient => FirebaseAuthClient(httpClient: context.httpClient, now: context.now);

  AuthSession get session => AuthSession(store: credentialsStore, auth: authClient, now: context.now);

  /// A Firestore client authenticated as the logged-in person. Fails with `not_logged_in` before any network call.
  FirestoreClient firestore() {
    final AuthSession authSession = session;
    return FirestoreClient(httpClient: context.httpClient, projectId: authSession.credentials.projectId, idToken: authSession.idToken);
  }

  /// Loads the person's user document, groups, and Things. Fails with `not_logged_in` before any network call.
  Future<ThingsLibrary> loadLibrary() => LibraryLoader(firestore: firestore(), uid: session.credentials.uid).load();

  /// A partial update of [thing] with [fields] (stored form, from a core mutation). The update mask names exactly
  /// those fields, so every other stored field stays as it is, like the app's `update()`.
  ///
  /// Pass [updateTime] when [fields] rewrite a list or a map from the loaded copy (for example `completionDates`):
  /// then a change by someone else since the load fails the commit with `concurrent_change` instead of being lost.
  DocumentUpdate thingUpdate(ThingFS thing, Map<String, dynamic> fields, {String? updateTime}) =>
      DocumentUpdate(path: "groups/${thing.groupId}/things/${thing.id}", data: fields, updateMask: fields.keys.toList(), updateTime: updateTime);

  /// A partial update of the person's user document with [fields] (stored form, from a core mutation).
  ///
  /// Pass [precondition] when [fields] rewrite a list or a map from the loaded copy, like [thingUpdate]'s `updateTime`.
  DocumentUpdate userUpdate(ThingsLibrary library, Map<String, dynamic> fields, {bool precondition = false}) {
    // The app creates the user document with every default at the first login. A partial update must never create it instead.
    if (!library.userExists) {
      throw const CliException(ErrorCode.userNotFound, "Your settings do not exist yet. Open the app and log in once; it creates them.");
    }
    final String path = "users/${session.credentials.uid}";
    return DocumentUpdate(path: path, data: fields, updateMask: fields.keys.toList(), updateTime: precondition ? library.updateTimes[path] : null);
  }

  /// Sends [updates] (updates, creates and deletes) in one atomic commit. When a document no longer exists, nothing is written and the command fails
  /// with [notFound] (by default `thing_not_found`: the Thing was deleted after the command read it).
  Future<void> commitUpdates(List<DocumentWrite> updates, {CliException? notFound}) async {
    try {
      await firestore().commit(updates);
    } on CliException catch (e) {
      switch (e.code) {
        case ErrorCode.notFound:
          throw notFound ??
              const CliException(
                ErrorCode.thingNotFound,
                "The Thing no longer exists: it was deleted after this command read it. Nothing was written.",
              );
        case ErrorCode.concurrentChange:
          throw const CliException(
            ErrorCode.concurrentChange,
            "Someone changed this data while the command ran, so nothing was written. Run the command again.",
          );
      }
      rethrow;
    }
  }

  /// [thing] after a partial update with [fields], to print its new state without reading it again.
  ThingFS withFields(ThingFS thing, Map<String, dynamic> fields) => ThingFSMapper.fromMap(<String, dynamic>{...thing.toMap(), ...fields});

  /// The one positional argument of a command that acts on a single item.
  String singleArgument(String name) {
    final List<String> rest = argResults!.rest;
    if (rest.length != 1) usageException("Pass exactly one $name.");
    return rest.single;
  }

  @override
  Future<int> run() async {
    final CommandOutput output = await execute();
    context.terminal.writeOut(output.raw ?? (jsonMode ? jsonEncode(output.json) : output.text));
    return 0;
  }

  @override
  void printUsage() => printHelp(context.terminal, usage, json: jsonMode);
}

/// The identity that `login` and `whoami` print. It holds no secret.
Map<String, Object?> identityJson(Credentials credentials) => <String, Object?>{
  "uid": credentials.uid,
  "email": credentials.email,
  "projectId": credentials.projectId,
  "instance": credentials.instanceUrl,
};

/// The time zone of [now], the zone in which the CLI reads weekly schedules and dates given without a zone: the zone of
/// the machine, or of the `TZ` environment variable. It is visible so that a wrong zone (for example a server in UTC) shows.
Map<String, Object?> timeZoneJson(DateTime now) => <String, Object?>{"timeZone": now.timeZoneName, "utcOffsetMinutes": now.timeZoneOffset.inMinutes};
