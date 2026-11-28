import "dart:ffi";
import "dart:io";
import "dart:math";

import "package:http/http.dart" as http;
import "package:things_cli/src/system/file_system.dart";
import "package:things_cli/src/system/terminal.dart";
import "package:things_cli/src/update/process_runner.dart";
import "package:things_cli/src/update/program_file.dart";
import "package:things_cli/src/update/release_asset.dart";
import "package:things_cli/src/version.dart";
import "package:uuid/uuid.dart";

/// Everything that the CLI reads from or writes to outside its own code.
///
/// Tests build one with fakes, so no test touches the network, the clock, the disk, the environment or the terminal.
class CliContext {
  const CliContext({
    required this.environment,
    required this.isWindows,
    required this.fileSystem,
    required this.terminal,
    required this.httpClient,
    required this.now,
    required this.newId,
    required this.newDocumentId,
    required this.processRunner,
    required this.programFile,
    required this.programPath,
    required this.programVersion,
    required this.releaseRepository,
    required this.releaseAsset,
  });

  /// The context of the running process.
  factory CliContext.system() => CliContext(
    environment: Platform.environment,
    isWindows: Platform.isWindows,
    fileSystem: LocalFileSystem(isWindows: Platform.isWindows),
    terminal: const ProcessTerminal(),
    httpClient: http.Client(),
    now: DateTime.now,
    // The app gives each new document a uuid v1 creationId (things/lib/data/i_repository.dart).
    newId: () => const Uuid().v1(),
    newDocumentId: _firestoreAutoId,
    processRunner: const LocalProcessRunner(),
    programFile: LocalProgramFile(isWindows: Platform.isWindows),
    programPath: Platform.resolvedExecutable,
    programVersion: cliVersion,
    releaseRepository: cliRepository,
    releaseAsset: releaseAssetFor(Abi.current()),
  );

  final Map<String, String> environment;
  final bool isWindows;
  final FileSystem fileSystem;
  final Terminal terminal;
  final http.Client httpClient;
  final DateTime Function() now;

  /// Returns a new unique id, for the `creationId` of a new document.
  final String Function() newId;

  /// Returns a new document id in the form of Firestore's automatic ids, for a document that the CLI creates in a commit.
  final String Function() newDocumentId;

  /// Runs other programs: the GitHub CLI for a private repository, and the new `things` after an update.
  final ProcessRunner processRunner;

  /// Reads and replaces the program file of `things` itself.
  final ProgramFile programFile;

  /// The path of the running program file.
  final String programPath;

  /// The version of the running program (`dev` for a build without one).
  final String programVersion;

  /// The repository (owner/name) whose releases `things update` installs by default.
  final String releaseRepository;

  /// The release binary for this OS and architecture, or null when the release has none.
  final String? releaseAsset;

  String get pathSeparator => isWindows ? r"\" : "/";
}

// The same alphabet and length as the automatic ids of the Firestore SDKs (`autoId`), so a document that the CLI
// creates looks like one that the app creates.
String _firestoreAutoId() {
  const String alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
  final Random random = Random.secure();
  return String.fromCharCodes(List<int>.generate(20, (_) => alphabet.codeUnitAt(random.nextInt(alphabet.length))));
}
