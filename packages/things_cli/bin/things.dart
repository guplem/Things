import "dart:io";

import "package:things_cli/src/cli_context.dart";
import "package:things_cli/things_cli.dart";

Future<void> main(List<String> arguments) async {
  final CliContext context = CliContext.system();
  try {
    // Set exitCode instead of calling exit(): exit() can drop output that stdout has not flushed to a pipe yet.
    exitCode = await runCli(arguments, context);
  } finally {
    context.httpClient.close();
  }
}
