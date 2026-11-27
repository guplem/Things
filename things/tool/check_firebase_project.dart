// Run by the deploy workflow: `dart run tool/check_firebase_project.dart <FIREBASE_PROJECT_ID>` from `things/`.
// It prints GitHub Actions annotations and exits with 1 when the deploy must stop.
import "dart:io";

import "package:things/global/firebase_project_check.dart";

void main(List<String> arguments) {
  if (arguments.length != 1 || arguments.single.trim().isEmpty) {
    stdout.writeln("::error::Usage: dart run tool/check_firebase_project.dart <FIREBASE_PROJECT_ID>");
    exit(1);
  }
  final String optionsSource = File("lib/global/firebase_options.dart").readAsStringSync();
  final DeployProjectReport report = FirebaseProjectCheck.checkDeploy(configuredProjectId: arguments.single.trim(), optionsSource: optionsSource);
  for (final String warning in report.warnings) {
    stdout.writeln("::warning::$warning");
  }
  if (report.error != null) {
    stdout.writeln("::error::${report.error}");
    exit(1);
  }
  stdout.writeln("firebase_options.dart: the web options point to the configured Firebase project.");
}
