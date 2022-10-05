import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';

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
    Color(0xff6750a4), // m3BaseColor
    Colors.blue,
    Colors.teal, // 0xFF009688
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.pink
  ];
  static const List<String> colorText = <String>[
    "M3 Baseline",
    "Blue",
    "Teal",
    "Green",
    "Yellow",
    "Orange",
    "Pink",
  ];
}
