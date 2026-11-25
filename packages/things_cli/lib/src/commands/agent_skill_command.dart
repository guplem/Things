import "package:things_cli/src/agent_skill/agent_skill_files.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";

class AgentSkillCommand extends ThingsCommand {
  AgentSkillCommand(super.context, {required super.jsonMode}) {
    argParser.addOption("out", valueHelp: "folder", help: "The skill folder to write, for example <vault>/.eva/skills/things. Required.");
  }

  @override
  String get name => "agent-skill";

  @override
  String get description =>
      "Write the skill that teaches an AI assistant to use this program. It always matches this version. Run it again after an update.";

  @override
  Future<CommandOutput> execute() async {
    final String? out = argResults!.option("out");
    if (out == null || out.isEmpty) throw const CliException(ErrorCode.usage, "Pass --out with the skill folder to write.", exitCode: 64);
    final String folder = out.endsWith("/") || out.endsWith(r"\") ? out.substring(0, out.length - 1) : out;

    // The default permissions let the assistant (which can run as another program) read the files.
    for (final MapEntry<String, String> file in agentSkillFiles.entries) {
      context.fileSystem.writePublicString("$folder${context.pathSeparator}${file.key}", file.value);
    }
    return CommandOutput(json: <String, Object?>{"path": folder, "files": agentSkillFiles.keys.toList()}, text: "Wrote the Things skill to $folder.");
  }
}
