import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/auth/auth_session.dart";
import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/credentials.dart";

import "support/fakes.dart";

void main() {
  late FakeClock clock;
  late MemoryFileSystem fileSystem;
  late CredentialsStore store;
  late RecordingHttp server;
  late AuthSession session;

  Credentials credentials({String? idToken, DateTime? expiresAt}) => Credentials(
    instanceUrl: null,
    projectId: "demo-project",
    apiKey: "web-api-key",
    uid: "uid-1",
    email: "me@example.com",
    refreshToken: "refresh-1",
    idToken: idToken,
    idTokenExpiresAt: expiresAt,
  );

  setUp(() {
    clock = FakeClock(DateTime.utc(2026, 1, 1, 12));
    fileSystem = MemoryFileSystem();
    store = CredentialsStore(fileSystem: fileSystem, configDir: testConfigDir, separator: "/");
    server = RecordingHttp(
      (http.Request request) async => http.Response(
        jsonEncode(<String, Object?>{"id_token": "id-new", "refresh_token": "refresh-new", "expires_in": "3600", "user_id": "uid-1"}),
        200,
      ),
    );
    session = AuthSession(
      store: store,
      auth: FirebaseAuthClient(httpClient: server.client, now: clock.now),
      now: clock.now,
    );
  });

  test("fails with not_logged_in when there are no credentials, and names the folder that it read", () async {
    await expectLater(
      session.idToken(),
      throwsA(
        isA<CliException>()
            .having((CliException e) => e.code, "code", ErrorCode.notLoggedIn)
            .having((CliException e) => e.message, "message", contains(testConfigDir))
            .having((CliException e) => e.details, "details", <String, Object?>{"configDir": testConfigDir}),
      ),
    );
  });

  test("returns the cached ID token while it is valid, without a network call", () async {
    store.save(credentials(idToken: "id-cached", expiresAt: DateTime.utc(2026, 1, 1, 12, 30)));

    expect(await session.idToken(), "id-cached");
    expect(server.requests, isEmpty);
  });

  test("refreshes a token that expires within the safety margin, and stores the rotated tokens", () async {
    store.save(credentials(idToken: "id-cached", expiresAt: DateTime.utc(2026, 1, 1, 12, 0, 30)));

    expect(await session.idToken(), "id-new");

    expect(server.requests, hasLength(1));
    final Credentials saved = store.load()!;
    expect(saved.idToken, "id-new");
    expect(saved.refreshToken, "refresh-new");
    expect(saved.idTokenExpiresAt, DateTime.utc(2026, 1, 1, 13));
  });

  test("refreshes when no ID token is cached, then reuses the new one until it expires", () async {
    store.save(credentials());

    expect(await session.idToken(), "id-new");
    clock.current = DateTime.utc(2026, 1, 1, 12, 50);
    expect(await session.idToken(), "id-new");
    expect(server.requests, hasLength(1));

    clock.current = DateTime.utc(2026, 1, 1, 13, 1);
    expect(await session.idToken(), "id-new");
    expect(server.requests, hasLength(2));
  });
}
