import "dart:convert";
import "dart:io";

import "package:args/command_runner.dart";
import "package:test/test.dart";
import "package:things_cli/src/agent_skill/agent_skill_files.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/cli_runner.dart";
import "package:things_cli/src/commands/edit_command.dart";
import "package:things_cli/src/things/thing_view.dart";
import "package:things_core/things_core.dart";

import "support/fakes.dart";

/// The skill in the repository: the one source of truth of the skill text.
const String skillPath = "agent_skill/things/SKILL.md";

void main() {
  final String skill = File(skillPath).readAsStringSync();

  test("the program's copy of the skill equals the file in the repository", () {
    expect(agentSkillFiles, <String, String>{
      "SKILL.md": skill,
    }, reason: "Run `dart run tool/embed_agent_skill.dart` from packages/things_cli after you change $skillPath.");
  });

  test("the skill has the name and description front matter that skill loaders read", () {
    expect(skill, startsWith("---\nname: things\ndescription: "));
  });

  test("'What should I do now?' starts a session like the app, then makes the pick active without a question", () {
    final int start = skill.indexOf('## "What should I do now?"');
    final String section = skill.substring(start, skill.indexOf("\n## ", start + 1));
    // The order of the app's session start flow (things/lib/module/user/session_start.dart).
    final List<String> steps = <String>[
      "**Groups.**",
      "**Needs.**",
      "**Minimum importance.**",
      "**Session length.**",
      "things next --session-start --set-active",
    ];
    final List<int> positions = steps.map(section.indexOf).toList();
    expect(positions, everyElement(isNonNegative), reason: "$steps");
    expect(positions, orderedEquals(<int>[...positions]..sort()));
    for (final String option in <String>[
      "--prefer-group",
      "--avoid-group",
      "--avoidance",
      "--clear-unmet-needs",
      "--unmet-need",
      "--minimum-importance",
      "--session",
    ]) {
      expect(section, contains(option));
    }
    expect(section, isNot(contains("only after the person accepts")));
  });

  group("agent-skill", () {
    test("writes the skill files into --out, readable by other programs", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem();
      final CliRun result = await runThings(<String>["agent-skill", "--out", "/vault/.eva/skills/things", "--json"], fileSystem: fileSystem);

      expect(result.exitCode, 0, reason: result.err);
      expect(fileSystem.files["/vault/.eva/skills/things/SKILL.md"], skill);
      expect(fileSystem.publicPaths, <String>{"/vault/.eva/skills/things/SKILL.md"});
      expect(jsonDecode(result.out), <String, Object?>{
        "path": "/vault/.eva/skills/things",
        "files": <Object?>["SKILL.md"],
      });
    });

    test("needs no login", () async {
      final CliRun result = await runThings(<String>["agent-skill", "--out", "/tmp/skill", "--json"]);
      expect(result.exitCode, 0, reason: result.err);
    });

    test("needs --out or --refresh, but not both", () async {
      expect((await runThings(<String>["agent-skill", "--json"])).exitCode, 64);
      expect((await runThings(<String>["agent-skill", "--out", "/a", "--refresh", "--json"])).exitCode, 64);
    });

    group("remembered folders", () {
      const String configDir = "/assistant/things";
      const String registry = "$configDir/agent-skills.json";

      List<Object?> remembered(MemoryFileSystem fileSystem) =>
          (jsonDecode(fileSystem.files[registry]!) as Map<String, Object?>)["folders"]! as List<Object?>;

      test("--out remembers the folder, as an absolute path, in the configuration folder in use, once", () async {
        final MemoryFileSystem fileSystem = MemoryFileSystem();
        await runThings(<String>["agent-skill", "--out", "skills/things", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        await runThings(<String>["agent-skill", "--out", "/vault/skills/things/", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        await runThings(<String>["agent-skill", "--out", "/vault/skills/things", "--config-dir", configDir, "--json"], fileSystem: fileSystem);

        expect(remembered(fileSystem), <Object?>["$fakeWorkingDirectory/skills/things", "/vault/skills/things"]);
        expect(fileSystem.privatePaths, contains(registry));
      });

      test("--refresh rewrites every remembered folder with this version's skill, and reports a folder that no longer exists", () async {
        final MemoryFileSystem fileSystem = MemoryFileSystem();
        await runThings(<String>["agent-skill", "--out", "/vault/a", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        await runThings(<String>["agent-skill", "--out", "/vault/b", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        fileSystem.files["/vault/a/SKILL.md"] = "old skill";
        fileSystem.files.remove("/vault/b/SKILL.md");

        final CliRun result = await runThings(<String>["agent-skill", "--refresh", "--config-dir", configDir, "--json"], fileSystem: fileSystem);

        expect(result.exitCode, 0, reason: result.err);
        expect(fileSystem.files["/vault/a/SKILL.md"], skill);
        expect(fileSystem.files.containsKey("/vault/b/SKILL.md"), isFalse);
        expect(jsonDecode(result.out), <String, Object?>{
          "configDir": configDir,
          "folders": <Object?>[
            <String, Object?>{"path": "/vault/a", "status": "written"},
            <String, Object?>{"path": "/vault/b", "status": "missing"},
          ],
        });
        // A folder that is gone stays remembered: it can come back (a disk that is not mounted now).
        expect(remembered(fileSystem), <Object?>["/vault/a", "/vault/b"]);
        final CliRun text = await runThings(<String>["agent-skill", "--refresh", "--config-dir", configDir], fileSystem: fileSystem);
        expect(text.out, allOf(contains("/vault/b"), contains("no longer exists"), contains(configDir), contains("--config-dir")));
      });

      test("--refresh covers only the configuration folder in use", () async {
        final MemoryFileSystem fileSystem = MemoryFileSystem();
        await runThings(<String>["agent-skill", "--out", "/vault/a", "--config-dir", "/other/things", "--json"], fileSystem: fileSystem);
        final CliRun result = await runThings(<String>["agent-skill", "--refresh", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        expect((jsonDecode(result.out) as Map<String, Object?>)["folders"], isEmpty);
        expect(
          (await runThings(<String>["agent-skill", "--refresh", "--config-dir", configDir], fileSystem: fileSystem)).out,
          contains("No skill folder"),
        );
      });

      test("--refresh refuses an unreadable list of folders with config_invalid", () async {
        final MemoryFileSystem fileSystem = MemoryFileSystem()..files[registry] = "not json";
        final CliRun result = await runThings(<String>["agent-skill", "--refresh", "--config-dir", configDir, "--json"], fileSystem: fileSystem);
        expect((jsonDecode(result.err) as Map<String, Object?>)["error"], containsPair("code", "config_invalid"));
      });
    });
  });

  group("every name in the skill exists in the program", () {
    final CommandRunner<int> runner = ThingsRunner(testContext(), json: false);

    test("commands", () {
      final Set<String> mentioned = RegExp(r"`things ([a-z][a-z-]*)").allMatches(skill).map((RegExpMatch m) => m[1]!).toSet();
      expect(mentioned, isNotEmpty);
      expect(runner.commands.keys.toSet(), containsAll(mentioned));
    });

    test("subcommands", () {
      final Iterable<RegExpMatch> uses = RegExp(r"`things ([a-z][a-z-]*) ([a-z][a-z-]*)").allMatches(skill);
      for (final RegExpMatch use in uses) {
        final Command<int>? parent = runner.commands[use[1]!];
        if (parent == null || parent.subcommands.isEmpty) continue;
        expect(parent.subcommands.keys, contains(use[2]), reason: "`things ${use[1]} ${use[2]}`");
      }
    });

    test("options", () {
      final Set<String> known = <String>{
        ...runner.argParser.options.keys,
        for (final Command<int> command in _allCommands(runner.commands.values)) ...command.argParser.options.keys,
      };
      final Set<String> mentioned = RegExp(r"--([a-z][a-z-]*)").allMatches(skill).map((RegExpMatch m) => m[1]!).toSet();
      expect(mentioned, isNotEmpty);
      expect(known, containsAll(mentioned));
    });

    test("states, listed in full", () {
      final String line = skill.split("\n").firstWhere((String l) => l.startsWith("- States for `--state`:")).split(". ").first;
      expect(_backticked(line).skip(1).toSet(), ThingStateFilter.values.map((ThingStateFilter f) => f.option).toSet());
    });

    test("importance levels, listed in full", () {
      final String line = skill.split("\n").firstWhere((String l) => l.contains("`--importance` with a level name"));
      expect(
        _backticked(line).where((String word) => !word.startsWith("--")).toSet(),
        ImportanceLevel.values.map((ImportanceLevel l) => l.name).toSet(),
      );
    });

    test("values of --clear, listed in full", () {
      final String line = skill.split("\n").firstWhere((String l) => l.contains("pass `--clear` with one or more of:"));
      expect(_backticked(line).where((String word) => !word.startsWith("--")).toSet(), clearableFields.toSet());
    });

    test("error codes", () {
      final String errors = skill.substring(skill.indexOf("## Errors"));
      final Set<String> mentioned = _backticked(errors).where((String word) => RegExp(r"^[a-z]+(_[a-z]+)+$|^[a-z]+$").hasMatch(word)).toSet();
      expect(mentioned, isNotEmpty);
      expect(ErrorCode.all, containsAll(mentioned));
    });
  });
}

Iterable<Command<int>> _allCommands(Iterable<Command<int>> commands) =>
    commands.expand((Command<int> c) => <Command<int>>[c, ..._allCommands(c.subcommands.values)]);

List<String> _backticked(String text) => RegExp(r"`([^`]+)`").allMatches(text).map((RegExpMatch m) => m[1]!).toList();
