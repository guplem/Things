// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/feature/thing/model/thing_fs.dart";

// MANDATORY PARTS (rename each line for each model)
part "thing_reference.freezed.dart";
part "thing_reference.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : flutter pub run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
/// Represents the minimum amount of data required to identify a thing

class ThingRef with _$ThingRef {

  const factory ThingRef({
    required String thingId,
    required String groupId,
  }) = _ThingRef;

  // Empty constructor constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const ThingRef._();

  factory ThingRef.fromJson(Map<String, dynamic> json) => _$ThingRefFromJson(json);

  factory ThingRef.ofThing(ThingFS thing) => ThingRef(thingId: thing.id!, groupId: thing.groupId);

  // static ThingRef fromJsonItem(dynamic item) => ThingRef.fromJson(item);
  //
  // static Map<String, dynamic> itemToJson(ThingRef item) => item.toJson();

  @override
  String toString() {
    return toJson().toString();
  }

}