import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';

class DynamicTheme extends ChangeNotifier {
  static final instance = DynamicTheme(); // Singleton pattern

  ThemeData lastTheme = CustomTheme.defaultTheme;

  Color lastColor = CustomTheme.defaultSeedColor;
  bool lastUseLightMode = CustomTheme.defaultUseLightMode;
  int lastMaterialVersion = CustomTheme.defaultMaterialVersion;

  updateTheme({required Color color, int materialVersion = 3, required bool useLightMode}) {
    if (lastColor != color || lastUseLightMode != useLightMode || lastMaterialVersion != materialVersion) {
      lastTheme = CustomTheme.getTheme(color: color, materialVersion: materialVersion, useLightMode: useLightMode);
      lastColor = color;
      lastUseLightMode = useLightMode;
      lastMaterialVersion = materialVersion;
      notifyListeners();
    }
  }

  static const List<Color> colorOptions = [
    Color(0xFFF44336), // Red
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xff6750a4), // m3BaseColor
    Color(0xFF673AB7), // DeepPurple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF03A9F4), // LightBlue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // LightGreen
    Color(0xFFCDDC39), // Lime
    Color(0xFFFFEB3B), // Yellow
    Color(0xFFFFC107), // Amber
    Color(0xFFFF9800), // Orange
    Color(0xFFFF5722), // DeepOrange
    Color(0xFF795548), // Brown
    Color(0xFF9E9E9E), // Grey
    Color(0xFF607D8B), // BlueGrey
  ];
  static const List<String> colorText = <String>[
    "Red",
    "Pink",
    "Purple",
    "DeepPurple",
    "M3 Baseline",
    "Indigo",
    "Blue",
    "LightBlue",
    "Cyan",
    "Teal",
    "Green",
    "LightGreen",
    "Lime",
    "Yellow",
    "Amber",
    "Orange",
    "DeepOrange",
    "Brown",
    "Grey",
    "BlueGrey",
  ];
}
