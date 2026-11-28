import "dart:io";

import "package:things_cli/src/cli_exception.dart";

/// The file operations that the CLI needs. Tests replace it with an in-memory fake.
abstract interface class FileSystem {
  /// Returns the contents of the file at [path], or null if it does not exist.
  String? readString(String path);

  /// Replaces the file at [path] atomically. Only the owner can read the file where the platform supports it.
  void writePrivateString(String path, String contents);

  /// Replaces the file at [path] atomically, with the default permissions, so other programs (a web server) can read it.
  void writePublicString(String path, String contents);

  /// Deletes the file at [path] and returns whether it existed.
  bool delete(String path);

  /// Whether a folder exists at [path].
  bool directoryExists(String path);

  /// [path] made absolute against the current folder, so it stays valid when the program runs from elsewhere.
  String absolutePath(String path);
}

/// The real file system.
class LocalFileSystem implements FileSystem {
  const LocalFileSystem({required this.isWindows});

  final bool isWindows;

  @override
  String? readString(String path) {
    final File file = File(path);
    return file.existsSync() ? file.readAsStringSync() : null;
  }

  @override
  void writePrivateString(String path, String contents) {
    final File target = File(path);
    final Directory folder = target.parent;
    try {
      if (!folder.existsSync()) {
        folder.createSync(recursive: true);
        // Only restrict a folder that the CLI created: a --config-dir can point to a folder that the person shares with other tools.
        _restrict(folder.path, "700");
      }
      // Write next to the target and rename, so a crash never leaves a half-written file.
      _writeThroughTemporary(path, (File temporary) {
        temporary.writeAsStringSync("");
        // Restrict the empty file before the secret goes in, so no other user can open it in between.
        _restrict(temporary.path, "600");
        temporary.writeAsStringSync(contents, flush: true);
      });
    } on FileSystemException catch (e) {
      throw CliException(ErrorCode.configWriteFailed, "Cannot write the file $path: ${e.osError?.message ?? e.message}");
    }
  }

  @override
  void writePublicString(String path, String contents) {
    final File target = File(path);
    try {
      target.parent.createSync(recursive: true);
      // Write next to the target and rename, so a reader never sees a half-written file.
      _writeThroughTemporary(path, (File temporary) => temporary.writeAsStringSync(contents, flush: true));
    } on FileSystemException catch (e) {
      throw CliException(ErrorCode.fileWriteFailed, "Cannot write the file $path: ${e.osError?.message ?? e.message}");
    }
  }

  @override
  bool delete(String path) {
    final File file = File(path);
    if (!file.existsSync()) return false;
    file.deleteSync();
    return true;
  }

  @override
  bool directoryExists(String path) => Directory(path).existsSync();

  @override
  String absolutePath(String path) => File(path).absolute.path;

  // Writes a temporary file next to [path] with [write], then renames it over [path].
  // When any step fails, it deletes the temporary file, so no copy of the contents stays behind.
  static void _writeThroughTemporary(String path, void Function(File temporary) write) {
    final File temporary = File("$path.tmp-$pid");
    try {
      write(temporary);
      temporary.renameSync(path);
    } on Object {
      if (temporary.existsSync()) temporary.deleteSync();
      rethrow;
    }
  }

  // Dart has no chmod API. On Windows, the default %APPDATA% folder is already private to the user.
  void _restrict(String path, String mode) {
    if (isWindows) return;
    final ProcessResult result = Process.runSync("chmod", <String>[mode, path]);
    if (result.exitCode != 0) {
      throw CliException(ErrorCode.configWriteFailed, "Cannot restrict the permissions of $path.");
    }
  }
}
