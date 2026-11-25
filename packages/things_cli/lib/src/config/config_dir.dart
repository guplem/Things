import "package:things_cli/src/cli_exception.dart";

/// The environment variable that selects the configuration folder.
const String configDirVariable = "THINGS_CONFIG_DIR";

/// Returns the folder that holds the CLI configuration.
///
/// The order is: the `--config-dir` [option], then `THINGS_CONFIG_DIR`, then the platform default.
/// The default is `%APPDATA%\things` on Windows, and `$XDG_CONFIG_HOME/things` or `~/.config/things` elsewhere.
/// An empty value counts as unset.
String resolveConfigDir({required String? option, required Map<String, String> environment, required bool isWindows}) {
  String? valueOf(String? value) => value == null || value.isEmpty ? null : value;

  final String? explicit = valueOf(option) ?? valueOf(environment[configDirVariable]);
  if (explicit != null) return explicit;

  if (isWindows) {
    final String? appData = valueOf(environment["APPDATA"]);
    if (appData != null) return "$appData\\things";
  } else {
    final String? xdg = valueOf(environment["XDG_CONFIG_HOME"]);
    if (xdg != null) return "$xdg/things";
    final String? home = valueOf(environment["HOME"]);
    if (home != null) return "$home/.config/things";
  }

  throw const CliException(ErrorCode.configDirUnknown, "Cannot find a folder for the configuration. Pass --config-dir or set $configDirVariable.");
}
