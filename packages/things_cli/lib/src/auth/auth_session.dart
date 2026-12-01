import "package:things_cli/src/auth/firebase_auth_client.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/config_dir.dart";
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
  ///
  /// The error names the folder that the CLI read. A caller that forgot its `--config-dir` reads the default folder,
  /// finds no login there, and must not conclude that nobody is logged in.
  Credentials get credentials =>
      _store.load() ??
      (throw CliException(
        ErrorCode.notLoggedIn,
        "You are not logged in (configuration folder: ${_store.configDir}). "
        "If you logged in with --config-dir or $configDirVariable, pass the same folder. "
        "Otherwise run `things login --instance <URL> --config-dir \"${_store.configDir}\"`.",
        details: <String, Object?>{"configDir": _store.configDir},
      ));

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
