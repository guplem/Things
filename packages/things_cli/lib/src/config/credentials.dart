import "dart:convert";

import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/system/file_system.dart";

/// What the CLI keeps after `things login`. It never holds the password.
///
/// The [apiKey] is the public Firebase web API key of the instance, not a secret.
/// The [refreshToken] and the cached [idToken] are secrets: never print them.
class Credentials {
  const Credentials({
    required this.instanceUrl,
    required this.projectId,
    required this.apiKey,
    required this.uid,
    required this.email,
    required this.refreshToken,
    this.idToken,
    this.idTokenExpiresAt,
  });

  factory Credentials.fromJson(Map<String, Object?> json) => Credentials(
    instanceUrl: json["instanceUrl"] as String?,
    projectId: json["projectId"]! as String,
    apiKey: json["apiKey"]! as String,
    uid: json["uid"]! as String,
    email: json["email"]! as String,
    refreshToken: json["refreshToken"]! as String,
    idToken: json["idToken"] as String?,
    idTokenExpiresAt: json["idTokenExpiresAt"] == null ? null : DateTime.parse(json["idTokenExpiresAt"]! as String),
  );

  final String? instanceUrl;
  final String projectId;
  final String apiKey;
  final String uid;
  final String email;
  final String refreshToken;
  final String? idToken;
  final DateTime? idTokenExpiresAt;

  Credentials withTokens({required String idToken, required DateTime idTokenExpiresAt, required String refreshToken}) => Credentials(
    instanceUrl: instanceUrl,
    projectId: projectId,
    apiKey: apiKey,
    uid: uid,
    email: email,
    refreshToken: refreshToken,
    idToken: idToken,
    idTokenExpiresAt: idTokenExpiresAt,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    "instanceUrl": instanceUrl,
    "projectId": projectId,
    "apiKey": apiKey,
    "uid": uid,
    "email": email,
    "refreshToken": refreshToken,
    "idToken": idToken,
    "idTokenExpiresAt": idTokenExpiresAt?.toUtc().toIso8601String(),
  };
}

/// Reads and writes `credentials.json` in the configuration folder.
class CredentialsStore {
  CredentialsStore({required this.fileSystem, required this.configDir, required String separator}) : path = "$configDir${separator}credentials.json";

  final FileSystem fileSystem;
  final String configDir;
  final String path;

  /// Returns the stored credentials, or null when the person is not logged in.
  Credentials? load() {
    final String? contents = fileSystem.readString(path);
    if (contents == null) return null;
    try {
      return Credentials.fromJson(jsonDecode(contents) as Map<String, Object?>);
    } on Object {
      // The message must not quote the file: it holds the refresh token.
      throw CliException(ErrorCode.configInvalid, "The file $path is damaged. Run `things logout`, then `things login`.");
    }
  }

  void save(Credentials credentials) => fileSystem.writePrivateString(path, const JsonEncoder.withIndent("  ").convert(credentials.toJson()));

  /// Deletes the stored credentials and returns whether there were any.
  bool delete() => fileSystem.delete(path);
}
