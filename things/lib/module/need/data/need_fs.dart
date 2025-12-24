// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

// MANDATORY PART
part "need_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(
  discriminatorValue: "Need",
) // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class NeedFS extends FirestoreDocument with NeedFSMappable {
  @MappableField(key: "name")
  final String name;

  NeedFS({super.id, super.creationId, required this.name});

  @override
  String? getInvalidErrors(BuildContext context) {
    if (name.trimAndSetNullIfEmpty == null) return localizedText(context).nameRequired;
    return null;
  }

  String get nameFormatted {
    String? retName = name.trimAndSetNullIfEmpty.capitalizeFirstLetter();

    const int maxLength = 40;
    if (retName != null && retName.length > maxLength) {
      retName = "${retName.substring(0, maxLength)}...";
    }

    return retName ?? (id == null ? "CreationID: $creationId" : "ID: $id");
  }
}
