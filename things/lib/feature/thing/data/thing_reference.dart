import "package:things/feature/thing/data/thing_fs.dart";

// dart_mappable CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "thing_reference.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(discriminatorValue: "ThingRef") // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class ThingRef with ThingRefMappable {
  late final String thingId;
  late final String groupId;

  ThingRef({
    required this.thingId,
    required this.groupId,
  });

  factory ThingRef.ofThing(ThingFS thing) => ThingRef(thingId: thing.id!, groupId: thing.groupId);
}
