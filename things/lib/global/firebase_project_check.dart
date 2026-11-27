enum FirebaseProjectCheckResult { ok, notConfigured, mismatch }

/// Result of the deploy check: an error stops the deploy, a warning only informs.
class DeployProjectReport {
  const DeployProjectReport({this.error, this.warnings = const <String>[]});

  final String? error;
  final List<String> warnings;
}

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

  static final RegExp _optionsBlock = RegExp(r"static const FirebaseOptions (\w+) = FirebaseOptions\((.*?)\);", dotAll: true);
  static final RegExp _projectIdField = RegExp(r"""projectId:\s*["']([^"']+)["']""");

  /// Reads the `projectId` of each platform block in the source of `firebase_options.dart`.
  static Map<String, String> projectIdsByPlatform(String optionsSource) {
    final Map<String, String> projectIds = <String, String>{};
    for (final RegExpMatch block in _optionsBlock.allMatches(optionsSource)) {
      final RegExpMatch? projectId = _projectIdField.firstMatch(block.group(2)!);
      if (projectId != null) projectIds[block.group(1)!] = projectId.group(1)!;
    }
    return projectIds;
  }

  /// Checks `firebase_options.dart` before a deploy. The deploy is web only, so only the web
  /// options can stop it. `flutterfire configure --platforms=web` keeps the other platforms of an
  /// existing file unchanged, so a stale project there gives a warning, not an error.
  static DeployProjectReport checkDeploy({required String configuredProjectId, required String optionsSource}) {
    final Map<String, String> projectIds = projectIdsByPlatform(optionsSource);
    final String configureWeb = "flutterfire configure --project=$configuredProjectId --platforms=web";
    final String? webProjectId = projectIds["web"];
    if (webProjectId == null) {
      return DeployProjectReport(
        error: "things/lib/global/firebase_options.dart has no web options. Run '$configureWeb' in the things folder and commit the result.",
      );
    }
    if (webProjectId != configuredProjectId) {
      return DeployProjectReport(
        error:
            "The web options in things/lib/global/firebase_options.dart point to the Firebase project '$webProjectId', "
            "but the repository variable FIREBASE_PROJECT_ID is '$configuredProjectId'. "
            "Run '$configureWeb' in the things folder and commit the result, or fix the variable.",
      );
    }
    final List<String> warnings = <String>[
      for (final MapEntry<String, String> entry in projectIds.entries)
        if (entry.key != "web" && entry.value != configuredProjectId)
          "The ${entry.key} options in things/lib/global/firebase_options.dart still point to the Firebase project '${entry.value}'. "
              "The web deploy does not use them, but a build for ${entry.key} would refuse to start. "
              "To fix it, run 'flutterfire configure --project=$configuredProjectId --platforms=${entry.key}' in the things folder.",
    ];
    return DeployProjectReport(warnings: warnings);
  }
}
