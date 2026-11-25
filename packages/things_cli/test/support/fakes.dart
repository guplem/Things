import "dart:collection";

import "package:http/http.dart" as http;
import "package:http/testing.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/system/file_system.dart";
import "package:things_cli/src/system/terminal.dart";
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
}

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
}) async {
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
);
