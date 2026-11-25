import "dart:convert";
import "dart:io";

/// The terminal that the CLI reads from and writes to. Tests replace it with a scripted fake.
abstract interface class Terminal {
  /// Whether stdin is an interactive terminal, so the CLI can ask questions.
  bool get hasTerminal;

  /// Writes one line to stdout. With `--json`, stdout gets the JSON document and nothing else.
  void writeOut(String text);

  /// Writes one line to stderr.
  void writeErr(String text);

  /// Shows [label] on stderr and reads one line. With [hidden], the terminal does not echo what the person types.
  /// Returns null at the end of input.
  String? prompt(String label, {bool hidden = false});

  /// Reads all of stdin.
  Future<String> readAllStdin();
}

/// The terminal of the running process.
class ProcessTerminal implements Terminal {
  const ProcessTerminal();

  @override
  bool get hasTerminal => stdin.hasTerminal;

  @override
  void writeOut(String text) => stdout.writeln(text);

  @override
  void writeErr(String text) => stderr.writeln(text);

  @override
  String? prompt(String label, {bool hidden = false}) {
    stderr.write(label);
    if (!hidden) return stdin.readLineSync();
    stdin.echoMode = false;
    try {
      return stdin.readLineSync();
    } finally {
      stdin.echoMode = true;
      // The Enter key of the person was not echoed, so end the prompt line here.
      stderr.writeln();
    }
  }

  @override
  Future<String> readAllStdin() => stdin.transform(utf8.decoder).join();
}
