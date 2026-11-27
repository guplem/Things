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
      expect(AppConfig.creditsName, isNull);
      expect(AppConfig.creditsUrl, isNull);
      expect(AppConfig.adminUserIds, isEmpty);
      expect(AppConfig.firebaseProjectId, isNull);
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
}
