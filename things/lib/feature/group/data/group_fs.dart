import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/flutter_essentials/library.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things/l10n/wrapper.dart";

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
  String? getInvalidErrors(BuildContext context) {
    if (name.trimAndSetNullIfEmpty == null) return localizedText(context).nameRequired;
    return null;
  }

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

  static Future<bool> loggedUserHasAccessTo(String groupId) async {
    bool hasAccess = GroupRepository().rawData.map((group) => group.id).contains(groupId);
    if (hasAccess) return true;

    // But maybe it was not downloaded yet...

    // ignore: deprecated_member_use_from_same_package
    GroupFS? group = await GroupRepository().fetchSingle([groupId]).future<GroupFS>();

    return group != null;
  }
}
