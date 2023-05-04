// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "thing_reference.freezed.dart";
part "thing_reference.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
/// Represents the minimum amount of data required to identify a thing
class ThingReference with _$ThingReference {

  const factory ThingReference({
    required String thingId,
    required String groupId,
  }) = _ThingReference;

  factory ThingReference.fromJson(Map<String, Object?> json) => _$ThingReferenceFromJson(json);

  @override
  String toString() {
    return toJson().toString();
  }

}