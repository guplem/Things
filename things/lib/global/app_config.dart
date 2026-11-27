/// Values that are specific to ONE deployment ("instance") of the app.
///
/// The values come from `--dart-define` at build time, never from this file, so a fork
/// that sets nothing ships no value of another instance. An empty or missing value
/// turns its feature off. CI passes the GitHub repository variables of the same names
/// (`.github/workflows/automatic-deployment.yml`); a local run passes a JSON file with
/// `--dart-define-from-file`. The full list is in `things/README.md`, "Instance values".
/// All of them end up in the compiled web bundle, so none of them is a secret.
class AppConfig {
  AppConfig._();

  static const String _googleOAuthClientId = String.fromEnvironment("GOOGLE_OAUTH_CLIENT_ID");
  static const String _termsAndConditionsUrl = String.fromEnvironment("TERMS_AND_CONDITIONS_URL");
  static const String _creditsName = String.fromEnvironment("CREDITS_NAME");
  static const String _creditsUrl = String.fromEnvironment("CREDITS_URL");
  static const String _adminUserIds = String.fromEnvironment("ADMIN_USER_IDS");
  static const String _firebaseProjectId = String.fromEnvironment("FIREBASE_PROJECT_ID");

  /// OAuth client id for "Sign in with Google". Find yours in the Firebase
  /// console: Authentication > Sign-in method > Google > Web SDK configuration.
  /// Null hides the Google sign-in button.
  static final String? googleOAuthClientId = optionalValue(_googleOAuthClientId);

  /// Link shown on the login page next to "terms and conditions".
  /// Null hides the link.
  static final String? termsAndConditionsUrl = optionalValue(_termsAndConditionsUrl);

  /// Name shown in the "Made with ❤️ by {name}" line in Settings.
  /// Null hides the credits line.
  static final String? creditsName = optionalValue(_creditsName);

  /// Link opened when tapping the credits line in Settings.
  /// Null makes the credits line not tappable.
  static final String? creditsUrl = optionalValue(_creditsUrl);

  /// Firebase Auth user ids (UIDs) allowed through AdminGuard routes, from a comma-separated value.
  /// In debug builds every user has admin access regardless of this list.
  /// Find your UID in the Firebase console: Authentication > Users.
  static final List<String> adminUserIds = parseIdList(_adminUserIds);

  /// The Firebase project id that this instance expects. `main.dart` refuses to start when it is
  /// null or differs from the project in the generated `firebase_options.dart`
  /// (see `FirebaseProjectCheck`), so a fork never talks to another instance's project by accident.
  static final String? firebaseProjectId = optionalValue(_firebaseProjectId);

  static String? optionalValue(String raw) {
    final String trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> parseIdList(String raw) {
    return raw.split(",").map((String id) => id.trim()).where((String id) => id.isNotEmpty).toList();
  }
}
