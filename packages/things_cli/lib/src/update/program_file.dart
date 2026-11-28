import "dart:io";

/// Reads and replaces the program file of `things` itself. Tests replace it with a fake.
abstract interface class ProgramFile {
  /// The bytes of the file at [path].
  List<int> read(String path);

  /// Replaces the program at [path] with [bytes], so that the next start runs the new program.
  ///
  /// Throws a [FileSystemException] when the folder is not writable; the program at [path] is then unchanged.
  void replace(String path, List<int> bytes);

  /// Deletes what an earlier [replace] left behind next to [path]. It never fails.
  void cleanUp(String path);
}

/// The real program file.
///
/// On Linux and macOS, it writes the new program next to the old one and renames it over the old one. The rename is
/// atomic, and the running process keeps its own copy. On Windows, a running `.exe` cannot be overwritten or deleted,
/// but it can be renamed: so it renames the old program aside to `<name>.old`, moves the new one in, and deletes the
/// old one later ([cleanUp]), when it no longer runs.
class LocalProgramFile implements ProgramFile {
  const LocalProgramFile({required this.isWindows});

  final bool isWindows;

  @override
  List<int> read(String path) => File(path).readAsBytesSync();

  @override
  void replace(String path, List<int> bytes) {
    final File temporary = File("$path.new");
    try {
      temporary.writeAsBytesSync(bytes, flush: true);
      if (!isWindows) _makeExecutable(temporary.path);
      if (isWindows) {
        _replaceRunningExe(path, temporary);
      } else {
        temporary.renameSync(path);
      }
    } on Object {
      if (temporary.existsSync()) temporary.deleteSync();
      rethrow;
    }
  }

  void _replaceRunningExe(String path, File temporary) {
    String aside = "$path.old";
    if (FileSystemEntity.typeSync(aside) != FileSystemEntityType.notFound) {
      try {
        File(aside).deleteSync();
      } on FileSystemException {
        // An older program still runs from that file: use another name.
        aside = "$path.old-${DateTime.now().microsecondsSinceEpoch}";
      }
    }
    File(path).renameSync(aside);
    try {
      temporary.renameSync(path);
    } on Object {
      // Put the old program back, so a failed update never leaves no program at all.
      File(aside).renameSync(path);
      rethrow;
    }
    try {
      File(aside).deleteSync();
    } on FileSystemException {
      // This process still runs from it. The next update deletes it.
    }
  }

  @override
  void cleanUp(String path) {
    final File program = File(path);
    final String name = program.uri.pathSegments.last;
    try {
      for (final FileSystemEntity entity in program.parent.listSync()) {
        final String other = entity.uri.pathSegments.last;
        if (entity is File && (other == "$name.new" || other == "$name.old" || other.startsWith("$name.old-"))) {
          try {
            entity.deleteSync();
          } on FileSystemException {
            // Still in use: try again next time.
          }
        }
      }
    } on FileSystemException {
      // The folder cannot be listed: nothing to clean.
    }
  }

  // Dart has no chmod API (see LocalFileSystem). 755 is what install.sh sets.
  static void _makeExecutable(String path) {
    final ProcessResult result = Process.runSync("chmod", <String>["755", path]);
    if (result.exitCode != 0) throw FileSystemException("Cannot make the new program executable", path);
  }
}
