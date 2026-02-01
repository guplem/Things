// ignore_for_file: valid_regexps

extension StringNullableExtensions on String? {
  /// Capitalizes the first letter of the string.
  ///
  /// If [restOfStringToLowerCase] is true, the rest of the string is converted to lowercase.
  String? capitalizeFirstLetter({bool restOfStringToLowerCase = false}) {
    if (this == null) return null;
    if (this!.isEmpty) return "";
    String rest = restOfStringToLowerCase ? this!.substring(1).toLowerCase() : this!.substring(1);
    return "${this![0].toUpperCase()}$rest";
  }

  /// Trims the string and returns null if the result is empty.
  String? get trimAndSetNullIfEmpty {
    String? result = this?.trim();
    if (result.isNullOrEmpty) return null;
    return result;
  }

  /// Returns only the numeric digits from the string.
  String get digits {
    return (this ?? "").replaceAll(RegExp(r"[^0-9]"), "");
  }

  /// Returns the numeric digits as an integer, or null if no digits found.
  int? get digitsInt {
    String? txt = digits.trimAndSetNullIfEmpty;
    if (txt.isNullOrEmpty) return null;
    return int.parse(txt!);
  }

  /// Returns true if the string is null or empty.
  bool get isNullOrEmpty {
    return this == null || this!.isEmpty;
  }

  /// Returns the first [charCount] characters, or the entire string if shorter.
  String? first(int charCount) {
    if (this == null) return null;
    if (this!.length <= charCount) return this;
    return this!.substring(0, charCount);
  }

  /// Returns the last [charCount] characters, or the entire string if shorter.
  String? last(int charCount) {
    if (this == null) return null;
    if (this!.length <= charCount) return this;
    return this!.substring(this!.length - charCount);
  }

  /// Returns true if the string is a single emoji character.
  ///
  /// Handles ZWJ sequences, skin tone modifiers, and other emoji variations.
  bool isSingleEmoji() {
    if (isNullOrEmpty) return false;

    // Regular expression for matching emojis, including ZWJ sequences and skin tone modifiers
    RegExp emojiRegExp = RegExp(
      r"(\p{Emoji_Presentation}\uFE0F?(?:\p{Emoji_Modifier})?|\p{Extended_Pictographic}\uFE0F?(?:\p{Emoji_Modifier})?)(?:\u200D(\p{Emoji_Presentation}\uFE0F?(?:\p{Emoji_Modifier})?|\p{Extended_Pictographic}\uFE0F?(?:\p{Emoji_Modifier})?))*",
      unicode: true,
    );

    Iterable<RegExpMatch> matches = emojiRegExp.allMatches(this!);
    return matches.length == 1 && matches.first.group(0) == this;
  }
}

extension StringExtensions on String {
  /// Calculates a testing group index based on the string's hash code.
  ///
  /// Useful for A/B testing to deterministically assign strings to groups.
  ///
  /// Example:
  /// ```dart
  /// String userId = "user123";
  /// int group = userId.getTestingGroup(totalNumberOfGroups: 3);
  /// // Returns 0, 1, or 2 consistently for the same userId
  /// ```
  int getTestingGroup({int totalNumberOfGroups = 2}) {
    assert(totalNumberOfGroups > 1, "Total number of groups must be > 1");
    assert(isNotEmpty, "String cannot be empty");
    return hashCode.abs() % totalNumberOfGroups;
  }
}
