import "package:flutter/services.dart";

/// Provides common input formatters for text fields.
///
/// Use these formatters with [TextField] or [TextFormField] to restrict
/// the characters that can be entered.
///
/// Example:
/// ```dart
/// TextField(
///   inputFormatters: [InputFormat.name],
/// )
/// ```
class InputFormat {
  /// Allows only alphabetic characters, accented characters, apostrophes, dots, and spaces.
  ///
  /// Useful for name fields that need to support international characters.
  static TextInputFormatter get name {
    return FilteringTextInputFormatter.allow(RegExp("[a-zA-Zá-úÁ-Ú'· ]"));
  }

  /// Allows only username-compatible characters starting with @.
  ///
  /// Matches: @, lowercase/uppercase letters, numbers, dots, underscores, hyphens.
  static TextInputFormatter get username {
    return FilteringTextInputFormatter.allow(RegExp(r"^@[a-zA-Z0-9._-]*"));
  }

  /// Allows only price-formatted input.
  ///
  /// Matches: optional € symbol, digits, optional decimal point, up to 2 decimal places.
  static TextInputFormatter get price {
    return FilteringTextInputFormatter.allow(RegExp(r"^€?\d+\.?\d{0,2}"));
  }

  /// Denies WhatsApp group links.
  ///
  /// Blocks URLs matching the pattern: https://chat.whatsapp.com/...
  static TextInputFormatter get denyWhatsAppLink {
    return FilteringTextInputFormatter.deny(RegExp(r"(https?:\/\/)?chat\.whatsapp\.com\/[A-Za-z0-9]+"));
  }

  /// Allows only numeric digits (0-9).
  static TextInputFormatter get digitsOnly {
    return FilteringTextInputFormatter.digitsOnly;
  }

  /// Allows only alphanumeric characters (letters and digits).
  static TextInputFormatter get alphanumeric {
    return FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9]"));
  }
}
