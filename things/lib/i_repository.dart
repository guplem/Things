import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/flutter_essentials/library.dart";

/// Each of the elements of the path to a Firestore location.
/// Composed by a collection name and an optional document ID (used only when the target element is a document and not an entire collection).
class FirestoreLocation {
  String collection;
  String? documentId;

  FirestoreLocation(this.collection, [this.documentId]);
}

abstract class iRepository<T> {

  /// Returns the path to a collection given a list of documents.
  /// The documents exists because a collection can be inside a document and so on.
  /// The collections are hard-coded in the repository of that particular collection, but the documents are dynamic.
  @protected
  List<FirestoreLocation> collectionPath([List<String>? documents]);

  /// Returns a reference to a collection given a path.
  /// This pointer should only be used to create a collection reference, which is then used to perform CRUD operations.
  /// PATH: A map that represents <collectionName, documentId> pairs.
  @protected
  CollectionReference collectionPointer(List<FirestoreLocation> path) {
    // FirebaseFirestore.instance.collection("groups").doc(parentCollectionId).collection("things")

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

  /// Returns a reference to a collection given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects.
  @protected
  CollectionReference<T> collectionReference([List<String>? documents]);

  /// Returns a reference to a document given a list of documents.
  /// This reference has a converter that maps Firestore documents to Dart objects thanks to using the collection reference internally.
  @protected
  DocumentReference<T> documentReference(List<String> documentsPath);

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
