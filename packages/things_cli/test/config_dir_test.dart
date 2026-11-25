import "package:test/test.dart";
import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/config/config_dir.dart";

void main() {
  group("resolveConfigDir", () {
    test("uses the --config-dir option first", () {
      final String dir = resolveConfigDir(option: "/opt/a", environment: <String, String>{"THINGS_CONFIG_DIR": "/opt/b"}, isWindows: false);
      expect(dir, "/opt/a");
    });

    test("uses THINGS_CONFIG_DIR when there is no option", () {
      final String dir = resolveConfigDir(
        option: null,
        environment: <String, String>{"THINGS_CONFIG_DIR": "/opt/b", "HOME": "/home/me"},
        isWindows: false,
      );
      expect(dir, "/opt/b");
    });

    test("ignores empty values", () {
      final String dir = resolveConfigDir(
        option: "",
        environment: <String, String>{"THINGS_CONFIG_DIR": "", "XDG_CONFIG_HOME": "", "HOME": "/home/me"},
        isWindows: false,
      );
      expect(dir, "/home/me/.config/things");
    });

    test("uses XDG_CONFIG_HOME on Linux and macOS", () {
      final String dir = resolveConfigDir(
        option: null,
        environment: <String, String>{"XDG_CONFIG_HOME": "/xdg", "HOME": "/home/me"},
        isWindows: false,
      );
      expect(dir, "/xdg/things");
    });

    test("falls back to ~/.config/things on Linux and macOS", () {
      expect(resolveConfigDir(option: null, environment: <String, String>{"HOME": "/Users/me"}, isWindows: false), "/Users/me/.config/things");
    });

    test("uses %APPDATA%\\things on Windows and ignores the Unix variables", () {
      final String dir = resolveConfigDir(
        option: null,
        environment: <String, String>{"APPDATA": r"C:\Users\me\AppData\Roaming", "XDG_CONFIG_HOME": "/xdg", "HOME": "/home/me"},
        isWindows: true,
      );
      expect(dir, r"C:\Users\me\AppData\Roaming\things");
    });

    test("fails with config_dir_unknown when no variable gives a folder", () {
      expect(
        () => resolveConfigDir(option: null, environment: <String, String>{}, isWindows: true),
        throwsA(isA<CliException>().having((CliException e) => e.code, "code", ErrorCode.configDirUnknown)),
      );
      expect(
        () => resolveConfigDir(option: null, environment: <String, String>{}, isWindows: false),
        throwsA(isA<CliException>().having((CliException e) => e.code, "code", ErrorCode.configDirUnknown)),
      );
    });
  });
}
