import "package:things/data/firestore_document.dart";
import "package:things/feature/thing/data/thing_reference.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "dependency_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

enum DependencyManagement {
  // To add/remove things that this thing *depends* upon (this thing needs other things to be completed before)
  required,
  // To add/remove things that *require* this thing (need this thing to be completed before)
  dependents,
}

@MappableClass(discriminatorValue: "Dependency") // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class DependencyFS extends FirestoreDocument with DependencyFSMappable {
  @MappableField(key: "dependent")
  late final ThingRef dependent;
  @MappableField(key: "required")
  late final ThingRef required;

  /// The [required] field points to things that should be completed
  /// before the [dependent] thing can be completed.
  DependencyFS({
    super.id,
    super.creationId,
    required ThingRef dependent,
    required ThingRef required,
  });

  static bool isThingDependent(DependencyFS dependency, ThingRef thingRef) => dependency.dependent.thingId == thingRef.thingId && dependency.dependent.groupId == thingRef.groupId;

  static bool isThingRequired(DependencyFS dependency, ThingRef thingRef) => dependency.required.thingId == thingRef.thingId && dependency.required.groupId == thingRef.groupId;
}
