// The String? types below are intentional even while this instance's values are non-null:
// a fork disables a feature by setting its value to null (see each field's doc).
// ignore_for_file: unnecessary_nullable_for_final_variable_declarations

/// Values that are specific to ONE deployment ("instance") of the app.
/// If you fork this project, replace these values with your own.
/// All of them end up in the compiled web bundle, so none of them is a secret.
class AppConfig {
  AppConfig._();

  /// OAuth client id for "Sign in with Google". Find yours in the Firebase
  /// console: Authentication > Sign-in method > Google > Web SDK configuration.
  /// Set to null to hide the Google sign-in button entirely.
  static const String? googleOAuthClientId = "1090794595480-1mqnj0i0pebt8o4ecm73rknt47v5g2kd.apps.googleusercontent.com";

  /// Link shown on the login page next to "terms and conditions".
  /// Set to null to hide the link.
  static const String? termsAndConditionsUrl = "https://triunitystudios.com/WhatIsNextTerms.html";

  /// Link opened when tapping the credits text in Settings.
  /// Set to null to make the credits text not tappable.
  static const String? creditsUrl = "https://triunitystudios.com";

  /// Firebase Auth user ids (UIDs) allowed through AdminGuard routes.
  /// In debug builds every user has admin access regardless of this list.
  /// Find your UID in the Firebase console: Authentication > Users.
  static const List<String> adminUserIds = <String>["NHrLfqeYNEa4Yv33edH1splszo32"];
}
