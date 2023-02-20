import 'package:flutter/foundation.dart';

// COLORS IN CONSOLE: https://stackoverflow.com/a/65622986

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

class Debug {
  static String _getColorCode(ColorsConsole color) {
    switch (color) {
      case ColorsConsole.black:
        return "\x1B[30m";
      case ColorsConsole.red:
        return "\x1B[31m";
      case ColorsConsole.green:
        return "\x1B[32m";
      case ColorsConsole.yellow:
        return "\x1B[33m";
      case ColorsConsole.blue:
        return "\x1B[34m";
      case ColorsConsole.magenta:
        return "\x1B[35m";
      case ColorsConsole.cyan:
        return "\x1B[36m";
      case ColorsConsole.white:
        return "\x1B[37m";
      case ColorsConsole.standard:
        return "\x1B[0m";
    }
  }

  static log(String message,
      {String signature = "··· ", int ignoredFirstStackTraceRows = 2, int maxStackTraceRows = 1, bool printInRelease = false, ColorsConsole messageColor = ColorsConsole.standard}) {
    if (kDebugMode || printInRelease) {
      // ignore: avoid_print
      print(
          "${_getColorCode(messageColor)}$signature${_getMessageWithStackTrace(message + _getColorCode(ColorsConsole.standard), ignoredFirstStackTraceRows: ignoredFirstStackTraceRows, maxStackTraceRows: maxStackTraceRows, showFullStackTrace: false)}");
    }
  }

  static logSuccess(String message, {String signature = "✔ ", int maxStackTraceRows = 1, int ignoredFirstStackTraceRows = 3, showFullStackTrace = false, messageColor = ColorsConsole.green}) {
    log(message, signature: signature, ignoredFirstStackTraceRows: ignoredFirstStackTraceRows, maxStackTraceRows: maxStackTraceRows, messageColor: messageColor);
  }

  /// Used to quickly debug things during development
  static logDev(String message, {String signature = "🟥 ", int maxStackTraceRows = 1, int ignoredFirstStackTraceRows = 3, showFullStackTrace = false, messageColor = ColorsConsole.magenta}) {
    if (kDebugMode) log(message, signature: signature, ignoredFirstStackTraceRows: ignoredFirstStackTraceRows, maxStackTraceRows: maxStackTraceRows, messageColor: messageColor);
  }

  static logWarning(String message, {String signature = "‼️", int maxStackTraceRows = 4}) {
    String msg = "${signature}Warning: ${_getMessageWithStackTrace(message, maxStackTraceRows: maxStackTraceRows)}";
    debugPrint('\x1B[33m$msg\x1B[0m');
  }

  static logError(String message, {String signature = "⚠️", int maxStackTraceRows = 5, showFullStackTrace = false}) {
    String msg = "${signature}ERROR: ${_getMessageWithStackTrace(message, maxStackTraceRows: maxStackTraceRows)}";
    debugPrint('\x1B[31m$msg\x1B[0m');
  }

  static String _getMessageWithStackTrace(String message, {int ignoredFirstStackTraceRows = 2, int maxStackTraceRows = 2, bool showFullStackTrace = false}) {
    // Original code: https://github.com/sanihaq/better_print/blob/master/lib/better_print.dart

    if (message.runtimeType != String) message = message.toString();
    final stackTrace = StackTrace.current;
    Iterable<String> lines = stackTrace.toString().trimRight().split('\n');
    var list = lines.toList();
    String fullMessage = '$message\n';

    for (int i = ignoredFirstStackTraceRows; i < lines.length && i < maxStackTraceRows + ignoredFirstStackTraceRows; i++) {
      for (int t = i + 1 - ignoredFirstStackTraceRows; t > 0; t--) {
        fullMessage = "$fullMessage\t";
      }

      String callLoc = "";
      if (!showFullStackTrace) {
        final splitted = list[i].split(" ");
        callLoc = "${splitted.last} [${splitted.first.split("/").last} ${splitted[1]}]\n";
      } else {
        callLoc = "${list[i]}\n";
      }

      // Tying to make the messages clickable. Didn't work...
      // String localString = "packages/tunzaa_marketplace";
      // if (callLoc.startsWith(localString)) {
      //   callLoc = callLoc.replaceFirst(localString, "lib");
      // }

      fullMessage = "$fullMessage↖ $callLoc"; //↖ //⬑
    }
    return fullMessage;
  }
}
