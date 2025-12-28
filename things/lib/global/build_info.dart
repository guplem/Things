/// Contains build-time constants that are embedded directly into the compiled code.
///
/// These values are injected at build time using --dart-define flags and travel
/// with the compiled code, ensuring they always accurately reflect the actual
/// version of code being executed (unlike package_info_plus which reads from
/// a separate version.json file that may be cached differently).
///
/// Usage in build command:
/// ```
/// flutter build web --dart-define=BUILD_TIMESTAMP=2024-01-15T10:30:00Z
/// ```
///
/// In GitHub Actions, this is automatically populated with the build time.
class BuildInfo {
  BuildInfo._();

  /// The timestamp when this build was created.
  /// Format: ISO 8601 (e.g., "2024-01-15T10:30:00Z")
  ///
  /// This value is embedded at compile time and cannot be cached separately
  /// from the code, making it a reliable indicator of which code version
  /// is actually running.
  static const String buildTimestamp = String.fromEnvironment("BUILD_TIMESTAMP", defaultValue: "dev-build");

  /// The Git commit hash (short) for this build.
  /// This provides an exact reference to the source code version.
  static const String gitCommitHash = String.fromEnvironment("GIT_COMMIT_HASH", defaultValue: "unknown");

  /// Returns true if this is a development build (not built with --dart-define).
  static bool get isDevBuild => buildTimestamp == "dev-build";

  /// Returns a formatted string showing the build info.
  /// Example: "Built: 2024-01-15 10:30 (abc1234)"
  static String formattedBuildInfo({bool utc = true}) {
    if (isDevBuild) {
      return "Development Build";
    }

    String formattedTimestamp = buildTimestamp;
    try {
      final DateTime parsed = DateTime.parse(buildTimestamp);
      // toUtc()/toLocal() return a new DateTime; assign the result.
      final DateTime dateTime = utc ? parsed.toUtc() : parsed.toLocal();
      final String zoneLabel = utc ? "UTC" : "Local";
      // Format as "YYYY-MM-DD HH:mm <zone>"
      formattedTimestamp =
          "${dateTime.year.toString().padLeft(4, '0')}-"
          "${dateTime.month.toString().padLeft(2, '0')}-"
          "${dateTime.day.toString().padLeft(2, '0')} "
          "${dateTime.hour.toString().padLeft(2, '0')}:"
          "${dateTime.minute.toString().padLeft(2, '0')} $zoneLabel";
    } catch (e) {
      // Keep original if parsing fails
    }

    if (gitCommitHash != "unknown") {
      return "Built: $formattedTimestamp ($gitCommitHash)";
    }
    return "Built: $formattedTimestamp";
  }
}
