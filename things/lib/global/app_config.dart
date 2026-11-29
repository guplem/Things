/// Values that are specific to ONE deployment ("instance") of the app.
///
/// The values come from `--dart-define` at build time, never from this file, so a fork
/// that sets nothing ships no value of another instance. An empty or missing value
/// turns its feature off. The credits are the one exception: they name the author of
/// the project, so they have a value here that a build value replaces. CI passes the GitHub repository variables of the same names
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

  /// The author of the project. The credits show these unless the build sets `CREDITS_NAME` / `CREDITS_URL`.
  /// A fork that wants no credits line, or another default, changes them here.
  static const String originalAuthorName = "Guillem Poy";
  static const String originalAuthorUrl = "https://triunitystudios.com";

  /// The guide that the login page links under its "personal instance" notice. The notice is true for every
  /// instance, so the link is not an instance value. A fork that keeps its own guide changes it here.
  static const String deployYourOwnInstanceUrl = "https://github.com/guplem/Things#deploy-your-own-instance";

  /// Name shown in the "Made with ❤️ by {name}" line in Settings.
  static final String creditsName = creditsValue(_creditsName, original: originalAuthorName);

  /// Link opened when tapping the credits line in Settings.
  static final String creditsUrl = creditsValue(_creditsUrl, original: originalAuthorUrl);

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

  /// CI always passes the define, empty when the repository variable is not set, so empty must mean "keep the original".
  static String creditsValue(String raw, {required String original}) => optionalValue(raw) ?? original;

  static List<String> parseIdList(String raw) {
    return raw.split(",").map((String id) => id.trim()).where((String id) => id.isNotEmpty).toList();
  }
}
