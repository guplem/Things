import "dart:async";
import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:rxdart/rxdart.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:uuid/uuid.dart";

// UNDERSTANDING FIREBASE:
// https://firebase.flutter.dev/docs/firestore/usage/#typing-collectionreference-and-documentreference
// https://stackoverflow.com/a/68079031/7927429

/// Each of the elements of the path to a Firestore location.
/// Composed by a collection name and an optional document ID (used only when the target element is a document and not an entire collection).
class FirestoreLocation {
  String collection;
  String? documentId;

  FirestoreLocation(this.collection, [this.documentId]);
}

// ignore: camel_case_types
abstract class iRepository<T extends FirestoreDocument> {
  // #region BASIC CONFIGURATION

  iRepository({required this.repositoryName, required List<String> collectionPath}) {
    Debug.assertion("The collection path of $repositoryName must contain at least one element.", showIf: collectionPath.isEmpty);
    _collectionPath = collectionPath;
  }

  final String repositoryName;
  late final List<String> _collectionPath;

  int get _requiredParentDocuments => _collectionPath.length - 1;

  /// Returns the path/route in Firestore to a collection given a list of documents.
  /// The documents parameter exists because a collection can be inside a document and so on.
  /// The collections names are provided in the constructor of the repository.
  List<FirestoreLocation> _collectionFirestoreLocation([List<String>? parentDocumentIds]) {
    int providedParents = parentDocumentIds != null ? parentDocumentIds.length : 0;

    Debug.assertion(
      "To obtain the path for the collection of the $repositoryName, $_requiredParentDocuments document${_requiredParentDocuments > 1 ? "s" : ""} must be provided. Instead, $providedParents were provided.",
      showIf: providedParents != _requiredParentDocuments,
    );

    List<FirestoreLocation> path = [];
    for (int i = 0; i < _collectionPath.length; i++) {
      path.add(FirestoreLocation(_collectionPath[i], parentDocumentIds != null && i < parentDocumentIds.length ? parentDocumentIds[i] : null));
    }

    return path;
  }

  /// Returns a collection given a path (without the appropriate converters).
  /// This should only be used to create a collection reference, which will have the converters.
  /// The documents parameter exists because a collection can be inside a document and so on.
  @protected
  CollectionReference collectionPath([List<String>? parentDocumentIds]) {
    // FirebaseFirestore.instance.collection("groups").doc(parentCollectionId).collection("things")

    List<FirestoreLocation> path = _collectionFirestoreLocation(parentDocumentIds);

    CollectionReference? lastCollection;
    DocumentReference? lastDocument;

    for (int i = 0; i < path.length; i++) {
      FirestoreLocation route = path[i];

      if (lastCollection == null) {
        lastCollection = FirebaseFirestore.instance.collection(route.collection);
      } else {
        lastCollection = lastDocument!.collection(route.collection);
      }
      if (route.documentId != null) {
        lastDocument = lastCollection.doc(route.documentId);
      } else if (i == path.length - 1) {
        return lastCollection;
      } else {
        Debug.logError("Document ID is required for all but the last FirestoreLocation in the path.");
      }
    }

    Debug.logError(
      "The last route in the path must contain only a collection, not a document.\nReturning the last collection ignoring the document in the last route.",
    );
    return lastCollection!;
  }

  /// Cached collection references to avoid creating the same reference multiple times.
  @protected
  final Map<String, CollectionReference<T>> cachedCollectionsReference = {};

  /// Returns a key to be used in the cachedCollectionsReference map.
  @protected
  String getCachedCollectionReferenceKey(List<String>? parentDocumentIds) {
    return parentDocumentIds?.join("/") ?? "";
  }

  /// Returns a reference to a collection given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects.
  @protected
  CollectionReference<T> collectionReference([List<String>? parentDocumentIds]);

  /// Returns a reference to a document given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects thanks to using the collection reference internally.
  /// The documents parameter points to the document to be referenced. And it is a list because a document can be inside a document and so on.
  @protected
  DocumentReference<T> documentReference(List<String> documentIds) {
    int documentsLength = documentIds.length;
    int requiredDocumentsLength = _collectionPath.length;

    Debug.assertion(
      "To obtain the reference for the document of the $repositoryName, $requiredDocumentsLength document${requiredDocumentsLength > 1 ? "s" : ""} must be provided.",
      showIf: documentsLength != requiredDocumentsLength,
    );

    List<String> collectionPath = documentIds.sublist(0, max(0, documentIds.length - 1));
    CollectionReference<T> collectionRef = collectionReference(collectionPath);
    return collectionRef.doc(documentIds.last);
  }

  // #endregion

  // #region OPERATIONS

