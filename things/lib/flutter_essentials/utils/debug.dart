import "package:flutter/foundation.dart";
import "package:things/flutter_essentials/library.dart";

enum ColorsConsole {
  black,
  red,
  green,
  yellow,
  blue,
  magenta,
  cyan,
  white,
  standard,
}

enum LogType {
  log,
  warning,
  error,
  start,
  success,
  uploaded,
  downloaded,
  update,
  dev,
}

class Debug {
  static String _getColorCode(ColorsConsole? color) {
    // COLORS IN CONSOLE: https://stackoverflow.com/a/65622986
    switch (color) {
      case ColorsConsole.black:
        return " \x1B[30m";
      case ColorsConsole.red:
        return " \x1B[31m";
      case ColorsConsole.green:
        return " \x1B[32m";
      case ColorsConsole.yellow:
        return " \x1B[33m";
      case ColorsConsole.blue:
        return " \x1B[34m";
      case ColorsConsole.magenta:
        return " \x1B[35m";
      case ColorsConsole.cyan:
        return " \x1B[36m";
      case ColorsConsole.white:
        return " \x1B[37m";
      case ColorsConsole.standard:
        return " \x1B[0m";
      default:
        return " \x1B[0m";
    }
  }

  /// General/standard log message. Shouldn't be used to log successful operations, errors or updates. Instead it should be used to provide relevant information that do not fall in any of those categories, so it should be rarely used.
  /// If used to print any of the other types of messages, be sure to specify the logType parameter and properly configure the rest of parameters.
  /// Set [useDebugPrint] to true if you need to ensure that the message is printed in the console.
  static void log(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    LogType? logType = LogType.log,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;

    if (stack == null) {
      stack = StackTrace.current;
      stack = stack.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    }
    stack = stack.withoutLines(maxStackTraceRows: maxStackTraceRows ?? _getMaxDefaultStackTraceRowsByType(logType));

    String printMsg = _getFormattedMessageWithStackTrace(stack: stack, messageColor: messageColor, logType: logType, signature: signature, message: message);
    if (useDebugPrint ?? true) {
      debugPrint(printMsg);
    } else {
      // ignore: avoid_print
      print(printMsg);
    }
    // if (logType != LogType.error && logType != LogType.warning && logType != LogType.dev) {
    //   String logMsg = _getMessageWithStackTrace(message, stack: stack, showFullStackTrace: true);
    //   AnalyticsService().logForNextErrorReport(text: logMsg, identifier: logType.toString().split(".").last);
    // }
  }

