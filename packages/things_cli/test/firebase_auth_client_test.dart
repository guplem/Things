import "dart:convert";

import "package:http/http.dart" as http;
import "package:test/test.dart";
import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_exception.dart";

import "support/fakes.dart";

Matcher throwsCliError(String code) => throwsA(isA<CliException>().having((CliException e) => e.code, "code", code));

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: <String, String>{"content-type": "application/json"});

void main() {
  final FakeClock clock = FakeClock(DateTime.utc(2026, 1, 1, 12));

  group("fetchInstanceConfig", () {
    test("reads projectId and apiKey from the reserved Firebase Hosting URL at the site root", () async {
      final RecordingHttp server = RecordingHttp(
        (http.Request request) async => jsonResponse(<String, Object?>{"projectId": "demo-project", "apiKey": "web-api-key", "appId": "x"}),
      );
      final FirebaseAuthClient client = FirebaseAuthClient(httpClient: server.client, now: clock.now);

      final InstanceConfig config = await client.fetchInstanceConfig(Uri.parse("https://things.example.com/some/page"));

      expect(server.requests.single.url.toString(), "https://things.example.com/__/firebase/init.json");
      expect(config.projectId, "demo-project");
      expect(config.apiKey, "web-api-key");
    });

    test("fails with instance_config_unavailable for a 404 or a body without the keys", () async {
      final FirebaseAuthClient notFound = FirebaseAuthClient(
        httpClient: RecordingHttp((http.Request request) async => http.Response("Not found", 404)).client,
        now: clock.now,
      );
      await expectLater(notFound.fetchInstanceConfig(Uri.parse("https://a.example")), throwsCliError(ErrorCode.instanceConfigUnavailable));

      final FirebaseAuthClient html = FirebaseAuthClient(
        httpClient: RecordingHttp((http.Request request) async => http.Response("<html></html>", 200)).client,
        now: clock.now,
      );
      await expectLater(html.fetchInstanceConfig(Uri.parse("https://a.example")), throwsCliError(ErrorCode.instanceConfigUnavailable));
    });

    test("fails with network when the site cannot be reached", () async {
      final FirebaseAuthClient client = FirebaseAuthClient(
        httpClient: RecordingHttp((http.Request request) async => throw http.ClientException("Connection refused", request.url)).client,
        now: clock.now,
      );
      await expectLater(client.fetchInstanceConfig(Uri.parse("https://a.example")), throwsCliError(ErrorCode.network));
    });
  });

  group("signInWithPassword", () {
    test("posts the email and password and returns the tokens with an absolute expiry", () async {
      final RecordingHttp server = RecordingHttp(
        (http.Request request) async => jsonResponse(<String, Object?>{
          "localId": "uid-1",
          "email": "me@example.com",
          "idToken": "id-1",
          "refreshToken": "refresh-1",
          "expiresIn": "3600",
        }),
      );
      final FirebaseAuthClient client = FirebaseAuthClient(httpClient: server.client, now: clock.now);

      final SignInResult result = await client.signInWithPassword(apiKey: "web-api-key", email: "me@example.com", password: "pw");

      final http.Request request = server.requests.single;
      expect(request.method, "POST");
      expect(request.url.toString(), "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=web-api-key");
      expect(jsonDecode(request.body), <String, Object?>{"email": "me@example.com", "password": "pw", "returnSecureToken": true});
      expect(result.uid, "uid-1");
      expect(result.email, "me@example.com");
      expect(result.idToken, "id-1");
      expect(result.refreshToken, "refresh-1");
      expect(result.idTokenExpiresAt, DateTime.utc(2026, 1, 1, 13));
    });

    final Map<String, String> errorCodes = <String, String>{
      "INVALID_LOGIN_CREDENTIALS": ErrorCode.invalidCredentials,
      "INVALID_PASSWORD": ErrorCode.invalidCredentials,
      "EMAIL_NOT_FOUND": ErrorCode.invalidCredentials,
      "INVALID_EMAIL": ErrorCode.invalidCredentials,
      "USER_DISABLED": ErrorCode.userDisabled,
      "TOO_MANY_ATTEMPTS_TRY_LATER : Access to this account has been temporarily disabled": ErrorCode.tooManyAttempts,
      "OPERATION_NOT_ALLOWED": ErrorCode.authFailed,
    };
    for (final MapEntry<String, String> entry in errorCodes.entries) {
      test("maps the Firebase error ${entry.key.split(" ").first} to ${entry.value}, without the password", () async {
        final FirebaseAuthClient client = FirebaseAuthClient(
          httpClient: RecordingHttp(
            (http.Request request) async => jsonResponse(<String, Object?>{
              "error": <String, Object?>{"code": 400, "message": entry.key},
            }, 400),
          ).client,
          now: clock.now,
        );
        await expectLater(
          client.signInWithPassword(apiKey: "k", email: "me@example.com", password: "hunter2"),
          throwsA(
            isA<CliException>()
                .having((CliException e) => e.code, "code", entry.value)
                .having((CliException e) => e.message, "message", isNot(contains("hunter2"))),
          ),
        );
      });
    }
  });

  test("names an invalid API key from the error details, because its message is a sentence", () async {
    final FirebaseAuthClient client = FirebaseAuthClient(
      httpClient: RecordingHttp(
        (http.Request request) async => jsonResponse(<String, Object?>{
          "error": <String, Object?>{
            "code": 400,
            "message": "API key not valid. Please pass a valid API key.",
            "status": "INVALID_ARGUMENT",
            "details": <Object?>[
              <String, Object?>{"@type": "type.googleapis.com/google.rpc.ErrorInfo", "reason": "API_KEY_INVALID"},
            ],
          },
        }, 400),
      ).client,
      now: clock.now,
    );
    await expectLater(
      client.signInWithPassword(apiKey: "k", email: "me@example.com", password: "pw"),
      throwsA(
        isA<CliException>()
            .having((CliException e) => e.code, "code", ErrorCode.authFailed)
            .having((CliException e) => e.message, "message", contains("API key")),
      ),
    );
  });

  group("refreshIdToken", () {
    test("posts a form with the refresh token and returns the new tokens", () async {
      final RecordingHttp server = RecordingHttp(
        (http.Request request) async =>
            jsonResponse(<String, Object?>{"id_token": "id-2", "refresh_token": "refresh-2", "expires_in": "3600", "user_id": "uid-1"}),
      );
      final FirebaseAuthClient client = FirebaseAuthClient(httpClient: server.client, now: clock.now);

      final TokenRefreshResult result = await client.refreshIdToken(apiKey: "web-api-key", refreshToken: "refresh-1");

      final http.Request request = server.requests.single;
      expect(request.url.toString(), "https://securetoken.googleapis.com/v1/token?key=web-api-key");
      expect(request.bodyFields, <String, String>{"grant_type": "refresh_token", "refresh_token": "refresh-1"});
      expect(result.idToken, "id-2");
      expect(result.refreshToken, "refresh-2");
      expect(result.idTokenExpiresAt, DateTime.utc(2026, 1, 1, 13));
    });

    for (final String firebaseError in <String>["TOKEN_EXPIRED", "INVALID_REFRESH_TOKEN", "USER_NOT_FOUND", "USER_DISABLED"]) {
      test("maps $firebaseError to session_expired", () async {
        final FirebaseAuthClient client = FirebaseAuthClient(
          httpClient: RecordingHttp(
            (http.Request request) async => jsonResponse(<String, Object?>{
              "error": <String, Object?>{"code": 400, "message": firebaseError},
            }, 400),
          ).client,
          now: clock.now,
        );
        await expectLater(client.refreshIdToken(apiKey: "k", refreshToken: "refresh-1"), throwsCliError(ErrorCode.sessionExpired));
      });
    }
  });
}
