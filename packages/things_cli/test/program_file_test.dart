import "dart:io";

import "package:test/test.dart";
import "package:things_cli/src/update/program_file.dart";

/// These tests use a real temporary folder: the point of [LocalProgramFile] is how renames behave on a real disk.
/// The Windows path runs here on Linux too. The one thing that only Windows shows (a running .exe cannot be
/// overwritten, only renamed) is proven by the Windows install smoke job, which updates a running things.exe.
void main() {
  late Directory folder;
  late String program;

  setUp(() {
    folder = Directory.systemTemp.createTempSync("things-program-file-");
    program = "${folder.path}/things";
    File(program).writeAsStringSync("old");
  });

  tearDown(() {
    if (Platform.isLinux || Platform.isMacOS) Process.runSync("chmod", <String>["-R", "u+w", folder.path]);
    folder.deleteSync(recursive: true);
  });

  List<String> names() => folder.listSync().map((FileSystemEntity e) => e.uri.pathSegments.where((String s) => s.isNotEmpty).last).toList()..sort();

  group("on Linux and macOS", () {
    const LocalProgramFile programFile = LocalProgramFile(isWindows: false);

    test("replaces the program with an executable file and leaves nothing else behind", () {
      programFile.replace(program, "new".codeUnits);

      expect(File(program).readAsStringSync(), "new");
      expect(names(), <String>["things"]);
      // 0x49 = the execute bits for owner, group and others (755 sets all three).
      expect(File(program).statSync().mode & 0x49, 0x49);
    }, testOn: "linux || mac-os");

    test(
      "leaves the program unchanged, and no temporary file, when the folder is not writable",
      () {
        Process.runSync("chmod", <String>["555", folder.path]);
        expect(() => programFile.replace(program, "new".codeUnits), throwsA(isA<FileSystemException>()));
        expect(File(program).readAsStringSync(), "old");
        expect(names(), <String>["things"]);
      },
      testOn: "linux || mac-os",
      skip: _isRoot() ? "root can write in any folder" : false,
    );
  });

  group("on Windows (renames the running program aside)", () {
    const LocalProgramFile programFile = LocalProgramFile(isWindows: true);

    test("moves the new program in and deletes the old one when nothing runs from it", () {
      programFile.replace(program, "new".codeUnits);

      expect(File(program).readAsStringSync(), "new");
      expect(names(), <String>["things"]);
    });

    test("uses another name when an older aside copy cannot be deleted (it still runs)", () {
      // A folder named things.old cannot be deleted as a file, like a things.old that still runs on Windows.
      Directory("$program.old/busy").createSync(recursive: true);

      programFile.replace(program, "new".codeUnits);

      expect(File(program).readAsStringSync(), "new");
      expect(names().where((String n) => n.startsWith("things.old-")), isEmpty, reason: "the new aside copy is deleted once nothing runs from it");
      expect(Directory("$program.old").existsSync(), isTrue);
    });

    test("cleanUp deletes the leftovers of earlier updates, and nothing else", () {
      for (final String leftover in <String>["things.old", "things.old-123", "things.new"]) {
        File("${folder.path}/$leftover").writeAsStringSync("x");
      }
      File("${folder.path}/other.old").writeAsStringSync("keep");

      programFile.cleanUp(program);

      expect(names(), <String>["other.old", "things"]);
    });
  });
}

bool _isRoot() {
  if (!(Platform.isLinux || Platform.isMacOS)) return false;
  final ProcessResult result = Process.runSync("id", <String>["-u"]);
  return result.stdout.toString().trim() == "0";
}
