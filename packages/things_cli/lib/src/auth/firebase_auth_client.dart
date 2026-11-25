import "dart:convert";

import "package:http/http.dart" as http;
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/http_errors.dart";

/// The Firebase project values that a Things instance publishes.
class InstanceConfig {
  const InstanceConfig({required this.projectId, required this.apiKey});

  final String projectId;
  final String apiKey;
}

class SignInResult {
  const SignInResult({required this.uid, required this.email, required this.idToken, required this.refreshToken, required this.idTokenExpiresAt});

  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;
  final DateTime idTokenExpiresAt;
}

class TokenRefreshResult {
  const TokenRefreshResult({required this.idToken, required this.refreshToken, required this.idTokenExpiresAt});

  final String idToken;
  final String refreshToken;
  final DateTime idTokenExpiresAt;
}

/// Talks to the Firebase Auth REST API as the person, with the public web API key.
///
/// Reference: https://firebase.google.com/docs/reference/rest/auth
class FirebaseAuthClient {
  FirebaseAuthClient({required http.Client httpClient, required DateTime Function() now}) : _http = httpClient, _now = now;

  final http.Client _http;
  final DateTime Function() _now;

  /// Reads the web config from the reserved Firebase Hosting URL `/__/firebase/init.json` of the instance.
  ///
  /// Reference: https://firebase.google.com/docs/hosting/reserved-urls
  Future<InstanceConfig> fetchInstanceConfig(Uri instanceUrl) async {
    final Uri url = instanceUrl.resolve("/__/firebase/init.json");
    final http.Response response = await sendOrNetworkError(instanceUrl.host, () => _http.get(url));
    InstanceConfig? config;
    if (response.statusCode == 200) {
      try {
        final Object? body = jsonDecode(response.body);
        if (body is Map<String, Object?> && body["projectId"] is String && body["apiKey"] is String) {
          config = InstanceConfig(projectId: body["projectId"]! as String, apiKey: body["apiKey"]! as String);
        }
      } on FormatException {
        // Not JSON: the site is not a Firebase Hosting site. The error below explains what to do.
      }
    }
    if (config != null) return config;
    throw CliException(
      ErrorCode.instanceConfigUnavailable,
      "Cannot read the Firebase config from $url (HTTP ${response.statusCode}). "
      "Check the instance URL, or pass --project-id and --api-key instead.",
    );
  }

  Future<SignInResult> signInWithPassword({required String apiKey, required String email, required String password}) async {
    final http.Response response = await sendOrNetworkError(
      "Firebase Auth",
      () => _http.post(
        Uri.https("identitytoolkit.googleapis.com", "/v1/accounts:signInWithPassword", <String, String>{"key": apiKey}),
        headers: <String, String>{"content-type": "application/json"},
        body: jsonEncode(<String, Object?>{"email": email, "password": password, "returnSecureToken": true}),
      ),
    );
    if (response.statusCode != 200) throw _signInError(response);
    final Map<String, Object?> body = jsonDecode(response.body) as Map<String, Object?>;
    return SignInResult(
      uid: body["localId"]! as String,
      email: body["email"]! as String,
      idToken: body["idToken"]! as String,
      refreshToken: body["refreshToken"]! as String,
      idTokenExpiresAt: _expiresAt(body["expiresIn"]),
    );
  }

  Future<TokenRefreshResult> refreshIdToken({required String apiKey, required String refreshToken}) async {
    final http.Response response = await sendOrNetworkError(
      "Firebase Auth",
      () => _http.post(
        Uri.https("securetoken.googleapis.com", "/v1/token", <String, String>{"key": apiKey}),
        body: <String, String>{"grant_type": "refresh_token", "refresh_token": refreshToken},
      ),
    );
    if (response.statusCode != 200) {
      // Every refresh failure means the same thing to the person: the stored login no longer works.
      throw CliException(ErrorCode.sessionExpired, "The login is no longer valid (${_firebaseErrorName(response)}). Run `things login` again.");
    }
    final Map<String, Object?> body = jsonDecode(response.body) as Map<String, Object?>;
    return TokenRefreshResult(
      idToken: body["id_token"]! as String,
      refreshToken: body["refresh_token"]! as String,
      idTokenExpiresAt: _expiresAt(body["expires_in"]),
    );
  }

  // Firebase sends the lifetime in seconds, as a string.
  DateTime _expiresAt(Object? expiresIn) => _now().toUtc().add(Duration(seconds: int.parse(expiresIn! as String)));

  CliException _signInError(http.Response response) {
    final String name = _firebaseErrorName(response);
    switch (name) {
      case "INVALID_LOGIN_CREDENTIALS":
      case "INVALID_PASSWORD":
      case "EMAIL_NOT_FOUND":
      case "INVALID_EMAIL":
        return const CliException(ErrorCode.invalidCredentials, "The email or the password is wrong.");
      case "USER_DISABLED":
        return const CliException(ErrorCode.userDisabled, "This account is disabled.");
      case "API_KEY_INVALID":
        return const CliException(ErrorCode.authFailed, "Firebase does not accept the API key of the instance. Check --api-key or the instance.");
      case "TOO_MANY_ATTEMPTS_TRY_LATER":
        return const CliException(ErrorCode.tooManyAttempts, "Too many failed attempts. Wait a few minutes, then try again.");
    }
    return CliException(ErrorCode.authFailed, "Firebase Auth refused the login ($name).");
  }

  // Google API errors carry a stable name in details[].reason (for example API_KEY_INVALID).
  // Firebase Auth errors put it first in the message instead, sometimes followed by " : <details>".
  String _firebaseErrorName(http.Response response) {
    final Map<String, Object?> error = googleApiError(response);
    for (final Object? detail in (error["details"] as List<Object?>?) ?? <Object?>[]) {
      if (detail is Map<String, Object?> && detail["reason"] is String) return detail["reason"]! as String;
    }
    final Object? message = error["message"];
    if (message is! String || message.isEmpty) return "HTTP ${response.statusCode}";
    return message.split(" ").first;
  }
}
