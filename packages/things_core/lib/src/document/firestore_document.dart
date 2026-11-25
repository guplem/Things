// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY IMPORTS
import "package:dart_mappable/dart_mappable.dart";
import "package:things_core/src/util/core_log.dart";
import "package:uuid/uuid.dart";

// MANDATORY PART
part "firestore_document.mapper.dart";

/// The base of every stored document (Thing, Group, User).
///
/// The name stays "Firestore" because the `documentType` discriminator and the
/// subclasses' stored schema come from it, but the class itself holds no
/// Firestore type: it builds from and writes to plain JSON values.
// dart_mappable CONFIGURATION to be able to use polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
@MappableClass(discriminatorKey: "documentType")
class FirestoreDocument with FirestoreDocumentMappable {
  @MappableField(key: "id")
  final String? id;
  @MappableField(key: "creationId")
  final String creationId;

  FirestoreDocument({this.id, this.creationId = ""});

  List<String> get path {
    CoreLog.warningIf(id == null, "Trying to get a path of a document with no id (probably not saved yet)");
    return [...parentDocumentIds, id!];
  }

  List<String> get parentDocumentIds => [];
}

extension NullableFirestoreDocument<E> on FirestoreDocument? {
  String get idSafe => this?.id ?? this?.creationId ?? "fakeId_${Uuid().v4()}";
}
