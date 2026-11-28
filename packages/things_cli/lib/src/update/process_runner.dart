import "dart:io";

/// What a finished program printed and returned.
class ProcessOutput {
  const ProcessOutput({required this.exitCode, required this.stdout, required this.stderr});

  final int exitCode;

  /// The raw bytes, because `gh release download --output -` writes a binary to stdout.
  final List<int> stdout;
  final String stderr;

  String get stdoutText => String.fromCharCodes(stdout);
}

/// Runs another program. Tests replace it with a fake.
abstract interface class ProcessRunner {
  /// Runs [executable] with [arguments] and waits for it. Returns null when the program is not installed.
  Future<ProcessOutput?> run(String executable, List<String> arguments);
}

/// Runs real programs, never through a shell, so no argument is ever interpreted.
class LocalProcessRunner implements ProcessRunner {
  const LocalProcessRunner();

  @override
  Future<ProcessOutput?> run(String executable, List<String> arguments) async {
    try {
      final ProcessResult result = await Process.run(executable, arguments, stdoutEncoding: null);
      return ProcessOutput(exitCode: result.exitCode, stdout: result.stdout as List<int>, stderr: result.stderr.toString());
    } on ProcessException {
      return null;
    }
  }
}
