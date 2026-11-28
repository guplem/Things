import "package:crypto/crypto.dart";
import "package:http/http.dart" as http;
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/update/process_runner.dart";

/// The two files of a release that an update needs.
class ReleaseFiles {
  const ReleaseFiles({required this.binary, required this.checksums});

  final List<int> binary;

  /// The text of `checksums.txt`: one `<sha256>  <file name>` line per binary, as `sha256sum` writes it.
  final String checksums;
}

/// The prefix of the release tags of the CLI (`cli-v2026.1125.12`).
const String releaseTagPrefix = "cli-v";

/// [version] without the tag prefix, so both `2026.1125.12` and `cli-v2026.1125.12` work.
String versionOfTag(String version) => version.startsWith(releaseTagPrefix) ? version.substring(releaseTagPrefix.length) : version;

/// Whether [version] has the form that the release workflow writes: digits and dots (`2026.1125.12`).
///
/// A version reaches a URL path and the arguments of `gh`, so nothing else may pass: no `/`, no `..`, no leading `-`.
bool isValidVersion(String version) => RegExp(r"^\d+(\.\d+)*$").hasMatch(version);

/// [tag] when it is `cli-v` followed by a valid version, otherwise null.
String? validTag(String tag) => tag.startsWith(releaseTagPrefix) && isValidVersion(tag.substring(releaseTagPrefix.length)) ? tag : null;

/// Whether [repository] is `owner/name` with the characters that GitHub allows. Neither part may start with `-`, so
/// `gh` can never read the value as an option.
bool isValidRepository(String repository) {
  final RegExpMatch? match = RegExp(r"^[A-Za-z0-9][A-Za-z0-9-]*/([A-Za-z0-9_.][A-Za-z0-9_.-]*)$").firstMatch(repository);
  return match != null && match[1] != "." && match[1] != "..";
}

/// Compares two release versions part by part, as numbers (`2026.1120.10` is newer than `2026.1120.9`).
int compareVersions(String a, String b) {
  final List<String> left = a.split(".");
  final List<String> right = b.split(".");
  for (int i = 0; i < left.length || i < right.length; i++) {
    final String x = i < left.length ? left[i] : "0";
    final String y = i < right.length ? right[i] : "0";
    final int? nx = int.tryParse(x);
    final int? ny = int.tryParse(y);
    final int byPart = nx != null && ny != null ? nx.compareTo(ny) : x.compareTo(y);
    if (byPart != 0) return byPart;
  }
  return 0;
}

/// The SHA-256 of [bytes] in lower-case hex, as `sha256sum` prints it.
String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

/// The checksum that [checksums] gives for [asset], or null when it has no line for it.
/// Like install.sh, it accepts the `*name` form that `sha256sum --binary` writes.
String? expectedChecksum(String checksums, String asset) {
  for (final String line in checksums.split("\n")) {
    final List<String> parts = line.trim().split(RegExp(r"\s+"));
    if (parts.length == 2 && (parts[1] == asset || parts[1] == "*$asset")) return parts[0].toLowerCase();
  }
  return null;
}

/// Checks [files] against their own `checksums.txt`. Throws `checksum_mismatch` when the binary is not the one listed.
void verifyChecksum(ReleaseFiles files, String asset) {
  final String? expected = expectedChecksum(files.checksums, asset);
  if (expected == null) throw CliException(ErrorCode.checksumMismatch, "checksums.txt has no line for $asset. Nothing was installed.");
  final String actual = sha256Hex(files.binary);
  if (actual != expected) {
    throw CliException(ErrorCode.checksumMismatch, "The checksum of $asset does not match (expected $expected, got $actual). Nothing was installed.");
  }
}

/// Finds and downloads the releases of [repository] on GitHub, like install.sh and install.ps1.
///
/// It tries an anonymous download first. GitHub answers 404 to it for a private repository, so then it uses the GitHub CLI
/// (`gh`) when it is installed and logged in, with the person's own login. The CLI never handles a GitHub token itself.
class GitHubReleases {
  GitHubReleases({required this.httpClient, required this.processRunner, required this.repository, required this.asset});