  /// Fetches a single object (from a single ID).
  /// If the "future" is wanted, do `fetchSingle(...).future()`.
  /// If the "stream" is wanted, do `fetchSingle(...).stream()`.
  DocumentReference<T?> fetchSingle(List<String> documentIds) {
    return documentReference(documentIds);
  }

  /// Fetches many objects (from a set of IDs).
  /// If the "future" is wanted, do `fetchMany(...).future()`.
  /// If the "stream" is wanted, do `fetchMany(...).stream()`.
  /// Note: the documentIds must all be from the same collection, specified by the parentDocumentIds.
  /// Warning: Firestore has a limit of 30 elements in a "whereIn" query. For more than 30 IDs, use fetchManyFuture() or fetchManyStream().
  /// Ideally, in the future, if Firestore supports larger "whereIn" queries, this method can be used directly and fetchManyFuture and fetchManyStream can be deprecated.
  @protected // fetchMany is protected to encourage using fetchManyFuture or fetchManyStream for large sets of IDs.
  Query<T> fetchMany({List<String>? parentDocumentIds, required Set<String> documentIds}) {
    if (documentIds.isEmpty) {
      // Firestore doesn't provide a native "always empty" query mechanism.
      // Using UUIDs for both collection path and document ID ensures no matches will be found.
      // This approach is optimal given Firestore's limitations.
      return collectionReference(
        List.generate(_requiredParentDocuments, (_) => const Uuid().v4()),
      ).where(FieldPath.documentId, isEqualTo: const Uuid().v4());
    }
    // https://stackoverflow.com/a/64603480/7927429 // https://firebase.google.com/docs/firestore/query-data/queries#in_not-in_and_array-contains-any
    // Firestore has a hard limit of 30 elements in an "in" query.
    const int limit = 30;

    if (documentIds.length > limit) {
      Debug.logWarning(
        "Fetching ${documentIds.length} documents from $repositoryName, which exceeds Firestore's 'whereIn' limit of $limit. "
        "Only the first $limit will be returned. Use fetchManyFuture() or fetchManyStream() for automatic batching of all IDs.",
      );
    }

    Set<String> sublist = documentIds.length > limit ? documentIds.take(limit).toSet() : documentIds;
    return collectionReference(parentDocumentIds).where(FieldPath.documentId, whereIn: sublist);
  }

  /// Fetches many objects (from a set of IDs) as a Future, automatically batching if more than 30 IDs are provided.
  /// This method handles Firestore's "whereIn" limit of 30 elements by splitting the request into multiple queries and merging results.
  /// The ideal way would be to use `fetchMany(...).future()` but that only works for up to 30 IDs. If firestore supports larger "whereIn" queries in the future, this method can be deprecated.
  Future<Set<T>> fetchManyFuture({List<String>? parentDocumentIds, required Set<String> documentIds}) async {
    if (documentIds.isEmpty) return {};

    const int limit = 30;

    // If within limit, use single query
    if (documentIds.length <= limit) {
      return await fetchMany(parentDocumentIds: parentDocumentIds, documentIds: documentIds).future();
    }

    // Split into batches and fetch all
    Debug.logDev(
      "Fetching ${documentIds.length} documents from $repositoryName in ${(documentIds.length / limit).ceil()} batches due to Firestore's 'whereIn' limit.",
    );

    final List<Set<String>> batches = [];
    final List<String> idsList = documentIds.toList();

    for (int i = 0; i < idsList.length; i += limit) {
      final int end = (i + limit < idsList.length) ? i + limit : idsList.length;
      batches.add(idsList.sublist(i, end).toSet());
    }

    final List<Future<Set<T>>> futures = batches
        .map<Future<Set<T>>>((batch) => fetchMany(parentDocumentIds: parentDocumentIds, documentIds: batch).future())
        .toList();

    final List<Set<T>> results = await Future.wait(futures);
    return results.expand((set) => set).toSet();
  }

  /// Fetches many objects (from a set of IDs) as a Stream, automatically batching if more than 30 IDs are provided.
  /// This method handles Firestore's "whereIn" limit of 30 elements by splitting the request into multiple queries and combining streams.
  /// The ideal way would be to use `fetchMany(...).stream()` but that only works for up to 30 IDs. If firestore supports larger "whereIn" queries in the future, this method can be deprecated.
  Stream<Set<T>> fetchManyStream({List<String>? parentDocumentIds, required Set<String> documentIds}) {
    if (documentIds.isEmpty) return Stream.value({});

    const int limit = 30;

    // If within limit, use single query
    if (documentIds.length <= limit) {
      return fetchMany(parentDocumentIds: parentDocumentIds, documentIds: documentIds).stream();
    }

    // Split into batches and combine streams
    Debug.logDev(
      "Fetching ${documentIds.length} documents from $repositoryName in ${(documentIds.length / limit).ceil()} batches due to Firestore's 'whereIn' limit.",
    );

    final List<Set<String>> batches = [];
    final List<String> idsList = documentIds.toList();

    for (int i = 0; i < idsList.length; i += limit) {
      final int end = (i + limit < idsList.length) ? i + limit : idsList.length;
      batches.add(idsList.sublist(i, end).toSet());
    }

    final Iterable<Stream<Set<T>>> streams = batches.map((batch) {
      return fetchMany(parentDocumentIds: parentDocumentIds, documentIds: batch).stream();
    });

    return CombineLatestStream(streams.toList(), (List<Set<T>> streamResults) {
      return streamResults.expand((set) => set).toSet();
    });
  }

