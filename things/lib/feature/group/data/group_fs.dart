import "package:things/flutter_essentials/library.dart";

// FREEZED CONFIGURATION: https://pub.dev/packages/freezed#creating-a-model-using-freezed
// MANDATORY IMPORTS
import "package:freezed_annotation/freezed_annotation.dart";

// MANDATORY PARTS (rename each line for each model)
part "group_fs.freezed.dart";

part "group_fs.g.dart";

// TO GENERATE ADDITIONAL necessary CLASSES : dart run build_runner build --delete-conflicting-outputs
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

@freezed
class GroupFS with _$GroupFS {
  const factory GroupFS({
    String? id,
    @Default("") String creationId,
    String? name,
    String? description,
    required Set<String> members,
  }) = _GroupFS;

  // Empty constant constructor. Must not have any parameter. Needed to be able to add non-static methods and getters
  const GroupFS._();

  factory GroupFS.fromJson(Map<String, Object?> json) => _$GroupFSFromJson(json);

  String get nameFormatted {
    String? retName = name?.trimAndSetNullIfEmpty.capitalizeFirstLetter();
    retName ??= description?.trimAndSetNullIfEmpty.capitalizeFirstLetter();

    const maxLength = 40;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }
}
