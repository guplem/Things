// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things/flutter_essentials/library.dart";

// MANDATORY PART
part "firestore_document.mapper.dart";

// dart_mappable CONFIGURATION to be able to use polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
@MappableClass(discriminatorKey: "documentType")
class FirestoreDocument with FirestoreDocumentMappable {
  @MappableField(key: "id")
  final String? id;
  @MappableField(key: "creationId")
  final String creationId;

  FirestoreDocument({
    this.id,
    this.creationId = "",
  });

  List<String> get path {
    Debug.logWarningIf(id == null, "Trying to get a path of a document with no id (probably not saved yet)");
    return [...parentDocumentIds, id!];
  }

  List<String> get parentDocumentIds => [];

// TODO: Make abstract and force implementation of isValid
  bool get isValid => true;
}
