import "package:collection/collection.dart";
import "package:things_core/src/document/firestore_document.dart";
import "package:things_core/src/group/need_definition.dart";
import "package:things_core/src/util/text.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "group_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(
  discriminatorValue: "Group",
) // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class GroupFS extends FirestoreDocument with GroupFSMappable {
  @MappableField(key: "name")
  final String? name;
  @MappableField(key: "description")
  final String? description;
  @MappableField(key: "members")
  final Set<String> members;

  /// The set of Need definitions belonging to this Group.
  /// Each Need has a unique ID and a name.
  @MappableField(key: "needs")
  final Set<NeedDefinition> needs;

  GroupFS({super.id, super.creationId, this.name, this.description, this.members = const {}, this.needs = const {}});

  String get nameFormatted {
    final String? retName = formatDisplayName(name: name, description: description, maxLength: 40);

    GroupFSMapper._f$members.key;

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }

  /// Finds a NeedDefinition by its ID, or returns null if not found.
  NeedDefinition? getNeedById(String needId) {
    return needs.firstWhereOrNull((need) => need.id == needId);
  }

  /// Finds a NeedDefinition by name using normalized matching (ignores case, accents, whitespace).
  /// Returns null if no match is found.
  NeedDefinition? getNeedByName(String needName) {
    return needs.firstWhereOrNull((need) => need.matchesName(needName));
  }

  /// Returns the set of valid Need IDs defined in this Group.
  Set<String> get needIds => needs.map((need) => need.id).toSet();
}
