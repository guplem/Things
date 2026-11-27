enum FirebaseProjectCheckResult { ok, notConfigured, mismatch }

/// Decides whether the app may connect to the Firebase project in the generated `firebase_options.dart`.
///
/// `firebase_options.dart` is committed with one instance's project, so a fork that has not run
/// `flutterfire configure` would otherwise read and write that instance's data. The build must name
/// the project it expects (`FIREBASE_PROJECT_ID`), and the two must match.
class FirebaseProjectCheck {
  FirebaseProjectCheck._();

  static FirebaseProjectCheckResult evaluate({required String? configuredProjectId, required String generatedProjectId}) {
    if (configuredProjectId == null) return FirebaseProjectCheckResult.notConfigured;
    if (configuredProjectId != generatedProjectId) return FirebaseProjectCheckResult.mismatch;
    return FirebaseProjectCheckResult.ok;
  }
}
