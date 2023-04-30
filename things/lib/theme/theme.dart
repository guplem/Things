import 'package:flutter/material.dart';
import 'package:things/theme/dynamic_theme.dart';

class ThemeCustom {
  ThemeCustom._();

  // ROOT VALUES
  /// Space that must exist between cards (from M3 specs)
  static const double spaceVertical = 8; //Should be 8
  /// An in-between space intended to be used when an equal (horizontally and vertically) padding is needed
  static const double spaceSquared = spaceVertical * 1.5; //Should be 12
  /// Used for padding a whole page or elements inside elements (like cards in a full-page scaffold)
  static const double spaceHorizontal = spaceVertical * 1.6; //Originally, it was intended to be 16, but it felt like too much
  /// Used to separate element that are in the same horizontal row one next to the other
  static const double spaceInlineHorizontal = spaceVertical; //Should be 16

  //COMMON SPACES
  /// https://m3.material.io/components/cards/specs#:~:text=16dp-,Padding%20between%20cards,-8dp%20max (M3 specs)
  static const double spaceBetweenCards = spaceVertical; //Should be 8

  // COMMON PADDINGS
  static const EdgeInsets paddingVertical = EdgeInsets.symmetric(vertical: spaceVertical);
  static const EdgeInsets paddingHorizontal = EdgeInsets.symmetric(horizontal: spaceHorizontal);
  static const EdgeInsets paddingFullPage = EdgeInsets.symmetric(vertical: spaceVertical, horizontal: spaceHorizontal);
  static const EdgeInsets paddingSquaredStandard = EdgeInsets.all(spaceSquared);
  static const EdgeInsets paddingStandard = EdgeInsets.symmetric(horizontal: spaceHorizontal, vertical: spaceVertical);
  static const EdgeInsets paddingInnerCard = EdgeInsets.symmetric(horizontal: spaceVertical * 1.25, vertical: spaceVertical * 1.25);

  // STANDARD BORDER RADIUS
  static BorderRadius borderRadiusStandard = BorderRadius.circular(borderRadiusStandardValue);
  static BorderRadius borderRadiusFullyRounded = BorderRadius.circular(999999);
  static double borderRadiusStandardValue = 12; //INFO: https://m3.material.io/styles/shape/shape-scale-tokens

  // THEME SETTINGS
  static ThemeData get defaultTheme => getTheme(color: defaultSeedColor, useLightMode: defaultUseLightMode, materialVersion: defaultMaterialVersion);

  static Color get defaultSeedColor => DynamicTheme.colorOptions[9]; // Teal
  static bool get defaultUseLightMode => true;

  static int get defaultMaterialVersion => 3;

