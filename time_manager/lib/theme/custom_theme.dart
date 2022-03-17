import 'package:flutter/material.dart';

class CustomTheme {
  CustomTheme._();

  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSwatch(
          accentColor: const Color(0xff00B267),
        ),
        scaffoldBackgroundColor: const Color(0xFFFCFCFC),
        appBarTheme: AppBarTheme(
          elevation: 0, // This property controls the size of the shadow below the app bar.
          backgroundColor: Colors.white,
          centerTitle: true,
          //iconTheme: const IconThemeData(color: Colors.black),
          titleTextStyle: textTheme.headline6!.copyWith(color: Colors.black),
        ),
        //buttonTheme: ButtonThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff09c793))),
        //floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: Color(0xff09c793)),
        //textButtonTheme: TextButtonThemeData(style: ButtonStyle(foregroundColor: MaterialStateProperty.all<Color>(const Color(0xff09c793)))),
        textTheme: textTheme,
      );

  static get loadingPlaceHolderColor => Colors.black12;

  static TextTheme get textTheme {
    // INFO https://api.flutter.dev/flutter/material/TextTheme-class.html#:~:text=The%202018%20spec%20has%20thirteen%20text%20styles%3A
    return const TextTheme(
      // Const available bc not using Google Fonts

      /// Extremely large text.
      headline1: TextStyle(
        fontFamily: "Poppins",
        fontSize: 22,
        fontWeight: FontWeight.w600, // "semi bold"
        color: Color(0xFF3F4765),
      ),

      /// Very, very large text. the date in the dialog shown by [showDatePicker].
      headline2: TextStyle(
        fontFamily: "Poppins",
        fontSize: 22,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF3F4765),
      ),

      /// Very large text.
      headline3: TextStyle(
        fontFamily: "Poppins",
        fontSize: 20,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF3F4765),
      ),

      /// Large text
      headline4: TextStyle(
        fontFamily: "Poppins",
        fontSize: 18,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF3F4765),
      ),

      /// large text in dialogs (e.g., the month and year in the dialog shown by [showDatePicker]).
      headline5: TextStyle(
        fontFamily: "Poppins",
        fontSize: 16,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF3F4765),
      ),

      /// primary text in app bars and dialogs (e.g., [AppBar.title] and [AlertDialog.title]).
      headline6: TextStyle(
        fontFamily: "Poppins",
        fontSize: 14,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF3F4765),
      ),

      /// primary text in lists (e.g., [ListTile.title]).
      subtitle1: TextStyle(
        fontFamily: "Poppins",
        fontSize: 12,
        fontWeight: FontWeight.w500, // medium
        color: Color(0xFF8991AC),
      ),

      /// medium emphasis text that's a little smaller than [subtitle1].
      subtitle2: TextStyle(
        fontFamily: "Poppins",
        fontSize: 10,
        fontWeight: FontWeight.w400, // regular
        color: Color(0xFF8991AC),
      ),

      /// emphasizing text that would otherwise be [bodyText2].
      bodyText1: TextStyle(
        fontFamily: "Poppins",
        fontSize: 15,
        fontWeight: FontWeight.w500, // regular
        color: Color(0xFF717B9D),
      ),

      /// default text style for [Material].
      bodyText2: TextStyle(
        fontFamily: "Poppins",
        fontSize: 14,
        fontWeight: FontWeight.w400, // regular
        color: Color(0xFF717B9D),
      ),

      /// text on Buttons, by default on [ElevatedButton], [TextButton] and [OutlinedButton].
      button: TextStyle(
        fontFamily: "Poppins",
        fontSize: 14,
        fontWeight: FontWeight.w400, // regular
      ),

      /// auxiliary text associated with images, small dates, ... (tags...)
      caption: TextStyle(
        fontFamily: "Poppins",
        fontSize: 12,
        fontWeight: FontWeight.w400, // regular
        color: Color(0xFF3F4765),
      ),

      /// captions or to introduce a (larger) headline
      overline: TextStyle(
        fontFamily: "Poppins",
        fontSize: 12,
        fontWeight: FontWeight.w600, // "semi bold"
        color: Color(0xFF3F4765),
      ),
    );
  }
}
