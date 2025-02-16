import "dart:async";

import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_repository.dart";

// ignore: camel_case_types
abstract class iManyStreamedRepository<T extends FirestoreDocument> extends iRepository<T> {
  iManyStreamedRepository({required super.repositoryName, required super.collectionPath});

  @Deprecated("Use dataNotifiersMap instead")
  final ValueNotifier<Set<ValueNotifier<T>>> dataNotifiers = ValueNotifier<Set<ValueNotifier<T>>>({});

  final ValueNotifier<Map<String, ValueNotifier<T?>>> dataNotifiersMap = ValueNotifier<Map<String, ValueNotifier<T>>>({});

  // TODO: Rename this as "dataNotifiers" once all the code is migrated to "dataNotifiersMap"
  ValueNotifier<Set<ValueNotifier<T>>> get dataNotifiersMapValues => ValueNotifier<Set<ValueNotifier<T>>>(dataNotifiersMap.value.values.map((e) => e as ValueNotifier<T>).toSet());

  /// It keeps the order of the Ids in the list.
  List<ValueNotifier<T?>> dataNotifiersOf(List<String> ids) {
    List<ValueNotifier<T?>> result = [];
    for (String id in ids) {
      ValueNotifier<T?>? storedValueNotifier = dataNotifiersMap.value[id];
      if (storedValueNotifier == null) {
        final newValueNotifier = ValueNotifier<T?>(null);
        dataNotifiersMap.value[id] = newValueNotifier;
        storedValueNotifier = newValueNotifier;
      }
      result.add(storedValueNotifier);
    }
    return result;
  }

  Set<T> get data => dataNotifiersMap.value.values.map((e) => e.value).whereNotNull().cast<T>().toSet();

  @protected
  Stream<Set<T>> stream = const Stream.empty();

  @protected
  StreamSubscription<Set<T>>? streamSubscription;

  void setupStream();
}