  /// Fetches all objects within the collection of the repository.
  /// If the "future" is wanted, do `fetchAll(...).future()`.
  /// If the "stream" is wanted, do `fetchAll(...).stream()`.
  CollectionReference<T> fetchAll({List<String>? parentDocumentIds}) {
    return collectionReference(parentDocumentIds);
  }

  Stream<Set<T>> fetchAllFromManyStream({required Set<List<String>> parentDocumentIds}) {
    if (parentDocumentIds.isEmpty) return Stream.value({});

    final Iterable<Stream<Set<T>>> list = List.generate(parentDocumentIds.length, (index) {
      final CollectionReference<T> collectionReference = fetchAll(parentDocumentIds: parentDocumentIds.elementAt(index));
      return collectionReference.stream();
    });

    return CombineLatestStream(list, (List<Set<T>> streamResult) => streamResult.expand((all) => all).toSet());
  }

  /// Full update or create objects within the collection of the repository given a list of parent document IDs (the ones that are previous in the path).
  /// If the "future" is wanted of the updated/created objects, do `set(...).future()`.
  /// If the "stream" is wanted of the updated/created objects, do `set(...).stream()`.
  Future<Query<T>> set({required Set<T> objects, List<String>? parentDocumentIds}) async {
    Set<T> objectsToCreate = objects
        .where((T element) => element.id == null)
        .map((T toCreate) => toCreate.copyWith(creationId: const Uuid().v1()) as T)
        .toSet();
    Set<T> objectsToUpdate = objects.where((element) => element.id != null).toSet();

    WriteBatch batch = FirebaseFirestore.instance.batch();

    if (objectsToCreate.isNotEmpty) Debug.logDev("Creating $repositoryName objects: ${objectsToCreate.length}");
    for (T toCreate in objectsToCreate) {
      batch.set(collectionReference(parentDocumentIds).doc(), toCreate);
    }

    if (objectsToUpdate.isNotEmpty) Debug.logDev("Updating $repositoryName objects: ${objectsToUpdate.length}");
    for (T toUpdate in objectsToUpdate) {
      batch.set(collectionReference(parentDocumentIds).doc(toUpdate.id), toUpdate);
    }

    await batch.commit();
    Debug.logUploaded("$repositoryName objects set. Created: ${objectsToCreate.length}, Updated: ${objectsToUpdate.length}");

    // https://stackoverflow.com/a/64603480/7927429 // https://firebase.google.com/docs/firestore/query-data/queries#in_not-in_and_array-contains-any
    // Firestore has a hard limit of 30 elements in an "in" query.
    Debug.logWarningIf(
      objectsToCreate.length > 30,
      "The number of objects to create is greater than 30. So fetching them is not supported by Firestore.",
    );
    Debug.logWarningIf(
      objectsToUpdate.length > 30,
      "The number of objects to update is greater than 30. So fetching them is not supported by Firestore.",
    );

    // Get the references to the updated /created things

    if (objectsToCreate.isEmpty) {
      return collectionReference(parentDocumentIds).where(FieldPath.documentId, whereIn: objectsToUpdate.take(30).map((e) => e.id).toSet());
    }
    if (objectsToUpdate.isEmpty) {
      return collectionReference(parentDocumentIds).where("creationId", whereIn: objectsToCreate.take(30).map((e) => e.creationId).toSet());
    }
    return collectionReference(parentDocumentIds).where(
      Filter.or(
        // https://firebase.google.com/docs/firestore/query-data/queries#dart_12
        Filter(FieldPath.documentId, whereIn: objectsToUpdate.take(30).map((e) => e.id).toSet()),
        Filter("creationId", whereIn: objectsToCreate.take(30).map((e) => e.creationId).toSet()),
      ),
    );
  }

  /// Fully deletes from the database the objects within the collection of the repository given a list of parent document IDs (the ones that are previous in the path).
  Future<void> deleteHard({List<String>? parentDocumentIds, required Set<String> documentIds}) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (String id in documentIds) {
      batch.delete(collectionReference(parentDocumentIds).doc(id));
    }
    await batch.commit();
    Debug.logSuccess("Deleted $repositoryName objects: ${documentIds.length}");
  }

  // #endregion
}
