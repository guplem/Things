import "dart:convert";

import "package:args/args.dart";
import "package:args/command_runner.dart";
import "package:things_cli/src/cli_context.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/active_command.dart";
import "package:things_cli/src/commands/agent_skill_command.dart";
import "package:things_cli/src/commands/allow_list_command.dart";
import "package:things_cli/src/commands/add_command.dart";
import "package:things_cli/src/commands/complete_command.dart";
import "package:things_cli/src/commands/edit_command.dart";
import "package:things_cli/src/commands/group_command.dart";
import "package:things_cli/src/commands/groups_command.dart";
import "package:things_cli/src/commands/list_command.dart";
import "package:things_cli/src/commands/login_command.dart";
import "package:things_cli/src/commands/logout_command.dart";
import "package:things_cli/src/commands/move_command.dart";
import "package:things_cli/src/commands/next_command.dart";
import "package:things_cli/src/commands/reject_command.dart";
import "package:things_cli/src/commands/settings_command.dart";
import "package:things_cli/src/commands/show_command.dart";
import "package:things_cli/src/commands/snapshot_command.dart";
import "package:things_cli/src/commands/thing_lifecycle_commands.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/commands/update_command.dart";
import "package:things_cli/src/commands/whoami_command.dart";
import "package:things_cli/src/version.dart";

/// The exit code for a wrong command line, from the BSD `sysexits.h` convention.
const int usageExitCode = 64;

/// Runs `things` with [arguments] and returns the exit code.
Future<int> runCli(List<String> arguments, CliContext context) async {
  // Errors can happen before the parser runs, so read the flag from the raw arguments.
  final bool json = arguments.contains("--json");
  try {
    _rejectPasswordArgument(arguments);
    return await ThingsRunner(context, json: json).run(arguments) ?? 0;
  } on UsageException catch (e) {
    return _reportError(
      context,
      CliException(ErrorCode.usage, e.message, exitCode: usageExitCode),
      json: json,
      usage: e.usage,
    );
  } on CliException catch (e) {
    return _reportError(context, e, json: json);
  } on Object catch (e) {
    // Print only the type: the text of an unknown error can hold a request URL or a token.
    return _reportError(context, CliException(ErrorCode.internal, "Unexpected error (${e.runtimeType})."), json: json);
  }
}

// A password on the command line ends up in the shell history and the process list, so refuse it with a clear hint.
void _rejectPasswordArgument(List<String> arguments) {
  for (final String argument in arguments) {
    if (argument == "--password" || argument.startsWith("--password=")) {
      throw const CliException(
        ErrorCode.usage,
        "The CLI never takes the password as an argument. Type it when asked, or pipe it with --password-stdin.",
        exitCode: usageExitCode,
      );
    }
  }
}

int _reportError(CliContext context, CliException error, {required bool json, String? usage}) {
  if (json) {
    context.terminal.writeErr(
      jsonEncode(<String, Object?>{
        "error": <String, Object?>{
          "code": error.code,
          "message": error.message,
          // A details key can never replace the stable code or the message.
          for (final MapEntry<String, Object?> detail in error.details.entries)
            if (detail.key != "code" && detail.key != "message") detail.key: detail.value,
        },
      }),
    );
  } else {
    context.terminal.writeErr("Error: ${error.message}${usage == null ? "" : "\n\n$usage"}");
  }
  return error.exitCode;
}

/// The `things` command tree. [runCli] runs it; tests read its commands and options.
class ThingsRunner extends CommandRunner<int> {
  ThingsRunner(this.context, {required this.json})
    : super("things", "Use your Things from a terminal: things to do, habits, reminders, ideas, and things to enjoy some day.") {
    addCommonOptions(argParser);
    argParser.addFlag("version", negatable: false, help: "Print the version of things.");
    addCommand(LoginCommand(context, jsonMode: json));
    addCommand(LogoutCommand(context, jsonMode: json));
    addCommand(WhoamiCommand(context, jsonMode: json));
    addCommand(GroupsCommand(context, jsonMode: json));
    addCommand(GroupCommand(context, jsonMode: json));
    addCommand(AllowListCommand(context, jsonMode: json));
    addCommand(ListCommand(context, jsonMode: json));
    addCommand(ShowCommand(context, jsonMode: json));
    addCommand(NextCommand(context, jsonMode: json));
    addCommand(ActiveCommand(context, jsonMode: json));
    addCommand(AddCommand(context, jsonMode: json));
    addCommand(CompleteCommand(context, jsonMode: json));
    addCommand(EditCommand(context, jsonMode: json));
    addCommand(MoveCommand(context, jsonMode: json));
    addCommand(RejectCommand(context, jsonMode: json));
    addCommand(UncompleteCommand(context, jsonMode: json));
    addCommand(RestoreCommand(context, jsonMode: json));
    addCommand(PurgeCommand(context, jsonMode: json));
    addCommand(SettingsCommand(context, jsonMode: json));
    addCommand(SnapshotCommand(context, jsonMode: json));
    addCommand(AgentSkillCommand(context, jsonMode: json));
    addCommand(UpdateCommand(context, jsonMode: json));
  }

  final CliContext context;
  final bool json;

  @override
  void printUsage() => printHelp(context.terminal, usage, json: json);

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    if (topLevelResults.flag("version")) {
      context.terminal.writeOut(json ? jsonEncode(<String, Object?>{"version": cliVersion}) : "things $cliVersion");
      return 0;
    }
    return super.runCommand(topLevelResults);
  }
}
