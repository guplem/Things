import "dart:developer" as developer;

/// Receives the warnings that the core logic reports.
///
/// The core has no logger of its own. A host (the Flutter app, a CLI) sets
/// [CoreLog.onWarning] once at startup to route the warnings to its own logger.
typedef CoreWarningHandler = void Function(String message, {required bool assertInDevelopment});

/// The single place where the core reports a warning.
abstract final class CoreLog {
  /// The handler that receives each warning. The default writes to `dart:developer`.
  static CoreWarningHandler onWarning = _defaultHandler;

  /// Reports [message]. [assertInDevelopment] mirrors the app's `Debug.logWarning`
  /// flag: the host may stop on the warning in a development build.
  static void warning(String message, {bool assertInDevelopment = true}) => onWarning(message, assertInDevelopment: assertInDevelopment);

  /// Reports [message] only when [condition] is true.
  static void warningIf(bool condition, String message, {bool assertInDevelopment = true}) {
    if (condition) warning(message, assertInDevelopment: assertInDevelopment);
  }

  static void _defaultHandler(String message, {required bool assertInDevelopment}) => developer.log(message, name: "things_core");
}
