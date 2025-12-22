// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "group_avoidance_type.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

/// Defines how non-preferred groups are handled in the prioritization algorithm.
@MappableEnum()
enum GroupAvoidanceType {
  /// Groups are deprioritized but still shown with reduced priority (importance * 0.9).
  @MappableValue(0)
  deprioritize,

  /// Groups are almost completely avoided (importance * 0.01), only shown when no other Things are available.
  @MappableValue(1)
  avoid,
}
