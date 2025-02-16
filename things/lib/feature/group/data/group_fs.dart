import "package:things/data/firestore_document.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/flutter_essentials/library.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";

// MANDATORY PART
part "group_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(discriminatorValue: "Group") // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class GroupFS extends FirestoreDocument with GroupFSMappable {
  @MappableField(key: "name")
  final String? name;
  @MappableField(key: "description")
  final String? description;
  @MappableField(key: "members")
  final Set<String> members;

  GroupFS({
    super.id,
    super.creationId,
    this.name,
    this.description,
    this.members = const {},
  });

  @override
  bool get isValid => name.trimAndSetNullIfEmpty != null;

  String get nameFormatted {
    String? retName = name?.trimAndSetNullIfEmpty.capitalizeFirstLetter();
    retName ??= description?.trimAndSetNullIfEmpty.capitalizeFirstLetter();

    const maxLength = 40;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    GroupFSMapper._f$members.key;

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }

  static bool loggedUserHasAccessTo(String groupId) {
    Debug.logWarningIf(GroupRepository().dataNotifiers.value.isEmpty, "Groups stream is empty");
    return GroupRepository().dataNotifiers.value.map((group) => group.value.id).contains(groupId);
  }
}