  /// Used to log successful general operations that are not directly related to the upload or download of resources.
  static void logStart(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.start, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to log successful general operations that are not directly related to the upload or download of resources.
  static void logSuccess(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.success, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to log successful upload operations.
  static void logUploaded(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.uploaded, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to log successful Download operations.
  static void logDownloaded(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.downloaded, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to log updates on the state/configuration of the app.
  static void logUpdate(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.update, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to quickly debug things during development, this messages won't be printed in release mode.
  static void logDev(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = false, ColorsConsole? messageColor, bool? useDebugPrint = true}) {
    if (!_shouldPrint(printInRelease)) return;
    StackTrace stack = StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    log(message, stack: stack, logType: LogType.dev, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
  }

  /// Used to log warnings. Things that didn't go as expected, but the app can still continue working properly.
  /// Use [asAssertionInDevelopment] to configure if the warning should be thrown as an assertion during development or just reported/printed.
  static void logWarning(String message, {String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint = false, StackTrace? stack, bool asAssertionInDevelopment = true}) {
    if (asAssertionInDevelopment && !kReleaseMode) {
      assertion(message, showIf: true, signature: signature /*, stack: stack*/);
    } else {
      if (!_shouldPrint(printInRelease)) return;
      stack ??= StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
      log(message, stack: stack, logType: LogType.warning, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint);
      //AnalyticsService().reportError(error: message, stack: stack, fatal: false);
    }
  }

  /// Used to log warnings. Things that didn't go as expected, but the app can still continue working properly.
  /// Uses assertion by default, but can be configured to just print the warning message.
  /// Use [asAssertionInDevelopment] to configure if the warning should be thrown as an assertion during development or just reported/printed.
  static void logWarningIf(bool showIf, String message, {StackTrace? stack, bool asAssertionInDevelopment = true, String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint = false}) {
    if (asAssertionInDevelopment && !kReleaseMode) {
      assertion(message, showIf: showIf, signature: signature /*, stack: stack*/);
    } else if (showIf) {
      logWarning(message, stack: stack, signature: signature, maxStackTraceRows: maxStackTraceRows, ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint, asAssertionInDevelopment: false);
    }
  }

  /// Used to log errors. Things that didn't go as expected and the app might not continue working properly.
  /// Throws an exception by default, but can be configured to just print the error message.
  /// Use [asException] to configure if the error should be thrown as an exception or just reported/printed.
  static void logError(String message, {bool asException = true, StackTrace? stack, String? signature, int? maxStackTraceRows, int? ignoredFirstStackTraceRows, bool? printInRelease = true, ColorsConsole? messageColor, bool? useDebugPrint = false}) {
    if (!_shouldPrint(printInRelease)) return;
    stack ??= StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
    if (asException) {
      signature != null ? signature += ": " : signature ??= "";
      Error.throwWithStackTrace("$signature$message", stack);
    } else {
      log(message, logType: LogType.error, signature: signature, maxStackTraceRows: maxStackTraceRows, printInRelease: printInRelease, messageColor: messageColor, useDebugPrint: useDebugPrint, stack: stack);
      // AnalyticsService().reportError(error: message, stack: stack, fatal: true);
    }
  }

  /// Used to to disrupt normal execution.
  /// In production code, assertions are ignored, and the arguments to assert aren’t evaluated.
  static void assertion(String message, {required bool showIf, String? signature /*, StackTrace? stack*/
      }) {
    if (!showIf) return;
    signature != null ? signature += ": " : signature ??= "";
    assert(!showIf, "\n$signature$message\n");
    // if (!kDebugMode) {
    //   stack ??= StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows??0 + 1);
    //   AnalyticsService().reportError(error: "Assertion Failed: $message", stack: stack, fatal: true);
    // }
  }

  /// Returns a string with the message with the appropriate colors, contents, ...
  static String _getFormattedMessageWithStackTrace({required String message, required LogType? logType, required StackTrace stack, ColorsConsole? messageColor, String? signature}) {
    // signature ??= '';

    switch (logType) {
      case LogType.log:
        messageColor ??= ColorsConsole.standard;
        signature ??= "🪵 - Log";
        break;
      case LogType.warning:
        messageColor ??= ColorsConsole.yellow;
        signature ??= "⚠️ - Warning";
        break;
      case LogType.error:
        messageColor ??= ColorsConsole.red;
        signature ??= "‼️ - ERROR";
        break;
      case LogType.start:
        messageColor ??= ColorsConsole.green;
        signature ??= "🔰 - Start";
        break;
      case LogType.success:
        messageColor ??= ColorsConsole.green;
        signature ??= "✔ - Success";
        break;
      case LogType.uploaded:
        messageColor ??= ColorsConsole.blue;
        signature ??= "⬆️ - Uploaded";
        break;
      case LogType.downloaded:
        messageColor ??= ColorsConsole.cyan;
        signature ??= "⬇️ - Downloaded";
        break;
      case LogType.update:
        messageColor ??= ColorsConsole.white;
        signature ??= "🔄 - Update";
        break;
      case LogType.dev:
        messageColor ??= ColorsConsole.magenta;
        signature ??= "🟥 - Dev";
        break;
      default:
        messageColor ??= ColorsConsole.standard;
        signature ??= "⏹️";
        break;
    }

    return "${_getColorCode(messageColor)}$signature: ${_getMessageWithStackTrace(message + _getColorCode(ColorsConsole.standard), stack: stack, showFullStackTrace: false)}";
  }

  /// Returns a string with the message and the stack trace.
  static String _getMessageWithStackTrace(
    String message, {
    required StackTrace stack,
    bool showFullStackTrace = false,
    bool useTabsToSeparateLines = false,
  }) {
    // Original code: https://github.com/sanihaq/better_print/blob/master/lib/better_print.dart

    if (message.runtimeType != String) message = message.toString();
    Iterable<String> lines = stack.toString().trimRight().split("\n");
    var list = lines.toList();
    String fullMessage = "$message\n";

    for (int i = 0; i < lines.length; i++) {
      {
        for (int t = i + 1; t > 0; t--) {
          fullMessage = "$fullMessage\t";
        }

        String callLoc = "";
        if (!showFullStackTrace) {
          final splitted = list[i].split(" ");
          callLoc = "${splitted.lastOrNull} [${splitted.first.split("/").lastOrNull} ${splitted.length > 1 ? splitted[1] : ''}]${useTabsToSeparateLines ? ' \t' : '\n'}}";
        } else {
          callLoc = '${list[i]}${useTabsToSeparateLines ? ' \t' : '\n'}';
        }

        fullMessage = "$fullMessage↖ $callLoc"; //↖ //⬑
      }
    }
    return fullMessage;
  }

  static int _getMaxDefaultStackTraceRowsByType(LogType? logType) {
    switch (logType) {
      case LogType.log:
        return 1;
      case LogType.warning:
        return 5;
      case LogType.error:
        return 5;
      case LogType.dev:
        return 3;
      default:
        return 1;
    }
  }

  static bool _shouldPrint(bool? printInRelease) {
    if (kDebugMode || (printInRelease ?? true)) {
      return true;
    }
    return false;
  }
}
