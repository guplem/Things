import "package:flutter/foundation.dart";
import "package:things/flutter_essentials/library.dart";

enum ColorsConsole { black, red, green, yellow, blue, magenta, cyan, white, standard }

enum LogType { log, warning, error, start, success, uploaded, downloaded, update, dev }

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
      stack = stack.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 1);
    }
    stack = stack.withoutLines(maxStackTraceRows: maxStackTraceRows ?? _getMaxDefaultStackTraceRowsFor(logType));

    String printMsg = _getFormattedMessageWithStackTrace(
      stack: stack,
      messageColor: messageColor,
      logType: logType,
      signature: signature,
      message: message,
    );
    if (useDebugPrint ?? true) {
      debugPrint(printMsg);
    } else {
      // ignore: avoid_print
      print(printMsg);
    }
  }

  /// Used to log successful general operations that are not directly related to the upload or download of resources.
  static void logStart(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.start,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to log successful general operations that are not directly related to the upload or download of resources.
  static void logSuccess(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.success,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to log successful upload operations.
  static void logUploaded(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.uploaded,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to log successful Download operations.
  static void logDownloaded(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.downloaded,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to log updates on the state/configuration of the app.
  static void logUpdate(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.update,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to quickly debug things during development, this messages won't be printed in release mode.
  static void logDev(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = false,
    ColorsConsole? messageColor,
    bool? useDebugPrint = true,
    StackTrace? stack,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    log(
      message,
      stack: stack,
      logType: LogType.dev,
      signature: signature,
      maxStackTraceRows: maxStackTraceRows,
      ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2,
      printInRelease: printInRelease,
      messageColor: messageColor,
      useDebugPrint: useDebugPrint,
    );
  }

  /// Used to log warnings. Things that didn't go as expected, but the app can still continue working properly.
  /// Use [asAssertionInDevelopment] to configure if the warning should be thrown as an assertion during development or just reported/printed.
  static void logWarning(
    String message, {
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = true,
    ColorsConsole? messageColor,
    bool? useDebugPrint = false,
    StackTrace? stack,
    bool asAssertionInDevelopment = true,
  }) {
    if (asAssertionInDevelopment && !kReleaseMode) {
      signature ??= _getSignatureFor(LogType.warning);
      assertion(message, showIf: true, signature: signature);
    } else {
      if (!_shouldPrint(printInRelease)) return;
      log(
        message,
        stack: stack,
        logType: LogType.warning,
        signature: signature,
        maxStackTraceRows: maxStackTraceRows,
        ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
        printInRelease: printInRelease,
        messageColor: messageColor,
        useDebugPrint: useDebugPrint,
      );
    }
  }

  /// Used to log warnings. Things that didn't go as expected, but the app can still continue working properly.
  /// Uses assertion by default, but can be configured to just print the warning message.
  /// Use [asAssertionInDevelopment] to configure if the warning should be thrown as an assertion during development or just reported/printed.
  static void logWarningIf(
    bool showIf,
    String message, {
    StackTrace? stack,
    bool asAssertionInDevelopment = true,
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = true,
    ColorsConsole? messageColor,
    bool? useDebugPrint = false,
  }) {
    if (asAssertionInDevelopment && !kReleaseMode) {
      signature ??= _getSignatureFor(LogType.warning);
      assertion(message, showIf: showIf, signature: signature);
    } else if (showIf) {
      logWarning(
        message,
        stack: stack,
        signature: signature,
        maxStackTraceRows: maxStackTraceRows,
        ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
        printInRelease: printInRelease,
        messageColor: messageColor,
        useDebugPrint: useDebugPrint,
        asAssertionInDevelopment: false,
      );
    }
  }

  /// Used to log errors. Things that didn't go as expected and the app might not continue working properly.
  /// Throws an exception by default, but can be configured to just print the error message.
  /// Use [asException] to configure if the error should be thrown as an exception or just reported/printed.
  static void logError(
    String message, {
    bool asException = true,
    StackTrace? stack,
    String? signature,
    int? maxStackTraceRows,
    int? ignoredFirstStackTraceRows,
    bool? printInRelease = true,
    ColorsConsole? messageColor,
    bool? useDebugPrint = false,
  }) {
    if (!_shouldPrint(printInRelease)) return;
    if (asException) {
      signature ??= _getSignatureFor(LogType.error);
      stack ??= StackTrace.current.withoutLines(ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 2);
      // This was a try to adding a new line before the error message, but it didn't help much with readability. (no new lines can be added to the throw message)
      // if (kDebugMode) {
      //   print("\n");
      // }
      Error.throwWithStackTrace("$signature$message", stack);
    } else {
      log(
        message,
        logType: LogType.error,
        signature: signature,
        maxStackTraceRows: maxStackTraceRows,
        ignoredFirstStackTraceRows: ignoredFirstStackTraceRows ?? 0 + 3,
        printInRelease: printInRelease,
        messageColor: messageColor,
        useDebugPrint: useDebugPrint,
        stack: stack,
      );
    }
  }

  /// Used to to disrupt normal execution.
  /// In production code, assertions are ignored, and the arguments to assert aren’t evaluated.
  static void assertion(String message, {required bool showIf, String? signature}) {
    if (!showIf) return;
    // This was a try to adding a new line before the assertion message, but it didn't help much with readability. (no new lines can be added to the assert message)
    // if (kDebugMode) {
    //   print("\n");
    // }
    assert(!showIf, "$signature$message");
  }

  static String _getSignatureFor(LogType? logType) {
    String? signature;
    switch (logType) {
      case LogType.log:
        signature ??= "🪵 - Log: ";
        break;
      case LogType.warning:
        signature ??= "⚠️ - Warning: ";
        break;
      case LogType.error:
        signature ??= "‼️ - ERROR: ";
        break;
      case LogType.start:
        signature ??= "🔰 - Start: ";
        break;
      case LogType.success:
        signature ??= "✔ - Success: ";
        break;
      case LogType.uploaded:
        signature ??= "⬆️ - Uploaded: ";
        break;
      case LogType.downloaded:
        signature ??= "⬇️ - Downloaded: ";
        break;
      case LogType.update:
        signature ??= "🔄 - Update: ";
        break;
      case LogType.dev:
        signature ??= "🤙🏽 - Dev: ";
        break;
      default:
        signature ??= "";
        break;
    }
    return signature;
  }

  static ColorsConsole _getColorFor(LogType? logType) {
    ColorsConsole? messageColor;
    switch (logType) {
      case LogType.log:
        messageColor ??= ColorsConsole.standard;
        break;
      case LogType.warning:
        messageColor ??= ColorsConsole.yellow;
        break;
      case LogType.error:
        messageColor ??= ColorsConsole.red;
        break;
      case LogType.start:
        messageColor ??= ColorsConsole.green;
        break;
      case LogType.success:
        messageColor ??= ColorsConsole.green;
        break;
      case LogType.uploaded:
        messageColor ??= ColorsConsole.blue;
        break;
      case LogType.downloaded:
        messageColor ??= ColorsConsole.cyan;
        break;
      case LogType.update:
        messageColor ??= ColorsConsole.white;
        break;
      case LogType.dev:
        messageColor ??= ColorsConsole.magenta;
        break;
      default:
        messageColor ??= ColorsConsole.standard;
        break;
    }
    return messageColor;
  }

  /// Returns a string with the message with the appropriate colors, contents, stack trace, signature, ...
  static String _getFormattedMessageWithStackTrace({
    required String message,
    required LogType? logType,
    required StackTrace stack,
    ColorsConsole? messageColor,
    String? signature,
    bool startWithNewLine = true,
  }) {
    signature ??= _getSignatureFor(logType);
    messageColor ??= _getColorFor(logType);
    return "${startWithNewLine ? "\n" : ""}${_getColorCode(messageColor)}$signature${_getMessageWithStackTrace(message + _getColorCode(ColorsConsole.standard), stack: stack, showFullStackTrace: false)}";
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
      if (list[i].trimAndSetNullIfEmpty == null) continue; // Skip empty lines

      for (int t = i + 1; t > 0; t--) {
        fullMessage = "$fullMessage\t";
      }

      String callLoc = "";
      if (!showFullStackTrace) {
        final split = list[i].split(" ");
        callLoc =
            "${split.lastOrNull} [${split.first.split('/').lastOrNull} ${split.length > 1 ? split[1] : ''}]${useTabsToSeparateLines ? ' \t' : '\n'}";
      } else {
        callLoc = '${list[i]}${useTabsToSeparateLines ? ' \t' : '\n'}';
      }

      fullMessage = "$fullMessage↖ $callLoc"; //↖ //⬑
    }
    return fullMessage;
  }

  static int _getMaxDefaultStackTraceRowsFor(LogType? logType) {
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
    if (kDebugMode || (printInRelease ?? false)) {
      return true;
    }
    return false;
  }
}
