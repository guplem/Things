import "package:things/flutter_essentials/library.dart";

extension DoubleExtensions on double {
  /// Converts this double to a string with decimal places only if needed.
  ///
  /// If the number is effectively an integer (e.g., 5.0, 5.00), returns the
  /// integer representation as a string (e.g., "5").
  ///
  /// Otherwise, returns the number formatted with [desiredDecimals] decimal places.
  ///
  /// Example:
  /// ```dart
  /// 5.0.toStringWithDecimalsIfNotInteger()     // Returns "5"
  /// 5.25.toStringWithDecimalsIfNotInteger()    // Returns "5.25"
  /// 5.255.toStringWithDecimalsIfNotInteger()   // Returns "5.26"
  /// 5.001.toStringWithDecimalsIfNotInteger()   // Returns "5"
  /// ```
  String toStringWithDecimalsIfNotInteger({int desiredDecimals = 2}) {
    assert(desiredDecimals >= 0, "desiredDecimals must be greater than or equal to 0");

    if (this % 1 == 0) {
      return toInt().toString();
    }

    String formattedValue = toStringAsFixed(desiredDecimals);

    if (double.parse(formattedValue) % 1 == 0) {
      return toInt().toString();
    }

    return formattedValue;
  }
}

extension DoubleNullableExtensions on double? {
  /// Attempts to parse a dynamic value to a double.
  ///
  /// Returns null if the value cannot be parsed.
  ///
  /// Handles:
  /// - `null` → returns `null`
  /// - `double` → returns the value directly
  /// - `num` (int) → converts to double
  /// - `String` → attempts to parse
  ///
  /// Example:
  /// ```dart
  /// DoubleNullableExtensions.from(42)       // Returns 42.0
  /// DoubleNullableExtensions.from("3.14")   // Returns 3.14
  /// DoubleNullableExtensions.from("abc")    // Returns null
  /// ```
  static double? from(dynamic value) {
    if (value == null) {
      return null;
    } else if (value is double) {
      return value;
    } else if (value is num) {
      return value.toDouble();
    } else if (value is String) {
      return double.tryParse(value);
    } else {
      Debug.logWarning("Couldn't parse $value to double. It is of type ${value.runtimeType}.", asAssertionInDevelopment: false);
      return null;
    }
  }
}
