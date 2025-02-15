import "dart:async";

import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/i_repository.dart";

// ignore: camel_case_types
abstract class iManyStreamedRepository<T extends FirestoreDocument> extends iRepository<T> {
  iManyStreamedRepository({required super.repositoryName, required super.collectionPath});

  // Note: There is no need to obfuscate it behind a getter since the returned value would be an object reference (valueNotifier.value) that could be modified anyway. And it is already final.
  final ValueNotifier<Set<ValueNotifier<T>>> dataNotifiers = ValueNotifier<Set<ValueNotifier<T>>>({});

  Set<T> get data => dataNotifiers.value.map((e) => e.value).toSet();

  @protected
  Stream<Set<T>> stream = const Stream.empty();

  @protected
  StreamSubscription<Set<T>>? streamSubscription;

  void setupStream();
}
