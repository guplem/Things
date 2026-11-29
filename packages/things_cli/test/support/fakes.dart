import "dart:collection";
import "dart:convert";
import "dart:io";

import "package:http/http.dart" as http;
import "package:http/testing.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/system/file_system.dart";
import "package:things_cli/src/system/terminal.dart";
import "package:things_cli/src/update/process_runner.dart";
import "package:things_cli/src/update/program_file.dart";
import "package:things_cli/things_cli.dart";

/// Keeps files in memory. [privatePaths] records which files went through [writePrivateString].
class MemoryFileSystem implements FileSystem {
  final Map<String, String> files = <String, String>{};
  final Set<String> privatePaths = <String>{};
  final Set<String> publicPaths = <String>{};

  @override
  String? readString(String path) => files[path];

  @override
  void writePrivateString(String path, String contents) {
    files[path] = contents;
    privatePaths.add(path);
  }

  @override
  void writePublicString(String path, String contents) {
    files[path] = contents;
    publicPaths.add(path);
  }

  @override
  bool delete(String path) => files.remove(path) != null;

  /// Folders that exist without a file in them.
  final Set<String> directories = <String>{};

  @override
  bool directoryExists(String path) => directories.contains(path) || files.keys.any((String file) => file.startsWith("$path/"));

  @override
  String absolutePath(String path) => path.startsWith("/") ? path : "$fakeWorkingDirectory/$path";
}

/// The current folder of the fake process.
const String fakeWorkingDirectory = "/home/test/work";

/// Returns scripted results for other programs and records each call.
class FakeProcessRunner implements ProcessRunner {
  FakeProcessRunner([this.handler]);

  /// Returns the result of one call, or null when the program "is not installed". Without a handler, no program is installed.
  ProcessOutput? Function(String executable, List<String> arguments)? handler;
  final List<List<String>> calls = <List<String>>[];

  @override
  Future<ProcessOutput?> run(String executable, List<String> arguments) async {
    calls.add(<String>[executable, ...arguments]);
    return handler?.call(executable, arguments);
  }
}

/// A finished program's result, for a [FakeProcessRunner] handler.
ProcessOutput processOutput({int exitCode = 0, String stdout = "", List<int>? stdoutBytes, String stderr = ""}) =>
    ProcessOutput(exitCode: exitCode, stdout: stdoutBytes ?? utf8.encode(stdout), stderr: stderr);

/// Holds the program file in memory and records each replacement.
class FakeProgramFile implements ProgramFile {
  FakeProgramFile(this.bytes);

  List<int> bytes;
  final List<List<int>> replacements = <List<int>>[];
  int cleanUps = 0;

  /// When set, [replace] throws it, like a folder that is not writable.
  FileSystemException? failure;

  @override
  List<int> read(String path) => bytes;

  @override
  void replace(String path, List<int> newBytes) {
    if (failure != null) throw failure!;
    replacements.add(newBytes);
    bytes = newBytes;
  }

  @override
  void cleanUp(String path) => cleanUps++;
}

const String fakeProgramPath = "/home/test/.local/bin/things";

/// Replays scripted answers and records everything that the CLI prints.
class FakeTerminal implements Terminal {
  FakeTerminal({this.hasTerminal = true, List<String> answers = const <String>[], this.stdinContents = ""}) : answers = Queue<String>.of(answers);

  @override
  final bool hasTerminal;
  final Queue<String> answers;
  final String stdinContents;
  final StringBuffer out = StringBuffer();
  final StringBuffer err = StringBuffer();
  final List<String> prompts = <String>[];
  final List<bool> promptsHidden = <bool>[];

  @override
  void writeOut(String text) => out.writeln(text);

  @override
  void writeErr(String text) => err.writeln(text);

  @override
  String? prompt(String label, {bool hidden = false}) {
    prompts.add(label);
    promptsHidden.add(hidden);
    return answers.isEmpty ? null : answers.removeFirst();
  }

