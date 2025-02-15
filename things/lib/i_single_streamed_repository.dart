import "dart:async";
import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/i_repository.dart";

// ignore: camel_case_types
abstract class iSingleStreamedRepository<T extends FirestoreDocument> extends iRepository<T> {
  iSingleStreamedRepository({required super.repositoryName, required super.collectionPath});

  // Note: There is no need to obfuscate it behind a getter since the returned value would be an object reference (valueNotifier.value) that could be modified anyway. And it is already final.
  final ValueNotifier<T?> dataNotifier = ValueNotifier<T?>(null);

  @protected
  Stream<T?> stream = const Stream.empty();

  @protected
  StreamSubscription<T?>? streamSubscription;

  void setupStream([dynamic data]);
}
