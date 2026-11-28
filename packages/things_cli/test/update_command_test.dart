import "dart:convert";
import "dart:io";

import "package:crypto/crypto.dart";
import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/update/process_runner.dart";

import "support/fakes.dart";

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

const String repo = "https://github.com/owner/things";
const String latestTag = "cli-v2026.1120.9";
final List<int> newBinary = utf8.encode("new things binary");
final List<int> oldBinary = utf8.encode("old things binary");

String checksumsFor(List<int> binary, {String asset = "things-linux-arm64"}) =>
    "${sha256.convert(utf8.encode("x64 build"))}  things-linux-x64\n${sha256.convert(binary)}  $asset\n";

void main() {
  late Map<String, http.Response Function()> routes;
  late RecordingHttp server;
  late FakeProcessRunner processes;
  late FakeProgramFile program;

  setUp(() {
    routes = <String, http.Response Function()>{
      "$repo/releases/latest": () => http.Response("", 302, headers: <String, String>{"location": "$repo/releases/tag/$latestTag"}),
      "$repo/releases/download/$latestTag/things-linux-arm64": () => http.Response.bytes(newBinary, 200),
      "$repo/releases/download/$latestTag/checksums.txt": () => http.Response(checksumsFor(newBinary), 200),
    };
    server = RecordingHttp((http.Request request) async {
      final http.Response Function()? route = routes[request.url.toString()];
      return route == null ? http.Response("Not Found", 404) : route();
    });
    program = FakeProgramFile(oldBinary);
    // The new program answers --version, and rewrites the remembered skill folders.
    processes = FakeProcessRunner((String executable, List<String> arguments) {
      if (executable != fakeProgramPath) return null;
      if (arguments.first == "--version") return processOutput(stdout: "things 2026.1120.9\n");
      if (arguments.first == "agent-skill") {
        return processOutput(
          stdout: jsonEncode(<String, Object?>{
            "folders": <Object?>[
              <String, Object?>{"path": "/vault/.eva/skills/things", "status": "written"},
            ],
          }),
        );
      }
      return null;
    });
  });

  Future<CliRun> run(List<String> args, {String version = "2026.1101.5", String? asset = "things-linux-arm64"}) =>
      runThings(args, server: server, processRunner: processes, programFile: program, programVersion: version, releaseAsset: asset);

  List<String> requestedUrls() => server.requests.map((http.Request r) => r.url.toString()).toList();

  group("--check", () {
    test("says that a newer version exists, and downloads nothing", () async {
      final CliRun result = await run(<String>["update", "--check", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result), <String, Object?>{"current": "2026.1101.5", "latest": "2026.1120.9", "updateAvailable": true});
      expect(requestedUrls(), <String>["$repo/releases/latest"]);
      expect(server.requests.single.followRedirects, isFalse);
      expect(program.replacements, isEmpty);
    });

    test("says that the program is up to date when it runs the newest version", () async {
      final CliRun result = await run(<String>["update", "--check", "--json"], version: "2026.1120.9");
      expect(jsonOut(result)["updateAvailable"], isFalse);
      expect((await run(<String>["update", "--check"], version: "2026.1120.9")).out, contains("up to date"));
    });

    test("compares versions by number, not as text", () async {
      routes["$repo/releases/latest"] = () => http.Response("", 302, headers: <String, String>{"location": "$repo/releases/tag/cli-v2026.1120.10"});
      expect(jsonOut(await run(<String>["update", "--check", "--json"], version: "2026.1120.9"))["updateAvailable"], isTrue);
    });
  });

  group("update", () {
    test("downloads the binary for this platform, verifies it, replaces the program, and refreshes the skills", () async {
      final CliRun result = await run(<String>["update", "--json", "--config-dir", "/assistant/things"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(program.replacements, <List<int>>[newBinary]);
      expect(program.cleanUps, 1);
      expect(requestedUrls(), <String>[
        "$repo/releases/latest",
        "$repo/releases/download/$latestTag/things-linux-arm64",
        "$repo/releases/download/$latestTag/checksums.txt",
      ]);
      // The skill refresh runs in the new program, for the configuration folder that this call uses.
      expect(processes.calls, <List<String>>[
        <String>[fakeProgramPath, "--version"],
        <String>[fakeProgramPath, "agent-skill", "--refresh", "--config-dir", "/assistant/things", "--json"],
      ]);
      expect(jsonOut(result), <String, Object?>{
        "previous": "2026.1101.5",
        "installed": "2026.1120.9",
        "updated": true,
        "path": fakeProgramPath,
        "configDir": "/assistant/things",
        "skills": <Object?>[
          <String, Object?>{"path": "/vault/.eva/skills/things", "status": "written"},
        ],
      });
      final CliRun text = await run(<String>["update", "--config-dir", "/assistant/things"]);
      expect(text.out, allOf(contains("/vault/.eva/skills/things"), contains("/assistant/things"), contains("--config-dir")));
    });

    test("writes nothing when the program already runs the newest version", () async {
      final CliRun result = await run(<String>["update", "--json"], version: "2026.1120.9");

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["updated"], isFalse);
      expect(requestedUrls(), <String>["$repo/releases/latest"]);
      expect(program.replacements, isEmpty);
      expect(processes.calls, isEmpty);
      expect(program.cleanUps, 1, reason: "it still deletes what an earlier update left aside");
    });

    test("refuses a binary whose checksum does not match, and changes nothing", () async {
      routes["$repo/releases/download/$latestTag/things-linux-arm64"] = () => http.Response("tampered", 200);
      final CliRun result = await run(<String>["update", "--json"]);

      expect(result.exitCode, 1);
      expect(jsonError(result)["code"], "checksum_mismatch");
      expect(program.replacements, isEmpty);
      expect(processes.calls, isEmpty);
    });

    test("refuses a release whose checksums.txt has no line for this platform", () async {
      routes["$repo/releases/download/$latestTag/checksums.txt"] = () => http.Response(checksumsFor(newBinary, asset: "things-macos-arm64"), 200);
      expect(jsonError(await run(<String>["update", "--json"]))["code"], "checksum_mismatch");
      expect(program.replacements, isEmpty);
    });

    test("--version installs that version, with or without the cli-v prefix, also when it is older", () async {
      const String tag = "cli-v2026.1010.2";
      routes["$repo/releases/download/$tag/things-linux-arm64"] = () => http.Response.bytes(newBinary, 200);
      routes["$repo/releases/download/$tag/checksums.txt"] = () => http.Response(checksumsFor(newBinary), 200);

      expect((await run(<String>["update", "--version", "2026.1010.2", "--json"])).exitCode, 0);
      expect((await run(<String>["update", "--version", tag, "--json"])).exitCode, 0);
      expect(requestedUrls().where((String url) => url.contains("/latest")), isEmpty);
      expect(program.replacements, hasLength(2));
    });

    test("--repo installs from another repository", () async {
      routes = <String, http.Response Function()>{
        for (final MapEntry<String, http.Response Function()> e in routes.entries) e.key.replaceFirst("owner/things", "fork/things"): e.value,
      };
      routes["https://github.com/fork/things/releases/latest"] = () =>
          http.Response("", 302, headers: <String, String>{"location": "https://github.com/fork/things/releases/tag/$latestTag"});
      final CliRun result = await run(<String>["update", "--repo", "fork/things", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(requestedUrls(), everyElement(startsWith("https://github.com/fork/things/")));
    });

    test("says so, and changes nothing, when the program's folder is not writable", () async {
      program.failure = const FileSystemException("Permission denied", fakeProgramPath);
      final CliRun result = await run(<String>["update", "--json"]);

      expect(jsonError(result)["code"], "install_dir_not_writable");
      expect(jsonError(result)["message"], contains("/home/test/.local/bin"));
      expect(processes.calls, isEmpty);
    });

    test("reports the skills it could not refresh, and still succeeds: the new program is installed", () async {
      processes.handler = (String executable, List<String> arguments) =>
          arguments.first == "--version" ? processOutput(stdout: "things 2026.1120.9") : processOutput(exitCode: 1, stderr: "boom");
      final CliRun result = await run(<String>["update", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(jsonOut(result)["skills"], isNull);
      expect(jsonOut(result)["skillsError"], contains("agent-skill --refresh"));
    });
  });

  group("a private repository", () {
    setUp(() {
      // GitHub answers 404 to an anonymous request for a private repository.
      routes.clear();
    });

    void withGitHubCli({bool loggedIn = true}) {
      processes.handler = (String executable, List<String> arguments) {
        if (executable == fakeProgramPath) return processOutput(stdout: arguments.first == "--version" ? "things 2026.1120.9" : "{\"folders\": []}");
        if (executable != "gh") return null;
        return switch (arguments.take(2).join(" ")) {
          "auth status" => processOutput(exitCode: loggedIn ? 0 : 1),
          "release view" => processOutput(stdout: "$latestTag\n"),
          "release download" =>
            arguments.contains("checksums.txt") ? processOutput(stdout: checksumsFor(newBinary)) : processOutput(stdoutBytes: newBinary),
          _ => null,
        };
      };
    }

    test("falls back to the GitHub CLI of the person, logged in with their own account", () async {
      withGitHubCli();
      final CliRun result = await run(<String>["update", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(program.replacements, <List<int>>[newBinary]);
      final List<List<String>> ghCalls = processes.calls.where((List<String> c) => c.first == "gh").toList();
      expect(ghCalls, <List<String>>[
        <String>["gh", "auth", "status"],
        <String>["gh", "release", "view", "--repo", "owner/things", "--json", "tagName", "--jq", ".tagName"],
        <String>["gh", "release", "download", "--repo", "owner/things", "--pattern", "things-linux-arm64", "--output", "-", "--", latestTag],
        <String>["gh", "release", "download", "--repo", "owner/things", "--pattern", "checksums.txt", "--output", "-", "--", latestTag],
      ]);
    });

    test("--check works through the GitHub CLI too", () async {
      withGitHubCli();
      expect(jsonOut(await run(<String>["update", "--check", "--json"]))["latest"], "2026.1120.9");
      expect(program.replacements, isEmpty);
    });

    test("without the GitHub CLI, fails with release_not_found and the same hint as install.sh", () async {
      final CliRun result = await run(<String>["update", "--json"]);

      expect(jsonError(result)["code"], "release_not_found");
      expect(jsonError(result)["message"], allOf(contains("owner/things"), contains("gh auth login")));
      expect(program.replacements, isEmpty);
    });

    test("with the GitHub CLI logged out, fails the same way and downloads nothing through it", () async {
      withGitHubCli(loggedIn: false);
      expect(jsonError(await run(<String>["update", "--json"]))["code"], "release_not_found");
      expect(processes.calls.where((List<String> c) => c.length > 1 && c[1] == "release"), isEmpty);
    });
  });

  group("--base-url (a folder of binaries, as in the install smoke test)", () {
    const String base = "http://127.0.0.1:8765";

    setUp(() {
      routes = <String, http.Response Function()>{
        "$base/things-linux-arm64": () => http.Response.bytes(newBinary, 200),
        "$base/checksums.txt": () => http.Response(checksumsFor(newBinary), 200),
      };
    });

    test("installs the binary of that folder, without asking GitHub", () async {
      final CliRun result = await run(<String>["update", "--base-url", "$base/", "--json"]);

      expect(result.exitCode, 0, reason: result.err);
      expect(requestedUrls(), <String>["$base/things-linux-arm64", "$base/checksums.txt"]);
      expect(program.replacements, <List<int>>[newBinary]);
      expect(jsonOut(result)["installed"], "2026.1120.9");
    });

    test("writes nothing when the program is already that binary", () async {
      program.bytes = newBinary;
      final CliRun result = await run(<String>["update", "--base-url", base, "--json"]);
      expect(jsonOut(result)["updated"], isFalse);
      expect(program.replacements, isEmpty);
    });

    test("--check compares the checksum of the running program with the folder's", () async {
      expect(jsonOut(await run(<String>["update", "--base-url", base, "--check", "--json"]))["updateAvailable"], isTrue);
      program.bytes = newBinary;
      expect(jsonOut(await run(<String>["update", "--base-url", base, "--check", "--json"]))["updateAvailable"], isFalse);
    });

    test("cannot be combined with --version or --repo", () async {
      expect((await run(<String>["update", "--base-url", base, "--version", "2026.1.1", "--json"])).exitCode, 64);
      expect((await run(<String>["update", "--base-url", base, "--repo", "a/b", "--json"])).exitCode, 64);
    });
  });

  group("input checks (the values reach a URL and the arguments of gh)", () {
    test("refuses a --version that is not digits and dots, before any request", () async {
      for (final String version in <String>["--help", "-x", "1.2.3/../x", "1.2 3", "v1.2", "cli-v", "1..2", "1.2."]) {
        final CliRun result = await run(<String>["update", "--version=$version", "--json"]);
        expect(result.exitCode, 64, reason: version);
      }
      expect(server.requests, isEmpty);
      expect(processes.calls, isEmpty);
    });

    test("refuses a --repo that is not owner/name with GitHub's characters, before any request", () async {
      for (final String repository in <String>["-x/things", "owner/-x", "owner", "owner/things/x", "own er/things", "owner/..", "a/b?c"]) {
        final CliRun result = await run(<String>["update", "--repo=$repository", "--json"]);
        expect(result.exitCode, 64, reason: repository);
      }
      expect(server.requests, isEmpty);
    });

    test("refuses a --base-url that is not https, except http for localhost and 127.0.0.1", () async {
      for (final String url in <String>["http://example.com/dist", "ftp://127.0.0.1/x", "file:///tmp/dist", "not a url"]) {
        final CliRun result = await run(<String>["update", "--base-url", url, "--json"]);
        expect(result.exitCode, 64, reason: url);
        expect(jsonError(result)["message"], contains("https"), reason: url);
      }
      expect(server.requests, isEmpty);
    });

    test("ignores a releases/latest redirect to a tag that is not a valid version, and tries gh instead", () async {
      routes["$repo/releases/latest"] = () => http.Response("", 302, headers: <String, String>{"location": "$repo/releases/tag/cli-v--evil"});
      final CliRun result = await run(<String>["update", "--check", "--json"]);
      expect(jsonError(result)["code"], "release_not_found");
      expect(processes.calls.single, <String>["gh", "auth", "status"]);
    });

    test("ignores a tag from gh that is not a valid version", () async {
      routes.clear();
      processes.handler = (String executable, List<String> arguments) => switch (arguments.take(2).join(" ")) {
        "auth status" => processOutput(),
        "release view" => processOutput(stdout: "cli-v1.2/../../x\n"),
        _ => null,
      };
      expect(jsonError(await run(<String>["update", "--check", "--json"]))["code"], "release_not_found");
    });
  });

  test("a development build refuses to update itself and points to the install script", () async {
    final CliRun result = await run(<String>["update", "--json"], version: "dev");

    expect(jsonError(result)["code"], "dev_build");
    expect(jsonError(result)["message"], contains("install"));
    expect(server.requests, isEmpty);
    expect(program.replacements, isEmpty);
  });

  test("a platform without a release binary fails with unsupported_platform before any download", () async {
    expect(jsonError(await run(<String>["update", "--json"], asset: null))["code"], "unsupported_platform");
    expect(server.requests, isEmpty);
  });

  test("ProcessOutput keeps binary stdout intact", () {
    final ProcessOutput output = processOutput(stdoutBytes: <int>[0, 255, 1]);
    expect(output.stdout, <int>[0, 255, 1]);
  });
}
