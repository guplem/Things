import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/credentials.dart";

/// Gives a valid ID token for the logged-in person, and refreshes it when needed.
class AuthSession {
  AuthSession({required CredentialsStore store, required FirebaseAuthClient auth, required DateTime Function() now})
    : _store = store,
      _auth = auth,
      _now = now;

  /// Refresh a token this long before it expires, so it does not expire during a request.
  static const Duration expiryMargin = Duration(minutes: 1);

  final CredentialsStore _store;
  final FirebaseAuthClient _auth;
  final DateTime Function() _now;

  /// Returns the stored credentials, or fails with `not_logged_in`.
  Credentials get credentials =>
      _store.load() ?? (throw const CliException(ErrorCode.notLoggedIn, "You are not logged in. Run `things login --instance <URL>`."));

  Future<String> idToken() async {
    final Credentials current = credentials;
    final String? cached = current.idToken;
    final DateTime? expiresAt = current.idTokenExpiresAt;
    if (cached != null && expiresAt != null && expiresAt.isAfter(_now().add(expiryMargin))) return cached;

    final TokenRefreshResult refreshed = await _auth.refreshIdToken(apiKey: current.apiKey, refreshToken: current.refreshToken);
    // Firebase can rotate the refresh token, so store the new one too.
    _store.save(current.withTokens(idToken: refreshed.idToken, idTokenExpiresAt: refreshed.idTokenExpiresAt, refreshToken: refreshed.refreshToken));
    return refreshed.idToken;
  }
}
