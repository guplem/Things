import "package:things/data/firestore_document.dart";
import "package:dart_mappable/dart_mappable.dart";

// dart_mappable CONFIGURATION: https://github.com/schultek/dart_mappable?tab=readme-ov-file#overview
// MANDATORY PART
part "need_fs.mapper.dart";

// TO GENERATE MAPPER CODE : dart run build_runner build --delete-conflicting-outputs

@MappableClass(discriminatorValue: "Need") // to be able to know the type while using polymorphism: https://pub.dev/documentation/dart_mappable/latest/topics/Polymorphism-topic.html
class NeedFS extends FirestoreDocument with NeedFSMappable {
  @MappableField(key: "name")
  final String name;


  NeedFS({
    super.id,
    super.creationId,
    required this.name,
  });


}