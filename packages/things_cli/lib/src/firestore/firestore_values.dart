/// Converts between plain Dart values and the typed values of the Firestore REST API.
///
/// Reference: https://firebase.google.com/docs/firestore/reference/rest/v1/Value
/// Supported types are the ones that the app stores: null, bool, int, double, String, DateTime (timestamp), lists and maps.
library;

/// Converts a plain Dart [value] to a Firestore REST `Value`.
///
/// A [Set] or another [Iterable] becomes an array, because the app stores sets as arrays.
Map<String, Object?> toFirestoreValue(Object? value) {
  if (value == null) return <String, Object?>{"nullValue": null};
  if (value is bool) return <String, Object?>{"booleanValue": value};
  // The REST API sends int64 values as strings, because JSON numbers lose precision above 2^53.
  if (value is int) return <String, Object?>{"integerValue": value.toString()};
  if (value is double) return <String, Object?>{"doubleValue": _encodeDouble(value)};
  if (value is String) return <String, Object?>{"stringValue": value};
  if (value is DateTime) return <String, Object?>{"timestampValue": value.toUtc().toIso8601String()};
  if (value is Map<String, Object?>) {
    if (value.isEmpty) return <String, Object?>{"mapValue": <String, Object?>{}};
    return <String, Object?>{
      "mapValue": <String, Object?>{"fields": toFirestoreFields(value)},
    };
  }
  if (value is Iterable<Object?>) {
    if (value.isEmpty) return <String, Object?>{"arrayValue": <String, Object?>{}};
    return <String, Object?>{
      "arrayValue": <String, Object?>{"values": value.map(toFirestoreValue).toList()},
    };
  }
  throw ArgumentError.value(value, "value", "Firestore cannot store a ${value.runtimeType}");
}

/// Converts a Firestore REST `Value` to a plain Dart value.
///
/// A timestamp becomes a UTC [DateTime]. Firestore keeps nanoseconds; [DateTime] keeps microseconds, so the last three digits drop.
Object? fromFirestoreValue(Map<String, Object?> value) {
  if (value.length != 1) throw FormatException("A Firestore value must have exactly one type key", value.keys.join(", "));
  final MapEntry<String, Object?> entry = value.entries.single;
  final Object? content = entry.value;
  switch (entry.key) {
    case "nullValue":
      return null;
    case "booleanValue":
      return content! as bool;
    case "integerValue":
      return content is int ? content : int.parse(content! as String);
    case "doubleValue":
      return _decodeDouble(content);
    case "stringValue":
      return content! as String;
    case "timestampValue":
      return DateTime.parse(content! as String).toUtc();
    case "mapValue":
      final Object? fields = (content! as Map<String, Object?>)["fields"];
      return fields == null ? <String, Object?>{} : fromFirestoreFields(fields as Map<String, Object?>);
    case "arrayValue":
      final Object? values = (content! as Map<String, Object?>)["values"];
      if (values == null) return <Object?>[];
      return (values as List<Object?>).map((Object? item) => fromFirestoreValue(item! as Map<String, Object?>)).toList();
    default:
      throw FormatException("Unsupported Firestore value type", entry.key);
  }
}

/// Converts a map of plain Dart values to the `fields` map of a Firestore document.
Map<String, Object?> toFirestoreFields(Map<String, Object?> data) =>
    data.map((String key, Object? value) => MapEntry<String, Object?>(key, toFirestoreValue(value)));

/// Converts the `fields` map of a Firestore document to a map of plain Dart values.
Map<String, Object?> fromFirestoreFields(Map<String, Object?> fields) =>
    fields.map((String key, Object? value) => MapEntry<String, Object?>(key, fromFirestoreValue(value! as Map<String, Object?>)));

// JSON has no NaN or Infinity, so the REST API spells them as strings.
Object _encodeDouble(double value) {
  if (value.isNaN) return "NaN";
  if (value == double.infinity) return "Infinity";
  if (value == double.negativeInfinity) return "-Infinity";
  return value;
}

double _decodeDouble(Object? content) {
  if (content is num) return content.toDouble();
  switch (content) {
    case "NaN":
      return double.nan;
    case "Infinity":
      return double.infinity;
    case "-Infinity":
      return double.negativeInfinity;
  }
  throw FormatException("Invalid doubleValue", content);
}
