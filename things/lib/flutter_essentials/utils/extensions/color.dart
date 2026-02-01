import "package:flutter/material.dart";

extension ColorExtensions on Color {
  /// Returns the color as a hex triplet string (e.g., "#FF5733").
  ///
  /// The alpha channel is not included in the output.
  // https://stackoverflow.com/a/61632770/7927429
  String get asHexTriplet {
    return "#${(toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, "0").toUpperCase()}";
  }

  /// Maps a string to a color from the given [colorList] based on its hash code.
  ///
  /// Useful for generating consistent colors for user avatars, categories, etc.
  ///
  /// Example:
  /// ```dart
  /// Color avatarColor = ColorExtensions.mapStringToColor(
  ///   user.email,
  ///   [Colors.red, Colors.blue, Colors.green],
  /// );
  /// ```
  static Color mapStringToColor(String input, List<Color> colorList) {
    int hash = input.hashCode;
    int index = hash.abs() % colorList.length;
    return colorList[index];
  }

  /// Returns a semi-transparent blur color based on the given [brightness].
  ///
  /// The [brightness] value should be between 0.0 (fully white base) and 1.0 (fully black base).
  /// The result is always at 15% opacity.
  static Color blurColor(double brightness) {
    return Color.alphaBlend(Colors.black.withValues(alpha: brightness), Colors.white).withValues(alpha: 0.15);
  }
}
