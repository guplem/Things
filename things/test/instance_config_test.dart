import "package:flutter_test/flutter_test.dart";
import "package:things/global/app_config.dart";
import "package:things/global/firebase_project_check.dart";

void main() {
  group("AppConfig.optionalValue", () {
    test("an empty value turns the feature off", () {
      expect(AppConfig.optionalValue(""), isNull);
    });

    test("a value of only spaces turns the feature off", () {
      expect(AppConfig.optionalValue("   "), isNull);
    });

    test("a set value is kept without surrounding spaces", () {
      expect(AppConfig.optionalValue(" https://example.com "), "https://example.com");
    });
  });

  group("AppConfig.parseIdList", () {
    test("an empty value gives no ids", () {
      expect(AppConfig.parseIdList(""), isEmpty);
    });

    test("comma-separated ids are split, trimmed, and empty entries are dropped", () {
      expect(AppConfig.parseIdList(" uidA, uidB ,,uidC,"), <String>["uidA", "uidB", "uidC"]);
    });
  });

  group("AppConfig without build values", () {
    // Tests run without --dart-define, like a fresh fork that set nothing: every instance value must be off.
    test("ships no instance value", () {
      expect(AppConfig.googleOAuthClientId, isNull);
      expect(AppConfig.termsAndConditionsUrl, isNull);
      expect(AppConfig.adminUserIds, isEmpty);
      expect(AppConfig.firebaseProjectId, isNull);
    });

    // The owner's decision: the credits name the author of the project, so a fork keeps them unless it sets its own.
    test("credits the original author", () {
      expect(AppConfig.creditsName, AppConfig.originalAuthorName);
      expect(AppConfig.creditsUrl, AppConfig.originalAuthorUrl);
    });
  });

  group("AppConfig.creditsValue", () {
    test("an empty build value gives the original author's value", () {
      expect(AppConfig.creditsValue("  ", original: "Author"), "Author");
    });

    test("a build value replaces the original author's value", () {
      expect(AppConfig.creditsValue(" Someone ", original: "Author"), "Someone");
    });
  });

  group("FirebaseProjectCheck.evaluate", () {
    test("no configured project id blocks the start", () {
      expect(
        FirebaseProjectCheck.evaluate(configuredProjectId: null, generatedProjectId: "author-project"),
        FirebaseProjectCheckResult.notConfigured,
      );
    });

    test("a configured project id that differs from firebase_options.dart blocks the start", () {
      expect(
        FirebaseProjectCheck.evaluate(configuredProjectId: "my-project", generatedProjectId: "author-project"),
        FirebaseProjectCheckResult.mismatch,
      );
    });

    test("a configured project id equal to firebase_options.dart lets the app start", () {
      expect(FirebaseProjectCheck.evaluate(configuredProjectId: "my-project", generatedProjectId: "my-project"), FirebaseProjectCheckResult.ok);
    });
  });

  group("FirebaseProjectCheck.checkDeploy", () {
    // flutterfire_cli 1.5.0 rewrites only the platforms passed to --platforms in an existing firebase_options.dart,
    // so after "--platforms=web" a fork keeps the previous project in its android, ios and macos entries.
    String optionsSource({required String web, String? android, bool singleQuotes = false}) {
      final String q = singleQuotes ? "'" : '"';
      return """
class DefaultFirebaseOptions {
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: ${q}key$q,
    projectId: $q$web$q,
  );
${android == null ? "" : """
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: ${q}key$q,
    projectId: $q$android$q,
  );
"""}
}
""";
    }

    test("reads the project id of each platform, with double or single quotes", () {
      expect(FirebaseProjectCheck.projectIdsByPlatform(optionsSource(web: "a", android: "b")), <String, String>{"web": "a", "android": "b"});
      expect(FirebaseProjectCheck.projectIdsByPlatform(optionsSource(web: "a", singleQuotes: true)), <String, String>{"web": "a"});
    });

    test("passes when the web options point to the configured project", () {
      final DeployProjectReport report = FirebaseProjectCheck.checkDeploy(
        configuredProjectId: "mine",
        optionsSource: optionsSource(web: "mine"),
      );
      expect(report.error, isNull);
      expect(report.warnings, isEmpty);
    });

    test("fails when the web options point to another project", () {
      final DeployProjectReport report = FirebaseProjectCheck.checkDeploy(
        configuredProjectId: "mine",
        optionsSource: optionsSource(web: "author"),
      );
      expect(report.error, contains("flutterfire configure --project=mine --platforms=web"));
    });

    test("fails when there are no web options", () {
      final DeployProjectReport report = FirebaseProjectCheck.checkDeploy(
        configuredProjectId: "mine",
        optionsSource: "class DefaultFirebaseOptions {}",
      );
      expect(report.error, contains("flutterfire configure --project=mine --platforms=web"));
    });

    test("only warns when another platform still points to another project, because the deploy is web only", () {
      final DeployProjectReport report = FirebaseProjectCheck.checkDeploy(
        configuredProjectId: "mine",
        optionsSource: optionsSource(web: "mine", android: "author"),
      );
      expect(report.error, isNull);
      expect(report.warnings, hasLength(1));
      expect(report.warnings.single, contains("android"));
      expect(report.warnings.single, contains("--platforms=android"));
    });
  });
}
