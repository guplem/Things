import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/config/credentials.dart";

import "support/fakes.dart";

const String documentsName = "projects/demo-project/databases/(default)/documents";

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(jsonEncode(body), status);

/// A fake of Firebase Hosting, Firebase Auth and Firestore for one instance.
http.Response fakeBackend(http.Request request) {
  final String url = request.url.toString();
  if (url == "https://things.example.com/__/firebase/init.json") {
    return jsonResponse(<String, Object?>{"projectId": "demo-project", "apiKey": "web-api-key"});
  }
  if (url.startsWith("https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword")) {
    final Map<String, Object?> body = jsonDecode(request.body) as Map<String, Object?>;
    if (body["password"] != "correct horse") {
      return jsonResponse(<String, Object?>{
        "error": <String, Object?>{"code": 400, "message": "INVALID_LOGIN_CREDENTIALS"},
      }, 400);
    }
    return jsonResponse(<String, Object?>{
      "localId": "uid-1",
      "email": body["email"],
      "idToken": "id-secret",
      "refreshToken": "refresh-secret",
      "expiresIn": "3600",
    });
  }
  if (url.startsWith("https://securetoken.googleapis.com/v1/token")) {
    return jsonResponse(<String, Object?>{"id_token": "id-secret-2", "refresh_token": "refresh-secret", "expires_in": "3600"});
  }
  if (url == "https://firestore.googleapis.com/v1/$documentsName:runQuery") {
    Map<String, Object?> group(String id, String name) => <String, Object?>{
      "document": <String, Object?>{
        "name": "$documentsName/groups/$id",
        "fields": <String, Object?>{
          "name": <String, Object?>{"stringValue": name},
        },
      },
    };
    return jsonResponse(<Object?>[group("g2", "Work"), group("g1", "home")]);
  }
  throw StateError("Unexpected request: $url");
}

Credentials storedCredentials() => Credentials(
  instanceUrl: "https://things.example.com",
  projectId: "demo-project",
  apiKey: "web-api-key",
  uid: "uid-1",
  email: "me@example.com",
  refreshToken: "refresh-secret",
  idToken: "id-secret",
  idTokenExpiresAt: DateTime.utc(2026, 1, 1, 13),
);

MemoryFileSystem loggedInFileSystem() {
  final MemoryFileSystem fileSystem = MemoryFileSystem();
  fileSystem.files[testCredentialsPath] = jsonEncode(storedCredentials().toJson());
  return fileSystem;
}

Map<String, Object?> jsonOut(CliRun run) => jsonDecode(run.out) as Map<String, Object?>;

Map<String, Object?> jsonError(CliRun run) => (jsonDecode(run.err) as Map<String, Object?>)["error"]! as Map<String, Object?>;

void expectNoSecrets(CliRun run) {
  for (final String secret in <String>["correct horse", "refresh-secret", "id-secret"]) {
    expect(run.out, isNot(contains(secret)));
    expect(run.err, isNot(contains(secret)));
  }
}

