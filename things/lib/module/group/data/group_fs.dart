import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/flutter_essentials/library.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things/l10n/wrapper.dart";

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

  static Future<bool> loggedUserHasAccessTo(String groupId) async {
    bool hasAccess = GroupRepository().rawData.map((group) => group.id).contains(groupId);
    if (hasAccess) return true;

    // But maybe it was not downloaded yet...

    GroupFS? group;
    try {
      // ignore: deprecated_member_use_from_same_package
      group = await GroupRepository().fetchSingle([groupId]).future<GroupFS>();
    } catch (_) {
      // The security rules deny reads of groups the user is not a member of (and of
      // nonexistent ones), so the fetch throwing means "no access", not a failure.
      return false;
    }

    final String? loggedUserId = LoggedUserService().userNotifier.value?.id;
    return group != null && loggedUserId != null && group.members.contains(loggedUserId);
  }
}
