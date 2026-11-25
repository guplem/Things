import "dart:io";

import "package:http/http.dart" as http;
import "package:things_cli/src/system/file_system.dart";
import "package:things_cli/src/system/terminal.dart";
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
  );

  final Map<String, String> environment;
  final bool isWindows;
  final FileSystem fileSystem;
  final Terminal terminal;
  final http.Client httpClient;
  final DateTime Function() now;

  /// Returns a new unique id, for the `creationId` of a new document.
  final String Function() newId;

  String get pathSeparator => isWindows ? r"\" : "/";
}