void main() {
  group("login", () {
    test("reads the instance config, signs in with the password from stdin, and stores only tokens and identity", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem();
      final CliRun run = await runThings(
        <String>["login", "--instance", "things.example.com", "--email", "me@example.com", "--password-stdin", "--json"],
        server: RecordingHttp((http.Request request) async => fakeBackend(request)),
        fileSystem: fileSystem,
        terminal: FakeTerminal(hasTerminal: false, stdinContents: "correct horse\n"),
      );

      expect(run.exitCode, 0, reason: run.err);
      expect(run.err, isEmpty);
      expect(jsonOut(run), <String, Object?>{
        "uid": "uid-1",
        "email": "me@example.com",
        "projectId": "demo-project",
        "instance": "https://things.example.com",
      });
      expectNoSecrets(run);
      expect(fileSystem.privatePaths, <String>{testCredentialsPath});
      final String stored = fileSystem.files[testCredentialsPath]!;
      expect(stored, isNot(contains("correct horse")));
      expect(jsonDecode(stored), containsPair("refreshToken", "refresh-secret"));
    });

    test("asks for the email, then for the password without echo, on a terminal", () async {
      final FakeTerminal terminal = FakeTerminal(answers: <String>["me@example.com", "correct horse"]);
      final CliRun run = await runThings(
        <String>["login", "--instance", "https://things.example.com"],
        server: RecordingHttp((http.Request request) async => fakeBackend(request)),
        terminal: terminal,
      );

      expect(run.exitCode, 0, reason: run.err);
      expect(terminal.promptsHidden, <bool>[false, true]);
      expect(run.out, contains("me@example.com"));
      expectNoSecrets(run);
    });

    test("accepts --project-id and --api-key instead of an instance URL", () async {
      final RecordingHttp server = RecordingHttp((http.Request request) async => fakeBackend(request));
      final CliRun run = await runThings(
        <String>["login", "--project-id", "demo-project", "--api-key", "web-api-key", "--email", "me@example.com", "--password-stdin", "--json"],
        server: server,
        terminal: FakeTerminal(hasTerminal: false, stdinContents: "correct horse"),
      );

      expect(run.exitCode, 0, reason: run.err);
      expect(jsonOut(run)["instance"], isNull);
      expect(server.requests.map((http.Request r) => r.url.host), <String>["identitytoolkit.googleapis.com"]);
    });

    test("logs in again to the stored instance when no instance option is given", () async {
      final RecordingHttp server = RecordingHttp((http.Request request) async => fakeBackend(request));
      final CliRun run = await runThings(
        <String>["login", "--email", "me@example.com", "--password-stdin", "--json"],
        server: server,
        fileSystem: loggedInFileSystem(),
        terminal: FakeTerminal(hasTerminal: false, stdinContents: "correct horse"),
      );

      expect(run.exitCode, 0, reason: run.err);
      expect(jsonOut(run)["instance"], "https://things.example.com");
      expect(server.requests.map((http.Request r) => r.url.host), <String>["identitytoolkit.googleapis.com"]);
    });

    test("fails with invalid_credentials for a wrong password, prints nothing on stdout, and stores nothing", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem();
      final CliRun run = await runThings(
        <String>["login", "--instance", "things.example.com", "--email", "me@example.com", "--password-stdin", "--json"],
        server: RecordingHttp((http.Request request) async => fakeBackend(request)),
        fileSystem: fileSystem,
        terminal: FakeTerminal(hasTerminal: false, stdinContents: "bad-pass-123"),
      );

      expect(run.exitCode, 1);
      expect(run.out, isEmpty);
      expect(jsonError(run)["code"], "invalid_credentials");
      expect(run.err, isNot(contains("bad-pass-123")));
      expect(fileSystem.files, isEmpty);
    });

    test("fails with password_required when there is no terminal and no --password-stdin", () async {
      final CliRun run = await runThings(
        <String>["login", "--instance", "things.example.com", "--email", "me@example.com", "--json"],
        server: RecordingHttp((http.Request request) async => fakeBackend(request)),
        terminal: FakeTerminal(hasTerminal: false),
      );
      expect(run.exitCode, 1);
      expect(jsonError(run)["code"], "password_required");
    });

    test("fails with email_required when stdin holds the password and there is no --email", () async {
      final CliRun run = await runThings(
        <String>["login", "--instance", "things.example.com", "--password-stdin", "--json"],
        server: RecordingHttp((http.Request request) async => fakeBackend(request)),
        terminal: FakeTerminal(hasTerminal: false, stdinContents: "correct horse"),
      );
      expect(jsonError(run)["code"], "email_required");
    });

    test("rejects a password passed as an argument, without repeating it", () async {
      final CliRun run = await runThings(<String>["login", "--instance", "things.example.com", "--password=hunter2", "--json"]);
      expect(run.exitCode, 64);
      expect(jsonError(run)["code"], "usage");
      expect(run.err, isNot(contains("hunter2")));
      expect(jsonError(run)["message"], contains("--password-stdin"));
    });

    test("fails with usage when there is no instance and nothing is stored", () async {
      final CliRun run = await runThings(<String>["login", "--json"]);
      expect(run.exitCode, 64);
      expect(jsonError(run)["code"], "usage");
    });

    test("fails with usage when only one of --project-id and --api-key is given", () async {
      final CliRun run = await runThings(<String>["login", "--project-id", "demo-project", "--json"]);
      expect(jsonError(run)["code"], "usage");
    });

    test("refuses an http instance URL, because that config decides which Firebase project gets the password", () async {
      final RecordingHttp server = RecordingHttp((http.Request request) async => fakeBackend(request));
      final CliRun run = await runThings(<String>["login", "--instance", "http://things.example.com", "--json"], server: server);
      expect(run.exitCode, 64);
      expect(jsonError(run)["code"], "usage");
      expect(jsonError(run)["message"], contains("https"));
      expect(server.requests, isEmpty);
    });

    for (final String host in <String>["localhost", "127.0.0.1"]) {
      test("accepts http for $host, for a local emulator", () async {
        final RecordingHttp server = RecordingHttp((http.Request request) async {
          if (request.url.toString() == "http://$host:5000/__/firebase/init.json") {
            return jsonResponse(<String, Object?>{"projectId": "demo-project", "apiKey": "web-api-key"});
          }
          return fakeBackend(request);
        });
        final CliRun run = await runThings(
          <String>["login", "--instance", "http://$host:5000", "--email", "me@example.com", "--password-stdin", "--json"],
          server: server,
          terminal: FakeTerminal(hasTerminal: false, stdinContents: "correct horse"),
        );
        expect(run.exitCode, 0, reason: run.err);
        expect(jsonOut(run)["instance"], "http://$host:5000");
      });
    }

    test("fails with usage for an instance URL that is not http or https", () async {
      final CliRun run = await runThings(<String>["login", "--instance", "ftp://things.example.com", "--json"]);
      expect(jsonError(run)["code"], "usage");
    });
  });

  group("logout", () {
    test("deletes the stored credentials", () async {
      final MemoryFileSystem fileSystem = loggedInFileSystem();
      final CliRun run = await runThings(<String>["logout", "--json"], fileSystem: fileSystem);
      expect(run.exitCode, 0);
      expect(jsonOut(run), <String, Object?>{"loggedOut": true, "wasLoggedIn": true});
      expect(fileSystem.files, isEmpty);
    });

    test("succeeds when nobody is logged in", () async {
      final CliRun run = await runThings(<String>["logout", "--json"]);
      expect(run.exitCode, 0);
      expect(jsonOut(run), <String, Object?>{"loggedOut": true, "wasLoggedIn": false});
    });
  });

  group("whoami", () {
    test("prints the stored identity without a network call and without secrets", () async {
      final CliRun run = await runThings(<String>["whoami", "--json"], fileSystem: loggedInFileSystem());
      expect(run.exitCode, 0);
      expect(jsonOut(run), <String, Object?>{
        "uid": "uid-1",
        "email": "me@example.com",
        "projectId": "demo-project",
        "instance": "https://things.example.com",
        // The zone of --tz, which the test support passes (time_zone_test covers whoami without one).
        "timeZone": "UTC",
        "utcOffsetMinutes": 0,
      });
      expectNoSecrets(run);
    });

    test("prints readable text without --json", () async {
      final CliRun run = await runThings(<String>["whoami"], fileSystem: loggedInFileSystem());
      expect(run.out, contains("me@example.com"));
      expect(() => jsonDecode(run.out), throwsFormatException);
    });

    test("fails with not_logged_in when nobody is logged in", () async {
      final CliRun run = await runThings(<String>["whoami", "--json"]);
      expect(run.exitCode, 1);
      expect(run.out, isEmpty);
      expect(jsonError(run)["code"], "not_logged_in");
    });

    test("names the configuration folder that it read in the not_logged_in error", () async {
      final CliRun run = await runThings(<String>["whoami", "--json"]);
      final Map<String, Object?> error = jsonError(run);
      expect(error["configDir"], testConfigDir);
      expect(error["message"], contains(testConfigDir));
      expect(error["message"], contains("--config-dir"));
      expect(error["message"], contains("THINGS_CONFIG_DIR"));
    });

    test("names the folder of --config-dir in the not_logged_in error, also without --json", () async {
      final CliRun run = await runThings(<String>["whoami", "--config-dir", "/other"]);
      expect(run.exitCode, 1);
      expect(run.err, contains("configuration folder: /other"));
      expect(run.err, contains('things login --instance <URL> --config-dir "/other"'));
    });

    test("gives the folder of --config-dir as configDir in the JSON not_logged_in error", () async {
      final CliRun run = await runThings(<String>["whoami", "--json", "--config-dir", "/other"]);
      expect(jsonError(run)["configDir"], "/other");
      expect(jsonError(run)["message"], contains('--config-dir "/other"'));
    });

    test("gives the folder of THINGS_CONFIG_DIR as configDir in the JSON not_logged_in error", () async {
      final CliRun run = await runThings(
        <String>["whoami", "--json"],
        environment: <String, String>{"THINGS_CONFIG_DIR": "/env", "HOME": "/home/test"},
      );
      expect(jsonError(run)["configDir"], "/env");
    });

    test("fails with config_invalid for a damaged credentials file", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem()..files[testCredentialsPath] = "not json refresh-secret";
      final CliRun run = await runThings(<String>["whoami", "--json"], fileSystem: fileSystem);
      expect(jsonError(run).keys.toSet(), <String>{"code", "message"}, reason: "an error without details keeps exactly code and message");
      expect(jsonError(run)["code"], "config_invalid");
      expectNoSecrets(run);
    });
  });

  group("groups", () {
    test("queries the groups whose members contain the uid, and lists them sorted by name", () async {
      final RecordingHttp server = RecordingHttp((http.Request request) async => fakeBackend(request));
      final CliRun run = await runThings(<String>["groups", "--json"], server: server, fileSystem: loggedInFileSystem());

      expect(run.exitCode, 0, reason: run.err);
      expect(jsonOut(run), <String, Object?>{
        "groups": <Object?>[
          <String, Object?>{"id": "g1", "name": "home", "url": "https://things.example.com/#/group/g1"},
          <String, Object?>{"id": "g2", "name": "Work", "url": "https://things.example.com/#/group/g2"},
        ],
      });
      final http.Request request = server.requests.single;
      expect(request.headers["authorization"], "Bearer id-secret");
      expect(request.body, contains("\"ARRAY_CONTAINS\""));
      expect(request.body, contains("uid-1"));
      expectNoSecrets(run);
    });

    test("refreshes an expired ID token first", () async {
      final RecordingHttp server = RecordingHttp((http.Request request) async => fakeBackend(request));
      final CliRun run = await runThings(
        <String>["groups", "--json"],
        server: server,
        fileSystem: loggedInFileSystem(),
        clock: FakeClock(DateTime.utc(2026, 1, 1, 14)),
      );
      expect(run.exitCode, 0, reason: run.err);
      expect(server.requests.map((http.Request r) => r.url.host), <String>["securetoken.googleapis.com", "firestore.googleapis.com"]);
      expect(server.requests.last.headers["authorization"], "Bearer id-secret-2");
    });

    test("fails with not_logged_in before any network call", () async {
      final CliRun run = await runThings(<String>["groups", "--json"]);
      expect(jsonError(run)["code"], "not_logged_in");
    });
  });

  group("config folder", () {
    test("--config-dir selects where the credentials live", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem()..files["/other/credentials.json"] = jsonEncode(storedCredentials().toJson());
      final CliRun run = await runThings(<String>["whoami", "--config-dir", "/other", "--json"], fileSystem: fileSystem);
      expect(run.exitCode, 0, reason: run.err);
    });

    test("--config-dir also works before the command name", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem()..files["/other/credentials.json"] = jsonEncode(storedCredentials().toJson());
      final CliRun run = await runThings(<String>["--config-dir", "/other", "--json", "whoami"], fileSystem: fileSystem);
      expect(run.exitCode, 0, reason: run.err);
      expect(jsonOut(run)["uid"], "uid-1");
    });

    test("THINGS_CONFIG_DIR selects where the credentials live", () async {
      final MemoryFileSystem fileSystem = MemoryFileSystem()..files["/env/credentials.json"] = jsonEncode(storedCredentials().toJson());
      final CliRun run = await runThings(
        <String>["whoami", "--json"],
        fileSystem: fileSystem,
        environment: <String, String>{"THINGS_CONFIG_DIR": "/env", "HOME": "/home/test"},
      );
      expect(run.exitCode, 0, reason: run.err);
    });
  });

  group("help and usage", () {
    test("--help lists the commands", () async {
      final CliRun run = await runThings(<String>["--help"]);
      expect(run.exitCode, 0);
      for (final String command in <String>["login", "logout", "whoami", "groups"]) {
        expect(run.out, contains(command));
      }
    });

    test("<command> --help --json prints the help as one JSON document", () async {
      final CliRun run = await runThings(<String>["login", "--help", "--json"]);
      expect(run.exitCode, 0);
      expect(jsonOut(run)["help"], contains("--password-stdin"));
    });

    test("the help command shows the help of another command, also as JSON", () async {
      final CliRun text = await runThings(<String>["help", "login"]);
      expect(text.exitCode, 0, reason: text.err);
      expect(text.out, contains("--password-stdin"));

      final CliRun json = await runThings(<String>["help", "login", "--json"]);
      expect(json.exitCode, 0, reason: json.err);
      expect(jsonOut(json)["help"], contains("--password-stdin"));
    });

    test("--version prints the version without a login or a network call", () async {
      final CliRun run = await runThings(<String>["--version"]);
      expect(run.exitCode, 0, reason: run.err);
      // A build without `-D THINGS_VERSION=...` (dart run, dart test, a local compile) is "dev".
      expect(run.out.trim(), "things dev");
    });

    test("--version --json prints the version as one JSON document", () async {
      final CliRun run = await runThings(<String>["--version", "--json"]);
      expect(run.exitCode, 0, reason: run.err);
      expect(jsonOut(run), <String, Object?>{"version": "dev"});
    });

    test("an unknown command fails with usage and exit code 64", () async {
      final CliRun run = await runThings(<String>["fly", "--json"]);
      expect(run.exitCode, 64);
      expect(run.out, isEmpty);
      expect(jsonError(run)["code"], "usage");
    });
  });
}