  static ThemeData getTheme({required Color color, int materialVersion = 3, required bool useLightMode}) {
    // ColorScheme colorScheme = ColorScheme.fromSeed(
    //   seedColor: color,
    // );

    // Color modifications
    // colorScheme = colorScheme.copyWith(
    //   // surface: colorScheme.surfaceVariant.withOpacity(0.3),
    //   onSurface: colorScheme.onSurfaceVariant,
    // );

    ThemeData themeData = ThemeData(
      typography: Typography.material2021(),
      // colorScheme: colorScheme,
      colorSchemeSeed: color,
      useMaterial3: materialVersion == 3,
      brightness: useLightMode ? Brightness.light : Brightness.dark,
    );

    if (materialVersion == 3) {
      Color surfaceColor = ElevationOverlay.applySurfaceTint(themeData.colorScheme.surface, themeData.colorScheme.surfaceTint, 1);
      themeData = themeData.copyWith(
        colorScheme: themeData.colorScheme.copyWith(
          surface: surfaceColor,
          onSurface: themeData.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return themeData;
  }

  // THEME SHORTCUTS
  static of(BuildContext context) => Theme.of(context);

  static ColorScheme colorScheme(BuildContext context) => ThemeCustom.of(context).colorScheme;

  static TextTheme textTheme(BuildContext context) => ThemeCustom.of(context).textTheme;

  static SliderThemeData sliderTheme(BuildContext context) => SliderTheme.of(context);

// *********** THEME FROM OLD APP ***********
// static ThemeData get theme => ThemeData(
//   colorScheme: ColorScheme.fromSwatch(
//     primarySwatch: generateMaterialColor(const Color(0xff00B267)), // Ma molao: 0xffa76dee
//   ),
//   scaffoldBackgroundColor: const Color(0xFFFCFCFC),
//   appBarTheme: AppBarTheme(
//     elevation: 0, // This property controls the size of the shadow below the app bar.
//     backgroundColor: Colors.white,
//     centerTitle: true,
//     iconTheme: const IconThemeData(color: Color(0xFF3F4765)),
//     titleTextStyle: textTheme.headline6!.copyWith(color: Colors.black),
//   ),
//   //buttonTheme: ButtonThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff09c793))),
//   //floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Color(0xff09c793)),
//   //textButtonTheme: TextButtonThemeData(style: ButtonStyle(foregroundColor: MaterialStateProperty.all<Color>(const Color(0xff09c793)))),
//   textTheme: textTheme,
// );

// static get loadingPlaceHolderColor => Colors.black12;

// static TextTheme get textTheme {
//   // INFO https://api.flutter.dev/flutter/material/TextTheme-class.html#:~:text=The%202018%20spec%20has%20thirteen%20text%20styles%3A
//   return const TextTheme(
//     // Const available bc not using Google Fonts
//
//     /// Extremely large text.
//     headline1: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 22,
//       fontWeight: FontWeight.w600, // "semi bold"
//       color: Color(0xFF3F4765),
//     ),
//
//     /// Very, very large text. the date in the dialog shown by [showDatePicker].
//     headline2: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 22,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF3F4765),
//     ),
//
//     /// Very large text.
//     headline3: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 20,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF3F4765),
//     ),
//
//     /// Large text
//     headline4: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 18,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF3F4765),
//     ),
//
//     /// large text in dialogs (e.g., the month and year in the dialog shown by [showDatePicker]).
//     headline5: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 16,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF3F4765),
//     ),
//
//     /// primary text in app bars and dialogs (e.g., [AppBar.title] and [AlertDialog.title]).
//     headline6: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 14,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF3F4765),
//     ),
//
//     /// primary text in lists (e.g., [ListTile.title]).
//     subtitle1: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 12,
//       fontWeight: FontWeight.w500, // medium
//       color: Color(0xFF8991AC),
//     ),
//
//     /// medium emphasis text that's a little smaller than [subtitle1].
//     subtitle2: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 10,
//       fontWeight: FontWeight.w400, // regular
//       color: Color(0xFF8991AC),
//     ),
//
//     /// emphasizing text that would otherwise be [bodyText2].
//     bodyText1: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 15,
//       fontWeight: FontWeight.w500, // regular
//       color: Color(0xFF717B9D),
//     ),
//
//     /// default text style for [Material].
//     bodyText2: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 14,
//       fontWeight: FontWeight.w400, // regular
//       color: Color(0xFF717B9D),
//     ),
//
//     /// text on Buttons, by default on [ElevatedButton], [TextButton] and [OutlinedButton].
//     button: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 14,
//       fontWeight: FontWeight.w400, // regular
//     ),
//
//     /// auxiliary text associated with images, small dates, ... (tags...)
//     caption: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 12,
//       fontWeight: FontWeight.w400, // regular
//       color: Color(0xFF3F4765),
//     ),
//
//     /// captions or to introduce a (larger) headline
//     overline: TextStyle(
//       fontFamily: "Poppins",
//       fontSize: 12,
//       fontWeight: FontWeight.w600, // "semi bold"
//       color: Color(0xFF3F4765),
//     ),
//   );
// }

///////////////// Custom color generation  /////////////////
//
// static MaterialColor generateMaterialColor(Color color) {
//   return MaterialColor(color.value, {
//     50: tintColor(color, 0.9),
//     100: tintColor(color, 0.8),
//     200: tintColor(color, 0.6),
//     300: tintColor(color, 0.4),
//     400: tintColor(color, 0.2),
//     500: color,
//     600: shadeColor(color, 0.1),
//     700: shadeColor(color, 0.2),
//     800: shadeColor(color, 0.3),
//     900: shadeColor(color, 0.4),
//   });
// }
//
// static int tintValue(int value, double factor) =>
//     max(0, min((value + ((255 - value) * factor)).round(), 255));
//
// static Color tintColor(Color color, double factor) => Color.fromRGBO(
//     tintValue(color.red, factor),
//     tintValue(color.green, factor),
//     tintValue(color.blue, factor),
//     1);
//
// static int shadeValue(int value, double factor) =>
//     max(0, min(value - (value * factor).round(), 255));
//
// static Color shadeColor(Color color, double factor) => Color.fromRGBO(
//     shadeValue(color.red, factor),
//     shadeValue(color.green, factor),
//     shadeValue(color.blue, factor),
//     1);
}
