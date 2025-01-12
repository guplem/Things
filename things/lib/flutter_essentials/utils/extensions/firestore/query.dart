import "package:cloud_firestore/cloud_firestore.dart";
import "package:rxdart/rxdart.dart";
import "package:things/flutter_essentials/library.dart";

extension QueryExtensions on Query {
  Stream<Set<T>> stream<T>() {
    return (snapshots() as Stream<QuerySnapshot<T>>).doOnError((error, stack) {
      DebugOld.logError("Error getting contents of a query stream: $error", asException: false);
      throw error;
    }).map((event) => event.docs.map((doc) => doc.data()).toSet());
  }

  Future<Set<T>> future<T>() async {
    final result = await get().onError((error, stackTrace) {
      DebugOld.logError("Error getting contents of a query future: $error", asException: false);
      throw error!;
    });

    return result.docs.map((doc) => doc.data() as T).toSet();
  }
}
