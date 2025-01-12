extension StackTraceExtensions on StackTrace {
  StackTrace withoutLines({int ignoredFirstStackTraceRows = 0, int? maxStackTraceRows}) {
    if (maxStackTraceRows != null && maxStackTraceRows <= 0) {
      return StackTrace.empty;
    }

    StackTrace stack = this;
    String fullMessage = "";
    Iterable<String> lines = stack.toString().trimRight().split("\n");
    List<String> list = lines.toList();
    maxStackTraceRows ??= lines.length;

    for (int i = ignoredFirstStackTraceRows; i < lines.length && i < maxStackTraceRows + ignoredFirstStackTraceRows; i++) {
      String callLoc = "${list[i]}\n";
      fullMessage = "$fullMessage$callLoc";
    }

    StackTrace finalStack = StackTrace.fromString(fullMessage);
    return finalStack;
  }
}
