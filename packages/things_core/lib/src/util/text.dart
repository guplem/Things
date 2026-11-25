/// Text helpers for the display names of the models.
///
/// These copy the app's `StringNullableExtensions` behaviour. They are plain
/// functions, not extensions, so they never clash with the app's extensions in
/// a file that imports both.
library;

/// Trims [text] and returns null if the result is empty.
String? trimToNull(String? text) {
  final String? result = text?.trim();
  if (result == null || result.isEmpty) return null;
  return result;
}

/// Returns [text] with its first letter in upper case.
String? capitalizeFirstLetter(String? text) {
  if (text == null) return null;
  if (text.isEmpty) return "";
  return "${text[0].toUpperCase()}${text.substring(1)}";
}

/// Returns the display name of a model: [name], else [description], cut to [maxLength].
String? formatDisplayName({required String? name, required String? description, required int maxLength}) {
  String? result = capitalizeFirstLetter(trimToNull(name));
  result ??= capitalizeFirstLetter(trimToNull(description));
  if (result != null && result.length > maxLength) {
    result = "${result.substring(0, maxLength)}...";
  }
  return result;
}
