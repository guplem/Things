extension StackTraceExtensions on StackTrace {
  StackTrace withoutLines({int ignoredFirstStackTraceRows = 0, int? maxStackTraceRows}) {
    StackTrace stack = this;
    String fullMessage = "";
    Iterable<String> lines = stack.toString().trimRight().split("\n");
    List<String> list = lines.toList();
    for (int i = ignoredFirstStackTraceRows; i < lines.length && i < (maxStackTraceRows ?? lines.length) + ignoredFirstStackTraceRows; i++) {
      String callLoc = "";
      callLoc = "${list[i]}\n";

      fullMessage = "$fullMessage$callLoc";
    }
    StackTrace finalStack = StackTrace.fromString(fullMessage);
    return finalStack;
  }
}
