import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';

class DynamicTheme extends ChangeNotifier {
  static final instance = DynamicTheme(); // Singleton pattern

  ThemeData lastTheme = CustomTheme.defaultTheme;

  ThemeData updateTheme({required Color color, bool useMaterial3 = true, required bool useLightMode}) {
    lastTheme = CustomTheme.getTheme(color: color, useMaterial3: useMaterial3, useLightMode: useLightMode);
    notifyListeners();
    return lastTheme;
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
