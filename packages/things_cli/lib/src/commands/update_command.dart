import "dart:convert";
import "dart:io";

import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/update/process_runner.dart";
import "package:things_cli/src/update/release_download.dart";

class UpdateCommand extends ThingsCommand {
  UpdateCommand(super.context, {required super.jsonMode}) {
    argParser
      ..addFlag("check", negatable: false, help: "Only say whether a newer version exists. Install nothing.")
      ..addOption("version", valueHelp: "version", help: "Install this version (2026.1125.12 or cli-v2026.1125.12), also an older one.")
      ..addOption(
        "repo",
        valueHelp: "owner/name",
        help: "The GitHub repository that publishes the releases. Default: the one that built this program.",
      )
      ..addOption(
        "base-url",
        valueHelp: "url",
        help: "A folder URL that holds the binaries and checksums.txt, instead of GitHub (a mirror, or a test).",
      );
  }

  @override
  String get name => "update";

  // Never loads the person's Things, so it needs no zone. It replaces the program only.
  @override
  bool get needsTimeZone => false;

  @override
  String get description =>
      "Install the newest release of this program over itself, then rewrite the remembered skill folders of this configuration. "
      "Pass --check to only check.";

  @override
  Future<CommandOutput> execute() async {
    if (context.programVersion == "dev") {
      throw const CliException(
        ErrorCode.devBuild,
        "This is a development build (version dev), so it cannot update itself. Install a release with the install script: "
        "see \"Install\" in packages/things_cli/README.md.",
      );
    }
    final String? asset = context.releaseAsset;
    if (asset == null) {
      throw const CliException(
        ErrorCode.unsupportedPlatform,
        "The releases have no binary for this OS and architecture. Build the program from source: see packages/things_cli/README.md.",
      );
    }
    final bool checkOnly = argResults!.flag("check");
    final String? baseUrl = argResults!.option("base-url");
    final String? versionOption = argResults!.option("version");
    final String? repoOption = argResults!.option("repo");
    if (baseUrl != null && (versionOption != null || repoOption != null)) usageException("--base-url cannot be combined with --version or --repo.");
    // These values reach a URL and the arguments of gh, so check them before any use.
    if (versionOption != null && !isValidVersion(versionOfTag(versionOption))) {
      usageException("--version must be a release version, for example 2026.1125.12 or cli-v2026.1125.12.");
    }
    if (repoOption != null && !isValidRepository(repoOption)) usageException("--repo must be a GitHub repository in the form owner/name.");
    if (baseUrl != null) _checkBaseUrl(baseUrl);
    final String current = context.programVersion;
    // On Windows, an earlier update leaves the old program aside while it still runs; delete it now.
    if (!checkOnly) context.programFile.cleanUp(context.programPath);

    if (baseUrl != null) {
      // A folder of binaries has no version list, so the program is up to date when it is that very binary.
      final ReleaseFiles? files = await downloadFolder(context.httpClient, baseUrl, asset);
      if (files == null) throw CliException(ErrorCode.downloadFailed, "The download of $asset or checksums.txt from $baseUrl failed.");
      final bool upToDate = expectedChecksum(files.checksums, asset) == sha256Hex(context.programFile.read(context.programPath));
      if (checkOnly) return _checkOutput(current: current, latest: null, available: !upToDate);
      if (upToDate) return _upToDate(current);
      return _install(files, asset, fallbackVersion: null);
    }

    final GitHubReleases releases = GitHubReleases(
      httpClient: context.httpClient,
      processRunner: context.processRunner,
      repository: repoOption ?? context.releaseRepository,
      asset: asset,
    );
    final String tag = versionOption == null ? await releases.latestTag() : "$releaseTagPrefix${versionOfTag(versionOption)}";
    final String target = versionOfTag(tag);
    if (checkOnly) return _checkOutput(current: current, latest: target, available: compareVersions(target, current) > 0);
    // An explicit --version may go back to an older release; without it, only a newer one is installed.
    if (versionOption == null ? compareVersions(target, current) <= 0 : target == current) return _upToDate(current);
    return _install(await releases.download(tag), asset, fallbackVersion: target);
  }

