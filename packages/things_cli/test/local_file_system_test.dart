import "dart:io";

import "package:test/test.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/system/file_system.dart";

// This test uses a temporary folder on the real disk, because the permissions are the point of it.
void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync("things_cli_test_"));
  tearDown(() => root.deleteSync(recursive: true));

  test("writes the file atomically, replaces an old one, and leaves no temporary file", () {
    const LocalFileSystem fileSystem = LocalFileSystem(isWindows: false);
    final String path = "${root.path}/things/credentials.json";

    fileSystem.writePrivateString(path, "first");
    fileSystem.writePrivateString(path, "second");

    expect(fileSystem.readString(path), "second");
    expect(Directory("${root.path}/things").listSync().map((FileSystemEntity e) => e.uri.pathSegments.last), <String>["credentials.json"]);
    expect(fileSystem.delete(path), isTrue);
    expect(fileSystem.readString(path), isNull);
    expect(fileSystem.delete(path), isFalse);
  });

  test("only the owner can read the file and the folder that it created", () {
    const LocalFileSystem fileSystem = LocalFileSystem(isWindows: false);
    final String path = "${root.path}/things/credentials.json";

    fileSystem.writePrivateString(path, "secret");

    expect(File(path).statSync().mode & 0x1ff, 0x180); // 0600
    expect(Directory("${root.path}/things").statSync().mode & 0x1ff, 0x1c0); // 0700
  }, testOn: "!windows");

  test("writePublicString replaces a file atomically, creates its folder, and leaves no temporary file", () {
    const LocalFileSystem fileSystem = LocalFileSystem(isWindows: false);
    final String path = "${root.path}/site/things.json";

    fileSystem.writePublicString(path, "{}");
    fileSystem.writePublicString(path, "{\"version\": 1}");

    expect(fileSystem.readString(path), "{\"version\": 1}");
    expect(Directory("${root.path}/site").listSync().map((FileSystemEntity e) => e.uri.pathSegments.last), <String>["things.json"]);
  });

  test("a failed rename leaves no temporary file behind, for both kinds of write", () {
    const LocalFileSystem fileSystem = LocalFileSystem(isWindows: false);
    // A folder where the file should go makes the rename fail.
    final String path = "${root.path}/out/things.json";
    Directory(path).createSync(recursive: true);

    expect(() => fileSystem.writePublicString(path, "{}"), throwsA(isA<CliException>()));
    expect(() => fileSystem.writePrivateString(path, "{}"), throwsA(isA<CliException>()));
    expect(Directory("${root.path}/out").listSync().map((FileSystemEntity e) => e.uri.pathSegments.where((String s) => s.isNotEmpty).last), <String>[
      "things.json",
    ]);
  });
}
