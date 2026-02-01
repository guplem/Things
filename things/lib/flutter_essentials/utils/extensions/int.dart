extension IntExtensions on int {
  /// Converts this integer (0-25) to its corresponding uppercase letter (A-Z).
  ///
  /// Throws an exception if the value is not between 0 and 25.
  ///
  /// Example:
  /// ```dart
  /// 0.toCharAlphabetically  // Returns "A"
  /// 25.toCharAlphabetically // Returns "Z"
  /// ```
  String get toCharAlphabetically {
    if (this < 0 || this > 25) {
      throw ArgumentError("toCharAlphabetically only works for numbers between 0 and 25, but got $this");
    }
    return String.fromCharCode(65 + this);
  }

  /// Converts this integer (0-25) to its corresponding lowercase letter (a-z).
  ///
  /// Throws an exception if the value is not between 0 and 25.
  ///
  /// Example:
  /// ```dart
  /// 0.toCharAlphabeticallyLowercase  // Returns "a"
  /// 25.toCharAlphabeticallyLowercase // Returns "z"
  /// ```
  String get toCharAlphabeticallyLowercase {
    if (this < 0 || this > 25) {
      throw ArgumentError("toCharAlphabeticallyLowercase only works for numbers between 0 and 25, but got $this");
    }
    return String.fromCharCode(97 + this);
  }
}