  final http.Client httpClient;
  final ProcessRunner processRunner;
  final String repository;
  final String asset;
  Future<bool>? _gitHubCliReady;

  CliException get _notFound => CliException(
    ErrorCode.releaseNotFound,
    "Cannot find the release in $repository. Check the version and the repository. If the repository is private, install the "
    "GitHub CLI (https://cli.github.com) and run 'gh auth login', then run `things update` again.",
  );

  /// The tag of the newest release, for example `cli-v2026.1125.12`.
  Future<String> latestTag() async {
    // github.com/<repo>/releases/latest redirects to the tag of the newest release, with no API rate limit.
    final http.Request request = http.Request("GET", Uri.parse("https://github.com/$repository/releases/latest"))..followRedirects = false;
    final http.Response response = await _send(request);
    final String? location = response.headers["location"];
    if (response.statusCode >= 300 && response.statusCode < 400 && location != null) {
      final String? tag = validTag(Uri.parse(location).pathSegments.last);
      if (tag != null) return tag;
    }
    if (await _gitHubCli()) {
      final ProcessOutput? view = await processRunner.run("gh", <String>[
        "release",
        "view",
        "--repo",
        repository,
        "--json",
        "tagName",
        "--jq",
        ".tagName",
      ]);
      final String? tag = validTag(view?.stdoutText.trim() ?? "");
      if (view != null && view.exitCode == 0 && tag != null) return tag;
    }
    throw _notFound;
  }

  /// The binary of this platform and `checksums.txt` of the release [tag].
  Future<ReleaseFiles> download(String tag) async {
    final ReleaseFiles? public = await downloadFolder(httpClient, "https://github.com/$repository/releases/download/$tag", asset);
    if (public != null) return public;
    if (await _gitHubCli()) {
      final List<int>? binary = await _ghAsset(tag, asset);
      final List<int>? checksums = await _ghAsset(tag, "checksums.txt");
      if (binary != null && checksums != null) return ReleaseFiles(binary: binary, checksums: String.fromCharCodes(checksums));
    }
    throw _notFound;
  }

  Future<List<int>?> _ghAsset(String tag, String name) async {
    // --output - writes the one matching asset to stdout, so no temporary folder is needed.
    final ProcessOutput? result = await processRunner.run("gh", <String>[
      "release",
      "download",
      "--repo",
      repository,
      "--pattern",
      name,
      "--output",
      "-",
      // The tag is already a valid version, and `--` also stops gh from reading it as an option.
      "--",
      tag,
    ]);
    return result != null && result.exitCode == 0 && result.stdout.isNotEmpty ? result.stdout : null;
  }

  Future<bool> _gitHubCli() => _gitHubCliReady ??= () async {
    final ProcessOutput? status = await processRunner.run("gh", <String>["auth", "status"]);
    return status != null && status.exitCode == 0;
  }();

  Future<http.Response> _send(http.Request request) async {
    try {
      return await http.Response.fromStream(await httpClient.send(request));
    } on http.ClientException catch (e) {
      throw CliException(ErrorCode.network, "Cannot reach GitHub: ${e.message}");
    }
  }
}

/// Downloads [asset] and `checksums.txt` from the folder at [baseUrl], or returns null when either one is missing.
Future<ReleaseFiles?> downloadFolder(http.Client client, String baseUrl, String asset) async {
  final String folder = baseUrl.endsWith("/") ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
  try {
    final http.Response binary = await client.get(Uri.parse("$folder/$asset"));
    if (binary.statusCode != 200) return null;
    final http.Response checksums = await client.get(Uri.parse("$folder/checksums.txt"));
    if (checksums.statusCode != 200) return null;
    return ReleaseFiles(binary: binary.bodyBytes, checksums: checksums.body);
  } on http.ClientException catch (e) {
    throw CliException(ErrorCode.network, "Cannot download from $folder: ${e.message}");
  }
}
