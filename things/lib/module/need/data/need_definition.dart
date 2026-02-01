// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

// MANDATORY PART
part "need_definition.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

/// Represents a Need definition embedded within a Group.
/// Each Group has its own set of Need definitions.
@MappableClass()
class NeedDefinition with NeedDefinitionMappable {
  /// Unique identifier for this Need within the Group.
  @MappableField(key: "id")
  final String id;

  /// Display name of the Need.
  @MappableField(key: "name")
  final String name;

  NeedDefinition({String? id, required this.name}) : id = id ?? const Uuid().v4();

  /// Returns the formatted name for display purposes.
  String get nameFormatted {
    String? retName = name.trimAndSetNullIfEmpty.capitalizeFirstLetter();

    const int maxLength = 40;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? "ID: $id";
  }

  /// Normalizes a string for matching purposes (ignoring case, whitespace, and accents).
  static String normalizeForMatching(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"\s+"), "")
        .replaceAll(RegExp(r"[àáâãäå]"), "a")
        .replaceAll(RegExp(r"[èéêë]"), "e")
        .replaceAll(RegExp(r"[ìíîï]"), "i")
        .replaceAll(RegExp(r"[òóôõö]"), "o")
        .replaceAll(RegExp(r"[ùúûü]"), "u")
        .replaceAll(RegExp(r"[ñ]"), "n")
        .replaceAll(RegExp(r"[ç]"), "c");
  }

  /// Checks if this Need matches another Need by normalized name.
  bool matchesByName(NeedDefinition other) {
    return normalizeForMatching(name) == normalizeForMatching(other.name);
  }

  /// Checks if this Need matches a name string (normalized).
  bool matchesName(String otherName) {
    return normalizeForMatching(name) == normalizeForMatching(otherName);
  }
}