  @override
  Future<String> readAllStdin() async => stdinContents;
}

/// A mutable clock, so tests can move time forward.
class FakeClock {
  FakeClock(this.current);

  DateTime current;

  DateTime now() => current;
}

/// Records each request that the fake HTTP client receives.
class RecordingHttp {
  RecordingHttp(this._handler);

  final Future<http.Response> Function(http.Request request) _handler;
  final List<http.Request> requests = <http.Request>[];

  http.Client get client => MockClient((http.Request request) {
    requests.add(request);
    return _handler(request);
  });
}

/// The result of one `things` run inside a test.
class CliRun {
  CliRun(this.exitCode, this.terminal);

  final int exitCode;
  final FakeTerminal terminal;

  String get out => terminal.out.toString();
  String get err => terminal.err.toString();
}

/// The commands that need a zone (`needsTimeZone`).
const Set<String> zoneCommands = <String>{
  "list",
  "show",
  "next",
  "active",
  "add",
  "edit",
  "move",
  "complete",
  "uncomplete",
  "restore",
  "reject",
  "snapshot",
};

const String testConfigDir = "/home/test/.config/things";
const String testCredentialsPath = "$testConfigDir/credentials.json";

/// Runs the CLI with fakes for every outside dependency.
Future<CliRun> runThings(
  List<String> args, {
  RecordingHttp? server,
  MemoryFileSystem? fileSystem,
  FakeTerminal? terminal,
  FakeClock? clock,
  Map<String, String>? environment,
  FakeProcessRunner? processRunner,
  FakeProgramFile? programFile,
  String programVersion = "2026.1101.5",
  String? releaseAsset = "things-linux-arm64",
  String? tz = "UTC",
}) async {
  // A command that needs a zone gets [tz] unless the test passes its own --tz, so no test depends on the zone of the
  // machine. Pass null to run without one.
  if (tz != null && args.isNotEmpty && zoneCommands.contains(args.first) && !args.contains("--tz")) args = <String>[...args, "--tz", tz];
  final FakeTerminal usedTerminal = terminal ?? FakeTerminal();
  int idCounter = 0;
  int documentCounter = 0;
  final RecordingHttp usedHttp = server ?? RecordingHttp((http.Request request) async => throw StateError("Unexpected request: ${request.url}"));
  final CliContext context = CliContext(
    environment: environment ?? <String, String>{"HOME": "/home/test"},
    isWindows: false,
    fileSystem: fileSystem ?? MemoryFileSystem(),
    terminal: usedTerminal,
    httpClient: usedHttp.client,
    now: (clock ?? FakeClock(DateTime.utc(2026, 1, 1, 12))).now,
    newId: () => "creation-id-${++idCounter}",
    newDocumentId: () => "new-doc-${++documentCounter}",
    processRunner: processRunner ?? FakeProcessRunner(),
    programFile: programFile ?? FakeProgramFile(<int>[]),
    programPath: fakeProgramPath,
    programVersion: programVersion,
    releaseRepository: "owner/things",
    releaseAsset: releaseAsset,
  );
  final int exitCode = await runCli(args, context);
  return CliRun(exitCode, usedTerminal);
}

/// A context with fakes for every outside dependency, for tests that only build the command tree.
CliContext testContext() => CliContext(
  environment: <String, String>{"HOME": "/home/test"},
  isWindows: false,
  fileSystem: MemoryFileSystem(),
  terminal: FakeTerminal(),
  httpClient: RecordingHttp((http.Request request) async => throw StateError("Unexpected request: ${request.url}")).client,
  now: FakeClock(DateTime.utc(2026, 1, 1, 12)).now,
  newId: () => "creation-id",
  newDocumentId: () => "new-doc",
  processRunner: FakeProcessRunner(),
  programFile: FakeProgramFile(<int>[]),
  programPath: fakeProgramPath,
  programVersion: "2026.1101.5",
  releaseRepository: "owner/things",
  releaseAsset: "things-linux-arm64",
);
