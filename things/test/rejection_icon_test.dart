import "dart:io";

import "package:flutter_test/flutter_test.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/rejection/rejection_icon.dart";

void main() {
  LoggedUserService();

  group("RejectionIcon", () {
    test("every icon points to an SVG file that exists", () {
      for (final RejectionIcon icon in RejectionIcon.values) {
        expect(icon.asset, endsWith(".svg"), reason: icon.name);
        expect(File(icon.asset).existsSync(), isTrue, reason: "${icon.name}: ${icon.asset} is missing");
      }
    });

    test("every icon file is declared in the assets of pubspec.yaml", () {
      final String pubspec = File("pubspec.yaml").readAsStringSync();
      for (final RejectionIcon icon in RejectionIcon.values) {
        final String folder = icon.asset.substring(0, icon.asset.lastIndexOf("/") + 1);
        expect(pubspec, contains("- $folder"), reason: icon.name);
      }
    });

    // The icons must follow the app theme, so they take every colour from currentColor,
    // and they must stay hand-written vector art: no embedded raster, no external font, no editor metadata.
    test("every icon is a plain themable SVG", () {
      for (final RejectionIcon icon in RejectionIcon.values) {
        final String svg = File(icon.asset).readAsStringSync();
        expect(svg, contains('viewBox="0 0 48 48"'), reason: icon.name);
        expect(svg, contains("currentColor"), reason: icon.name);
        expect(RegExp("#[0-9a-fA-F]{3,8}|rgb\\(").hasMatch(svg), isFalse, reason: "${icon.name} has a fixed colour");
        for (final String forbidden in <String>["<image", "<text", "@font-face", "<metadata", "sodipodi", "inkscape", "data:"]) {
          expect(svg.contains(forbidden), isFalse, reason: "${icon.name} contains $forbidden");
        }
      }
    });
  });
}
