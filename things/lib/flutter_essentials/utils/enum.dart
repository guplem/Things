/// Parses a string to an enum value.
///
/// Searches the [values] list for an enum whose name matches [value].
/// By default, the comparison is case-insensitive.
///
/// Throws [StateError] if no matching enum value is found.
///
/// Example:
/// ```dart
/// enum Status { pending, active, completed }
///
/// Status status = enumFromString("ACTIVE", Status.values);
/// // Returns Status.active
/// ```
///
/// For a safer alternative, use [enumFromStringOrNull].
T enumFromString<T>(String value, List<T> values, {bool ignoreCase = true}) {
  return values.firstWhere((T type) {
    String enumName = type.toString().split(".").last;
    if (ignoreCase) {
      return enumName.toLowerCase() == value.toLowerCase();
    } else {
      return enumName == value;
    }
  });
}

/// Parses a string to an enum value, returning null if not found.
///
/// Similar to [enumFromString], but returns null instead of throwing
/// if no matching enum value is found.
///
/// Example:
/// ```dart
/// enum Status { pending, active, completed }
///
/// Status? status = enumFromStringOrNull("unknown", Status.values);
/// // Returns null
/// ```
T? enumFromStringOrNull<T>(String value, List<T> values, {bool ignoreCase = true}) {
  for (T type in values) {
    String enumName = type.toString().split(".").last;
    if (ignoreCase) {
      if (enumName.toLowerCase() == value.toLowerCase()) return type;
    } else {
      if (enumName == value) return type;
    }
  }
  return null;
}
