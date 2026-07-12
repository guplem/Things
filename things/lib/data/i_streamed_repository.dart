import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/data/firestore_document.dart";
import "package:things/data/i_repository.dart";
import "package:things/flutter_essentials/library.dart";

typedef StreamUpdateCallback = void Function(Set<String> added, Set<String> kept, Set<String> removed, Set<String> updated);

// ignore: camel_case_types
abstract class iStreamedRepository<T extends FirestoreDocument> extends iRepository<T> {
  iStreamedRepository({required super.repositoryName, required super.collectionPath});

  /// Contains all requested data, loaded or not, that's why the value is nullable
  @protected
  final Map<String, ValueNotifier<T?>> dataNotifiersMap = <String, ValueNotifier<T?>>{};

  /// Contains all data objects
  final ValueNotifier<Set<ValueNotifier<T?>>> getAllLoaded = ValueNotifier<Set<ValueNotifier<T?>>>({});

  /// Contains all loaded data
  /// List of registered callbacks to be notified on stream updates
  final List<StreamUpdateCallback> _updateListeners = [];

  /// Register a callback to be notified when the stream receives updates
  /// Returns a function that can be called to unregister the callback
  VoidCallback addUpdateListener(StreamUpdateCallback callback) {
    _updateListeners.add(callback);
    return () => _updateListeners.remove(callback);
  }

