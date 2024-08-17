import "package:things/feature/thing/data/thing_fs.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "thing_reference.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass()
class ThingRef with ThingRefMappable {
  @MappableField(key: "thingId")
  late final String thingId;
  @MappableField(key: "groupId")
  late final String groupId;

  ThingRef({
    required this.thingId,
    required this.groupId,
  });

  factory ThingRef.ofThing(ThingFS thing) => ThingRef(thingId: thing.id!, groupId: thing.groupId);
}
