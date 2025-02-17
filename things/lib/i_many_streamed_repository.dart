import "dart:async";

import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/i_repository.dart";

// ignore: camel_case_types
abstract class iManyStreamedRepository<T extends FirestoreDocument> extends iRepository<T> {
  iManyStreamedRepository({required super.repositoryName, required super.collectionPath});

  /// Contains all requested data, loaded or not, that's why the value is nullable
  @protected
  final Map<String, ValueNotifier<T?>> dataNotifiersMap = <String, ValueNotifier<T?>>{};

  /// Contains all loaded data
  final ValueNotifier<Set<ValueNotifier<T>>> dataNotifiers = ValueNotifier<Set<ValueNotifier<T>>>({});

  /// It keeps the order of the Ids in the list.
  List<ValueNotifier<T?>> dataNotifiersOf(List<String> ids) {
    List<ValueNotifier<T?>> result = [];
    for (String id in ids) {
      ValueNotifier<T?>? storedValueNotifier = dataNotifiersMap[id];
      if (storedValueNotifier == null) {
        final newValueNotifier = ValueNotifier<T?>(null);
        dataNotifiersMap[id] = newValueNotifier;
        storedValueNotifier = newValueNotifier;
      }
      result.add(storedValueNotifier);
    }
    return result;
  }

  Set<T> get data => dataNotifiers.value.map((e) => e.value).toSet();

  @protected
  Stream<Set<T>> stream = const Stream.empty();

  @protected
  StreamSubscription<Set<T>>? streamSubscription;

  void setupStream();
}