  // Over plain http, anyone on the way could replace both the binary and its checksum: the same rule as `login --instance`.
  void _checkBaseUrl(String baseUrl) {
    final Uri? uri = Uri.tryParse(baseUrl);
    final bool local = uri != null && uri.scheme == "http" && (uri.host == "localhost" || uri.host == "127.0.0.1");
    if (uri == null || uri.host.isEmpty || (uri.scheme != "https" && !local)) {
      usageException(
        "--base-url must use https: over plain http, anyone on the way can replace both the binary and its checksum. "
        "Plain http works only for localhost and 127.0.0.1.",
      );
    }
  }

  CommandOutput _checkOutput({required String current, required String? latest, required bool available}) => CommandOutput(
    json: <String, Object?>{"current": current, "latest": latest, "updateAvailable": available},
    text: available
        ? "A newer version is available${latest == null ? "" : ": $latest"} (you have $current). Run `things update` to install it."
        : "things $current is up to date.",
  );

  CommandOutput _upToDate(String current) => CommandOutput(
    json: <String, Object?>{"previous": current, "installed": current, "updated": false, "path": context.programPath},
    text: "things $current is up to date. Nothing changed.",
  );

  Future<CommandOutput> _install(ReleaseFiles files, String asset, {required String? fallbackVersion}) async {
    verifyChecksum(files, asset);
    final String path = context.programPath;
    try {
      context.programFile.replace(path, files.binary);
    } on FileSystemException catch (e) {
      final String folder = File(path).parent.path;
      throw CliException(
        ErrorCode.installDirNotWritable,
        "Cannot replace $path: this user cannot write in $folder (${e.osError?.message ?? e.message}). The program did not change. "
        "Run `things update` as the user who installed it, or install it into a folder that you own with the install script. Never use sudo for it.",
      );
    }

    // Ask the new program, so the output shows what really runs from now on.
    final ProcessOutput? version = await context.processRunner.run(path, <String>["--version"]);
    final String printed = version != null && version.exitCode == 0 ? version.stdoutText.trim() : "";
    final String installed = printed.startsWith("things ") ? printed.substring("things ".length) : (fallbackVersion ?? "unknown");

    final ({String? configDir, List<Object?>? skills, String? error}) refresh = await _refreshSkills(path);
    final String previous = context.programVersion;
    final StringBuffer text = StringBuffer("Updated things from $previous to $installed.\n");
    if (refresh.skills != null) {
      text.writeln(
        refresh.skills!.isEmpty
            ? "No skill folder is remembered in ${refresh.configDir}."
            : "Rewrote the skill folders remembered in ${refresh.configDir}:",
      );
      for (final Object? folder in refresh.skills!) {
        final Map<String, Object?> entry = folder! as Map<String, Object?>;
        text.writeln("  ${entry["path"]} (${entry["status"]})");
      }
      text.write("This covers only that configuration folder. For another assistant, run `things agent-skill --refresh --config-dir <its folder>`.");
    } else {
      text.write(refresh.error);
    }
    return CommandOutput(
      json: <String, Object?>{
        "previous": previous,
        "installed": installed,
        "updated": true,
        "path": path,
        "configDir": refresh.configDir,
        "skills": refresh.skills,
        "skillsError": ?refresh.error,
      },
      text: text.toString(),
    );
  }

  // The skills must come from the new program: this running process still holds the old skill text.
  Future<({String? configDir, List<Object?>? skills, String? error})> _refreshSkills(String program) async {
    const String failed = "The new program could not refresh the skills. Run `things agent-skill --refresh` yourself.";
    final String dir;
    try {
      dir = configDir;
    } on CliException {
      return (configDir: null, skills: null, error: failed);
    }
    final ProcessOutput? result = await context.processRunner.run(program, <String>["agent-skill", "--refresh", "--config-dir", dir, "--json"]);
    if (result == null || result.exitCode != 0) return (configDir: dir, skills: null, error: failed);
    try {
      final Object? folders = (jsonDecode(result.stdoutText) as Map<String, Object?>)["folders"];
      if (folders is List<Object?>) return (configDir: dir, skills: folders, error: null);
    } on FormatException {
      // Falls through to the error below.
    }
    return (configDir: dir, skills: null, error: failed);
  }
}
