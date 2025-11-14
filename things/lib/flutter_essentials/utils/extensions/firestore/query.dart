import "package:cloud_firestore/cloud_firestore.dart";
import "package:rxdart/rxdart.dart";
import "package:things/flutter_essentials/library.dart";

extension QueryExtensions on Query {
  Stream<Set<T>> stream<T>() {
    return (snapshots() as Stream<QuerySnapshot<T>>)
        .doOnError((error, stack) {
          Debug.logError(
            "Error getting contents of a query stream: $error\nCollection: ${_getQueryPath()}\nType: ${T.toString()}",
            asException: false,
          );
          throw error;
        })
        .map((event) => event.docs.map((doc) => doc.data()).toSet());
  }

  Future<Set<T>> future<T>() async {
    final result = await get().onError((error, stackTrace) {
      Debug.logError("Error getting contents of a query future: $error\nCollection: ${_getQueryPath()}\nType: ${T.toString()}", asException: false);
      throw error!;
    });

    return result.docs.map((doc) => doc.data() as T).toSet();
  }

  // Helper method to extract query path information
  String _getQueryPath() {
    try {
      // For collection groups and collections, this extracts the path
      if (this is CollectionReference) {
        return (this as CollectionReference).path;
      }

      // Try to get as much info as possible about the query
      return toString();
    } catch (e) {
      return "Unknown path";
    }
  }
}
