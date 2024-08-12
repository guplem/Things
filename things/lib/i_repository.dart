import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:things/flutter_essentials/library.dart";

/// Each of the elements of the path to a Firestore location.
/// Composed by a collection name and an optional document ID (used only when the target element is a document and not an entire collection).
class FirestoreLocation {
  String collection;
  String? documentId;

  FirestoreLocation(this.collection, [this.documentId]);
}

abstract class iRepository<T> {
  iRepository({
    required this.repositoryName,
    required List<String> collectionPath,
  }) {
    if (collectionPath.isEmpty) {
      // TODO: Turn into assertion with new Debug class
      Debug.logError("The collection path of $repositoryName must contain at least one element.");
    }
    this._collectionPath = collectionPath;
  }

  final String repositoryName;
  late final List<String> _collectionPath;

  /// Returns the path/route in Firestore to a collection given a list of documents.
  /// The documents parameter exists because a collection can be inside a document and so on.
  /// The collections names are provided in the constructor of the repository.
  List<FirestoreLocation> _collectionFirestoreLocation([List<String>? documents]) {

    int documentsLength = documents != null ? documents.length : 0;
    int requiredDocumentsLength = _collectionPath.length - 1;

    if (documentsLength != requiredDocumentsLength) {
      // TODO: Turn into assertion with new Debug class
      Debug.logError("To obtain the path for the collection of the $repositoryName, $requiredDocumentsLength document${requiredDocumentsLength > 1 ? "s" : ""} must be provided.");
    }

    List<FirestoreLocation> path = [];
    for (int i = 0; i < _collectionPath.length; i++) {
      path.add(FirestoreLocation(_collectionPath[i], documents != null && i < documents.length ? documents[i] : null));
    }

    return path;
  }

  /// Returns a collection given a path (without the appropriate converters).
  /// This should only be used to create a collection reference, which will have the converters.
  /// The documents parameter exists because a collection can be inside a document and so on.
  @protected
  CollectionReference collectionPath([List<String>? documents]) {
    // FirebaseFirestore.instance.collection("groups").doc(parentCollectionId).collection("things")

    List<FirestoreLocation> path = _collectionFirestoreLocation(documents);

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

    Debug.logError("The last route in the path must contain only a collection, not a document.\nReturning the last collection ignoring the document in the last route.");
    return lastCollection!;
  }

  /// Cached collection references to avoid creating the same reference multiple times.
  @protected
  final Map<String, CollectionReference<T>> cachedCollectionsReference = {};

  /// Returns a key to be used in the cachedCollectionsReference map.
  @protected
  String getCachedCollectionReferenceKey(List<String>? documents) {
    return documents?.join("/") ?? "";
  }

  /// Returns a reference to a collection given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects.
  @protected
  CollectionReference<T> collectionReference([List<String>? documents]);

  /// Returns a reference to a document given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects thanks to using the collection reference internally.
  /// The documents parameter points to the document to be referenced. And it is a list because a document can be inside a document and so on.
  @protected
  DocumentReference<T> documentReference(List<String> documents) {

    int documentsLength = documents.length;
    int requiredDocumentsLength = _collectionPath.length;

    if (documentsLength != requiredDocumentsLength) {
      // TODO: Turn into assertion with new Debug class
      Debug.logError("To obtain the reference for the document of the $repositoryName, $requiredDocumentsLength document${requiredDocumentsLength > 1 ? "s" : ""} must be provided.");
    }

    List<String> collectionPath = documents.sublist(0, documents.length - 1);
    CollectionReference<T> collectionRef = collectionReference(collectionPath);
    return collectionRef.doc(documents.last);
  }

// // CRUD operations
// // Create
// Future<T> create(T item);
//
// Future<List<T>> createMany(List<T> items);
//
// // Read
// Future<T?> get(String id);
//
// Stream<T?> getStream(String id);
//
// Future<List<T>> getAll();
//
// Stream<List<T>> getAllStream();
//
// // Update
// Future<void> update(T item);
//
// Future<void> updateMany(List<T> items);
//
// // Delete
// Future<void> delete(String id);
//
// Future<void> deleteMany(List<String> ids);
//
// // Query
// Query<T> query();
//
// Future<List<T>> queryFuture(Query<T> query);
//
// Stream<List<T>> queryStream(Query<T> query);
}
