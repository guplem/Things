import "dart:convert";

import "package:test/test.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/credentials.dart";

import "package:things_cli/src/system/file_system.dart";
import "support/fakes.dart";

void main() {
  final Credentials credentials = Credentials(
    instanceUrl: "https://things.example.com",
    projectId: "demo-project",
    apiKey: "web-api-key",
    uid: "uid-1",
    email: "me@example.com",
    refreshToken: "refresh-1",
    idToken: "id-1",
    idTokenExpiresAt: DateTime.utc(2026, 1, 1, 13),
  );

  test("saves to credentials.json in the config folder with owner-only access, and loads it back", () {
    final MemoryFileSystem fileSystem = MemoryFileSystem();
    final CredentialsStore store = CredentialsStore(fileSystem: fileSystem, configDir: testConfigDir, separator: "/");

    store.save(credentials);

    expect(store.path, testCredentialsPath);
    expect(fileSystem.privatePaths, contains(testCredentialsPath));
    final Credentials? loaded = store.load();
    expect(loaded!.toJson(), credentials.toJson());
  });

  test("uses the Windows separator when asked", () {
    final CredentialsStore store = CredentialsStore(fileSystem: MemoryFileSystem(), configDir: r"C:\cfg\things", separator: r"\");
    expect(store.path, r"C:\cfg\things\credentials.json");
  });

  test("returns null when there is no file", () {
    expect(CredentialsStore(fileSystem: MemoryFileSystem(), configDir: testConfigDir, separator: "/").load(), isNull);
  });

  test("fails with config_invalid for a damaged file, without the file contents in the message", () {
    final MemoryFileSystem fileSystem = MemoryFileSystem()..files[testCredentialsPath] = "{\"refreshToken\": \"secret-refresh\"";
    final CredentialsStore store = CredentialsStore(fileSystem: fileSystem, configDir: testConfigDir, separator: "/");

    expect(
      store.load,
      throwsA(
        isA<CliException>()
            .having((CliException e) => e.code, "code", ErrorCode.configInvalid)
            .having((CliException e) => e.message, "message", isNot(contains("secret-refresh"))),
      ),
    );
  });

  test("never writes a password field", () {
    final MemoryFileSystem fileSystem = MemoryFileSystem();
    CredentialsStore(fileSystem: fileSystem, configDir: testConfigDir, separator: "/").save(credentials);
    final Map<String, Object?> stored = jsonDecode(fileSystem.files[testCredentialsPath]!) as Map<String, Object?>;
    expect(stored.keys, isNot(contains("password")));
  });

  test("delete reports whether a file existed", () {
    final MemoryFileSystem fileSystem = MemoryFileSystem();
    final CredentialsStore store = CredentialsStore(fileSystem: fileSystem, configDir: testConfigDir, separator: "/");
    store.save(credentials);
    expect(store.delete(), isTrue);
    expect(store.delete(), isFalse);
    expect(fileSystem.files, isEmpty);
  });

  test("LocalFileSystem is a FileSystem", () {
    expect(const LocalFileSystem(isWindows: false), isA<FileSystem>());
  });
}
