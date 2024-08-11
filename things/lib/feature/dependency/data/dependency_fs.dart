import "package:things/feature/thing/data/thing_reference.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "dependency_fs.freezed.dart";

part "dependency_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

enum DependencyManagement {
  // To add/remove things that this thing *depends* upon (this thing needs other things to be completed before)
  required,
  // To add/remove things that *require* this thing (need this thing to be completed before)
  dependents,
}

@freezed
class DependencyFS with _$DependencyFS {
  /// The [required] field points to things that should be completed
  /// before the [dependent] thing can be completed.
  const factory DependencyFS({
    required ThingRef dependent,
    required ThingRef required,
    String? id,
  }) = _DependencyFS;

  factory DependencyFS.fromJson(Map<String, Object?> json) => _$DependencyFSFromJson(json);

  static bool isThingDependent(DependencyFS dependency, ThingRef thingRef) => dependency.dependent.thingId == thingRef.thingId && dependency.dependent.groupId == thingRef.groupId;

  static bool isThingRequired(DependencyFS dependency, ThingRef thingRef) => dependency.required.thingId == thingRef.thingId && dependency.required.groupId == thingRef.groupId;
}
