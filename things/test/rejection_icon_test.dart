import "dart:io";

import "package:flutter/material.dart";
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

    // The icons must follow the app theme, so every colour in them is a placeholder of a ColorScheme role,
    // and they must stay hand-drawn vector art: filled shapes only, no embedded raster, no external font, no editor metadata.
    test("every icon is a plain SVG whose colours are all theme placeholders", () {
      for (final RejectionIcon icon in RejectionIcon.values) {
        final String svg = File(icon.asset).readAsStringSync();
        expect(svg, contains('viewBox="0 0 96 96"'), reason: icon.name);
        final Iterable<String> colours = RegExp("#[0-9a-fA-F]{6}\\b").allMatches(svg).map((Match m) => m.group(0)!);
        expect(colours, isNotEmpty, reason: icon.name);
        for (final String colour in colours) {
          final int argb = 0xFF000000 | int.parse(colour.substring(1), radix: 16);
          expect(RejectionIconColors.roles.containsKey(argb), isTrue, reason: "${icon.name} uses $colour, which is not a theme placeholder");
        }
        expect(
          RegExp("#[0-9a-fA-F]{3}\\b|#[0-9a-fA-F]{8}\\b|rgb\\(|currentColor").hasMatch(svg),
          isFalse,
          reason: "${icon.name} has a colour outside the placeholders",
        );
        for (final String forbidden in <String>[
          "<image",
          "<text",
          "@font-face",
          "<metadata",
          "sodipodi",
          "inkscape",
          "data:",
          "stroke",
          "opacity",
          "filter",
          "Gradient",
        ]) {
          expect(svg.contains(forbidden), isFalse, reason: "${icon.name} contains $forbidden");
        }
      }
    });
  });

  group("RejectionIconColors", () {
    final ColorScheme light = ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50));
    final ColorScheme dark = ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50), brightness: Brightness.dark);

    test("maps each placeholder to its role in the given scheme", () {
      for (final ColorScheme scheme in <ColorScheme>[light, dark]) {
        final RejectionIconColors mapper = RejectionIconColors(scheme);
        expect(mapper.substitute(null, "path", "fill", const Color(0xFF65558F)), scheme.primary);
        expect(mapper.substitute(null, "path", "fill", const Color(0xFFFFFFFF)), scheme.onPrimary);
        expect(mapper.substitute(null, "circle", "fill", const Color(0xFFFFD9E3)), scheme.tertiaryContainer);
        expect(mapper.substitute(null, "circle", "fill", const Color(0xFFFFFFFD)), scheme.onError);
      }
    });

    test("leaves any other colour unchanged", () {
      expect(RejectionIconColors(light).substitute(null, "path", "fill", const Color(0xFF123456)), const Color(0xFF123456));
    });

    test("is equal for equal schemes, so the SVG cache can reuse a picture", () {
      expect(RejectionIconColors(light), RejectionIconColors(ColorScheme.fromSeed(seedColor: const Color(0xFF4CAF50))));
      expect(RejectionIconColors(light), isNot(RejectionIconColors(dark)));
    });
  });
}