  /// It keeps the order of the Ids in the list.
  /// It returns a value notifier with a null value if the item has not been loaded.
  List<ValueNotifier<T?>> get(List<String> ids) {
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

  /// WARNING: Only use this to use the data in an instant. Otherwise use the dataNotifiers if that data is going to be used in the UI or during a long time.
  /// An example of a good reason to use this is to make some calculations with the data in a particular moment, but be aware that the data may be outdated or not fully loaded yet.
  Set<T> get rawData => getAllLoaded.value.map((e) => e.value).whereNotNull().toSet();

  @protected
  Stream<Set<T>> stream = const Stream.empty();

  @protected
  StreamSubscription<Set<T>>? streamSubscription;

  /// If [clearAndIgnoreNewStream] is true, it will clear the data and set the stream to an empty stream.
  /// If [clearAndIgnoreNewStream] is false, it will set the stream to the new stream.
  void setupStream({
    required bool clearAndIgnoreNewStream,
    required Stream<Set<T>> newStream,
    void Function(Set<String> added, Set<String> kept, Set<String> removed)? afterChanges,
  }) {
    streamSubscription?.cancel();

    if (clearAndIgnoreNewStream) {
      Debug.log("Clearing data of $repositoryName", signature: "🧹 ");
      afterChanges?.call({}, {}, dataNotifiersMap.keys.toSet());
      getAllLoaded.value = {};
      // Historically, nulling the values here threw a TypeError because stream-created notifiers were
      // ValueNotifier<T> (non-nullable); that is fixed (they are now ValueNotifier<T?>), but this path
      // still intentionally does not null them: it runs during logout, and mass-firing every listener
      // in the middle of auth teardown is unverified. Widgets get fresh placeholders via get() instead.
      // dataNotifiersMap.forEach((String id, ValueNotifier<T?> notifier) => notifier.value = null);
      dataNotifiersMap.clear();
      stream = Stream.value({});
      return;
    } else {
      Debug.log("Setting up stream of $repositoryName", signature: "🔧 ");
    }

    stream = !clearAndIgnoreNewStream ? newStream : Stream.value({});
    streamSubscription = stream.listen((Set<T> items) {
      // Debug.logUpdate("Fetched update of $repositoryName via stream (${items.length}: ${items.map((e) => e.toJson()).toList()}");
      final Set<String> added = {};
      final Set<String> kept = {};
      final Set<String> updated = {};
      final Set<String> removed = dataNotifiersMap.keys.toSet(); // We start with all the keys, and we will remove the ones that are still in use

      // Check if anything has changed

      for (T item in items) {
        final ValueNotifier<T?>? existing = dataNotifiersMap[item.id];
        if (existing != null && existing.value != null) {
          // We add it from the list of items to maintain, since it is still in use
          kept.add(item.id!); // Everything coming from the database must have an ID
          removed.remove(item.id); // It is still in use
          if (existing.value != item) {
            // The item has changed, so we update it
            updated.add(item.id!);
            existing.value = item;
          }
        } else if (existing != null) {
          // A null-valued notifier in the map is a placeholder created by get() before the document
          // arrived. Reuse it (widgets already hold it) but report the document as ADDED, not kept:
          // filing it as kept leaves `added`/`removed` empty, so the guard below would skip rebuilding
          // getAllLoaded and calling afterChanges, and the document would stay out of rawData forever
          // (for a single-group user this even skipped setting up the dependant Things stream).
          added.add(item.id!);
          removed.remove(item.id); // It is in use; don't let the removal loop below purge it
          existing.value = item;
        } else {
          // The item is new
          added.add(item.id!); // Everything coming from the database must have an ID
          // Must be ValueNotifier<T?> (not <T>): assigning null to a ValueNotifier<T> through a
          // ValueNotifier<T?> reference throws a runtime TypeError, which is what made clearing
          // values "not possible" historically (see the comment in the clear path above).
          dataNotifiersMap[item.id!] = ValueNotifier<T?>(item);
        }
      }

      if (added.isNotEmpty || removed.isNotEmpty) {
        // The list of dependencies has changed
        for (String id in removed) {
          // We remove the dependencies that are no longer in use
          Debug.logWarning(
            "Object with $id has not been found in the latest update of the stream.\n"
            "This is only expected if the item has been deleted or if the user has tried to access an unnaccessible item.",
            asAssertionInDevelopment: false,
          );
          final ValueNotifier<T?>? removedNotifier = dataNotifiersMap.remove(id);
          // Reset the value so widgets still holding this notifier stop displaying the deleted object.
          // Unlike the clear path above (which nulls nothing because mass-firing every listener during
          // logout proved unsafe), this runs per-document from a stream event, the same context in which
          // the update branch already fires these listeners.
          removedNotifier?.value = null;
        }

        // OLD: Wrong since it is filtering "value is not null" and never will be since the value is a ValueNotifier. It should be checked agains the value of the ValueNotifier.
        getAllLoaded.value = dataNotifiersMap.values.toSet();

        afterChanges?.call(added, kept, removed);
      }
      Debug.logDownloaded(
        "Data of $repositoryName has been updated.\nUpdated: ${updated.length}, Kept: ${kept.length}, Added: ${added.length}, Removed: ${removed.length}",
      );

      // Trigger the listeners to the updates
      if (_updateListeners.isNotEmpty) {
        for (var listener in _updateListeners) {
          listener(added, kept, removed, updated);
        }
      }
    });

    Debug.logSuccess("Stream of $repositoryName has been set up");
  }

  //  #region OBSOLETE methods due to data streams

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  DocumentReference<T?> fetchSingle(List<String> documentIds) {
    return super.fetchSingle(documentIds);
  }

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  Query<T> fetchMany({List<String>? parentDocumentIds, required Set<String> documentIds}) {
    return super.fetchMany(parentDocumentIds: parentDocumentIds, documentIds: documentIds);
  }

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  Future<Set<T>> fetchManyFuture({List<String>? parentDocumentIds, required Set<String> documentIds}) {
    return super.fetchManyFuture(parentDocumentIds: parentDocumentIds, documentIds: documentIds);
  }

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  Stream<Set<T>> fetchManyStream({List<String>? parentDocumentIds, required Set<String> documentIds}) {
    return super.fetchManyStream(parentDocumentIds: parentDocumentIds, documentIds: documentIds);
  }

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  CollectionReference<T> fetchAll({List<String>? parentDocumentIds}) {
    return super.fetchAll(parentDocumentIds: parentDocumentIds);
  }

  @override
  @Deprecated("Use dataNotifiers (ValueNotifier) provided by the data streams unless used to initialize a new stream")
  Stream<Set<T>> fetchAllFromManyStream({required Set<List<String>> parentDocumentIds}) {
    return super.fetchAllFromManyStream(parentDocumentIds: parentDocumentIds);
  }

  // #endregion
}
