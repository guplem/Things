import "package:things/feature/thing/data/thing_reference.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";

// MANDATORY PART
part "dependency.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

enum FinishedStatus {
  // The dependency thing requires to be fully finished to be considered finished.
  fullyFinished,
  // The dependency thing requires to be temporarily finished to be considered finished.
  temporallyFinished
}

@MappableClass() // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class Dependency with DependencyMappable {
  @MappableField(key: "thingId")
  final String thingId;
  @MappableField(key: "groupId")
  final String groupId;
  @MappableField(key: "completionCriteria")
  final FinishedStatus completionCriteria;

  Dependency({
    required this.thingId,
    required this.groupId,
    required this.completionCriteria,
  });

  factory Dependency.ofThing(
    ThingFS thing,
    FinishedStatus completionCriteria,
  ) =>
      Dependency(thingId: thing.id!, groupId: thing.groupId, completionCriteria: completionCriteria);

  ThingRef get thingReference => ThingRef(thingId: thingId, groupId: groupId);

  bool isCompleted({ThingFS? requiredThing, DateTime? date}) {
    requiredThing ??= ThingRepository().rawData.firstWhere((element) => element.id == thingId && element.groupId == groupId);
    date ??= DateTime.now();

    switch (completionCriteria) {
      case FinishedStatus.fullyFinished:
        return requiredThing.fullyFinished(date: date);
      case FinishedStatus.temporallyFinished:
        return requiredThing.temporallyOrFullyFinished(date: date);
      default:
        Debug.logError("Unknown FinishedStatus to compute if dependency is completed: $completionCriteria");
        return false;
    }
  }
}
