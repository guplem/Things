import "dart:convert";

import "package:things_cli/src/agent_skill/agent_skill_files.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";

/// The file in the configuration folder that lists the skill folders that `agent-skill --out` wrote.
const String skillFoldersFile = "agent-skills.json";

class AgentSkillCommand extends ThingsCommand {
  AgentSkillCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addOption("out", valueHelp: "folder", help: "The skill folder to write, for example <vault>/.eva/skills/things. The folder is remembered.")
      ..addFlag(
        "refresh",
        negatable: false,
        help: "Rewrite every skill folder that --out wrote with this configuration folder (see --config-dir). `things update` runs it.",
      );
  }

  @override
  String get name => "agent-skill";

  // Never loads the person's Things, so it needs no zone. It writes the skill files only.
  @override
  bool get needsTimeZone => false;

  @override
  String get description =>
      "Write the skill that teaches an AI assistant to use this program. It always matches this version. "
      "`things update` rewrites the folders that it wrote.";

  String get _registryPath => "$configDir${context.pathSeparator}$skillFoldersFile";

  @override
  Future<CommandOutput> execute() async {
    final String? out = argResults!.option("out");
    final bool refresh = argResults!.flag("refresh");
    if ((out == null || out.isEmpty) == !refresh) {
      throw const CliException(ErrorCode.usage, "Pass --out with the skill folder to write, or --refresh.", exitCode: 64);
    }
    return refresh ? _refresh() : _write(out!);
  }

  CommandOutput _write(String out) {
    final String folder = _withoutTrailingSeparator(out);
    _writeSkill(folder);
    final String absolute = context.fileSystem.absolutePath(folder);
    final List<String> folders = _rememberedFolders();
    if (!folders.contains(absolute)) {
      context.fileSystem.writePrivateString(
        _registryPath,
        jsonEncode(<String, Object?>{
          "folders": <String>[...folders, absolute],
        }),
      );
    }
    return CommandOutput(json: <String, Object?>{"path": folder, "files": agentSkillFiles.keys.toList()}, text: "Wrote the Things skill to $folder.");
  }

  CommandOutput _refresh() {
    final List<Map<String, Object?>> results = <Map<String, Object?>>[
      for (final String folder in _rememberedFolders())
        if (context.fileSystem.directoryExists(folder))
          <String, Object?>{"path": folder, "status": _writeSkillStatus(folder)}
        else
          // Keep it remembered: the folder can come back (a disk that is not mounted now). Say so instead.
          <String, Object?>{"path": folder, "status": "missing"},
    ];
    final String dir = configDir;
    final String text = results.isEmpty
        ? "No skill folder is remembered in $dir. Run `things agent-skill --out <folder>` once."
        : <String>[
            "Rewrote the skill folders remembered in $dir:",
            for (final Map<String, Object?> result in results)
              result["status"] == "written" ? "  ${result["path"]}" : "  ${result["path"]} (skipped: the folder no longer exists)",
            "This covers only that configuration folder. For another assistant, run this command with --config-dir <its folder>.",
          ].join("\n");
    return CommandOutput(json: <String, Object?>{"configDir": dir, "folders": results}, text: text);
  }

  String _writeSkillStatus(String folder) {
    _writeSkill(folder);
    return "written";
  }

  // The default permissions let the assistant (which can run as another program) read the files.
  void _writeSkill(String folder) {
    for (final MapEntry<String, String> file in agentSkillFiles.entries) {
      context.fileSystem.writePublicString("$folder${context.pathSeparator}${file.key}", file.value);
    }
  }

  List<String> _rememberedFolders() {
    final String? contents = context.fileSystem.readString(_registryPath);
    if (contents == null) return <String>[];
    try {
      final Object? folders = (jsonDecode(contents) as Map<String, Object?>)["folders"];
      return (folders! as List<Object?>).cast<String>();
    } on Object {
      throw CliException(
        ErrorCode.configInvalid,
        "The file $_registryPath is not valid. Delete it, then run `things agent-skill --out <folder>` again.",
      );
    }
  }

  static String _withoutTrailingSeparator(String path) => path.endsWith("/") || path.endsWith(r"\") ? path.substring(0, path.length - 1) : path;
}
