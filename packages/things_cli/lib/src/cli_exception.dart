/// The stable error codes that `--json` output carries.
///
/// Scripts and AI assistants branch on these strings, so never rename one. Add a new code instead.
abstract final class ErrorCode {
  static const String usage = "usage";
  static const String configDirUnknown = "config_dir_unknown";
  static const String configInvalid = "config_invalid";
  static const String configWriteFailed = "config_write_failed";

  /// The JSON error adds `configDir`: the configuration folder that the CLI read.
  static const String notLoggedIn = "not_logged_in";
  static const String instanceConfigUnavailable = "instance_config_unavailable";
  static const String emailRequired = "email_required";
  static const String passwordRequired = "password_required";
  static const String invalidCredentials = "invalid_credentials";
  static const String userDisabled = "user_disabled";
  static const String tooManyAttempts = "too_many_attempts";
  static const String authFailed = "auth_failed";
  static const String sessionExpired = "session_expired";
  static const String network = "network";
  static const String permissionDenied = "permission_denied";
  static const String notFound = "not_found";
  static const String firestoreError = "firestore_error";
  static const String thingNotFound = "thing_not_found";
  static const String thingAmbiguous = "thing_ambiguous";
  static const String groupNotFound = "group_not_found";
  static const String groupAmbiguous = "group_ambiguous";
  static const String dataInvalid = "data_invalid";
  static const String invalidThing = "invalid_thing";
  static const String userNotFound = "user_not_found";
  static const String fileWriteFailed = "file_write_failed";
  static const String concurrentChange = "concurrent_change";
  static const String alreadyExists = "already_exists";
  static const String tooManyWrites = "too_many_writes";
  static const String confirmationRequired = "confirmation_required";
  static const String emailNotVerified = "email_not_verified";
  static const String notAllowed = "not_allowed";
  static const String tooManyMembers = "too_many_members";
  static const String groupHasMembers = "group_has_members";
  static const String lastMember = "last_member";
  static const String invalidEmail = "invalid_email";
  static const String memberNotFound = "member_not_found";
  static const String needNotFound = "need_not_found";
  static const String devBuild = "dev_build";
  static const String unsupportedPlatform = "unsupported_platform";
  static const String releaseNotFound = "release_not_found";
  static const String downloadFailed = "download_failed";
  static const String checksumMismatch = "checksum_mismatch";
  static const String installDirNotWritable = "install_dir_not_writable";
  static const String dependencyCycle = "dependency_cycle";
  static const String dependencyIncompatible = "dependency_incompatible";
  static const String dependencyNotFound = "dependency_not_found";
  static const String needAmbiguous = "need_ambiguous";
  static const String completionNotFound = "completion_not_found";
  static const String thingNotDeleted = "thing_not_deleted";
  static const String timeZoneRequired = "time_zone_required";
  static const String timeZoneUnknown = "time_zone_unknown";
  static const String localTimeInvalid = "local_time_invalid";
  static const String internal = "internal_error";

  /// Every code above. The agent skill test checks that the skill names only these codes.
  static const List<String> all = <String>[
    usage,
    configDirUnknown,
    configInvalid,
    configWriteFailed,
    notLoggedIn,
    instanceConfigUnavailable,
    emailRequired,
    passwordRequired,
    invalidCredentials,
    userDisabled,
    tooManyAttempts,
    authFailed,
    sessionExpired,
    network,
    permissionDenied,
    notFound,
    firestoreError,
    thingNotFound,
    thingAmbiguous,
    groupNotFound,
    groupAmbiguous,
    dataInvalid,
    invalidThing,
    userNotFound,
    fileWriteFailed,
    concurrentChange,
    alreadyExists,
    tooManyWrites,
    confirmationRequired,
    emailNotVerified,
    notAllowed,
    tooManyMembers,
    groupHasMembers,
    lastMember,
    invalidEmail,
    memberNotFound,
    needNotFound,
    devBuild,
    unsupportedPlatform,
    releaseNotFound,
    downloadFailed,
    checksumMismatch,
    installDirNotWritable,
    dependencyCycle,
    dependencyIncompatible,
    dependencyNotFound,
    needAmbiguous,
    completionNotFound,
    thingNotDeleted,
    timeZoneRequired,
    timeZoneUnknown,
    localTimeInvalid,
    internal,
  ];
}

/// An error that the CLI reports to the person, with a stable [code] from [ErrorCode].
///
/// Never put a password, a token or a raw HTTP body in [message] or [details]: the CLI prints them as-is.
class CliException implements Exception {
  const CliException(this.code, this.message, {this.exitCode = 1, this.details = const <String, Object?>{}});

  final String code;
  final String message;
  final int exitCode;

  /// Extra fields of the `--json` error, beside `code` and `message`. Scripts read them, so never rename one.
  final Map<String, Object?> details;

  @override
  String toString() => "CliException($code): $message";
}
