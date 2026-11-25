// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things_core/src/thing/thing_fs.dart";
import "package:things_core/src/thing/thing_reference.dart";
import "package:things_core/src/util/core_log.dart";

// MANDATORY PART
part "dependency.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableEnum()
enum FinishedStatus {
  // The dependency thing requires to be fully finished to be considered finished.
  @MappableValue(0)
  fullyFinished,
  // The dependency thing requires to be temporarily finished to be considered finished.
  @MappableValue(1)
  temporallyFinished,
}

@MappableClass() // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class Dependency with DependencyMappable {
  /// The ID of the thing that is required (the prerequisite).
  @MappableField(key: "thingId")
  final String thingId;

  /// The group ID of the thing that is required.
  @MappableField(key: "groupId")
  final String groupId;

  /// The ID of the thing that HAS this dependency (the dependant).
  /// This field ensures each Dependency is unique (when used as a Map key),
  /// since multiple things can depend on the same required thing.
  @MappableField(key: "dependantThingId")
  final String? dependantThingId;

  @MappableField(key: "completionCriteria")
  final FinishedStatus completionCriteria;

  Dependency({required this.thingId, required this.groupId, required this.completionCriteria, this.dependantThingId});

  factory Dependency.ofThing(ThingFS thing, FinishedStatus completionCriteria, {String? dependantThingId}) =>
      Dependency(thingId: thing.id!, groupId: thing.groupId, completionCriteria: completionCriteria, dependantThingId: dependantThingId);

  ThingRef get thingReference => ThingRef(thingId: thingId, groupId: groupId);

  /// Whether [requiredThing] meets [completionCriteria] at [date].
  ///
  /// The caller resolves [requiredThing] from the Things it holds. A null
  /// [requiredThing] means the Thing is missing (deleted, or the user lost
  /// access), and it counts as completed so it does not block the dependant.
  bool isCompleted({required ThingFS? requiredThing, required DateTime date}) {
    if (requiredThing == null) {
      CoreLog.warning(
        "Dependency Thing not found (thingId: $thingId, groupId: $groupId). Treating as completed to avoid blocking dependant Thing.",
        assertInDevelopment: false,
      );
      return true;
    }

    switch (completionCriteria) {
      case FinishedStatus.fullyFinished:
        return requiredThing.fullyFinished(date: date);
      case FinishedStatus.temporallyFinished:
        return requiredThing.temporallyOrFullyFinished(date: date);
    }
  }
}
