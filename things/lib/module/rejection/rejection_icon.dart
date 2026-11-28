import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";

/// The original icons of the rejection page, one per reason a Thing was rejected.
/// Each file is a hand-drawn SVG. Paint it with [RejectionIconColors], so it takes the colours of the theme.
enum RejectionIcon {
  need,
  dependency,
  time,
  schedule,
  frequency,
  importance,
  status;

  String get asset => "assets/icons/rejection_$name.svg";
}

/// Swaps the placeholder colours of the rejection icons for the roles of the current [ColorScheme].
///
/// Each SVG uses the light Material 3 baseline value of a role as the placeholder for that role.
/// The icons thus follow the seed colour that the person picks, in light and in dark mode, like a Material You illustration.
/// Three roles share white in the baseline, so `onTertiary` and `onError` use the near-white values `#FFFFFE` and `#FFFFFD`.
@immutable
class RejectionIconColors extends ColorMapper {
  const RejectionIconColors(this.scheme);

  final ColorScheme scheme;

  /// The placeholder colour (as ARGB) of each role that the icons may use.
  static final Map<int, Color Function(ColorScheme scheme)> roles = <int, Color Function(ColorScheme scheme)>{
    0xFF65558F: (ColorScheme s) => s.primary,
    0xFFFFFFFF: (ColorScheme s) => s.onPrimary,
    0xFFE9DDFF: (ColorScheme s) => s.primaryContainer,
    0xFF4D3D75: (ColorScheme s) => s.onPrimaryContainer,
    0xFFCFBDFE: (ColorScheme s) => s.primaryFixedDim,
    0xFFE8DEF8: (ColorScheme s) => s.secondaryContainer,
    0xFF7E5260: (ColorScheme s) => s.tertiary,
    0xFFFFFFFE: (ColorScheme s) => s.onTertiary,
    0xFFFFD9E3: (ColorScheme s) => s.tertiaryContainer,
    0xFFBA1A1A: (ColorScheme s) => s.error,
    0xFFFFFFFD: (ColorScheme s) => s.onError,
  };

  @override
  Color substitute(String? id, String elementName, String attributeName, Color color) {
    final Color Function(ColorScheme scheme)? role = roles[color.toARGB32()];
    return role == null ? color : role(scheme);
  }

  // flutter_svg caches each parsed picture by its colour mapper, so equal schemes must give equal mappers.
  @override
  bool operator ==(Object other) => other is RejectionIconColors && other.scheme == scheme;

  @override
  int get hashCode => scheme.hashCode;
}
