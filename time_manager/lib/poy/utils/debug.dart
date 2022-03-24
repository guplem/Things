import 'package:flutter/material.dart';

class Debug {
  static log(String message, {String signature = "####", int maxStackTraceRows = 2}) {
    print("$signature " + _getMessageWithStackTrace(message));
  }

  static logWarning(String message, {String signature = "####", int maxStackTraceRows = 4}) {
    print("$signature Warning: " + _getMessageWithStackTrace(message, maxStackTraceRows: maxStackTraceRows));
  }

  static logError(String message, {String signature = "####", int maxStackTraceRows = 5}) {
    debugPrint("$signature ERROR: " + _getMessageWithStackTrace(message, maxStackTraceRows: maxStackTraceRows));
  }

  static String _getMessageWithStackTrace(String message, {int maxStackTraceRows = 2}) {
    // Original code: https://github.com/sanihaq/better_print/blob/master/lib/better_print.dart

    if (message.runtimeType != String) message = message.toString();
    final stackTrace = StackTrace.current;
    Iterable<String> lines = stackTrace.toString().trimRight().split('\n');
    var list = lines.toList();
    String fullMessage = '$message\n';

    for (int i = 2; i < lines.length && i < maxStackTraceRows + 2; i++) {
      final splitted = list[i].split(" ");

      for (int t = i; t > 0; t--) {
        fullMessage = "$fullMessage\t";
      }

      final callLoc = "${splitted.last}\n"; //${splitted[splitted.length - 1]}";
      fullMessage = "$fullMessage $callLoc";
    }
    return fullMessage;
  }
}