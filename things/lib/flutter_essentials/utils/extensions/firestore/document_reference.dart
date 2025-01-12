import "package:cloud_firestore/cloud_firestore.dart";
import "package:rxdart/rxdart.dart";
import "package:things/flutter_essentials/library.dart";

extension DocumentReferenceExtensions on DocumentReference {
  Stream<T?> stream<T>() {
    return (snapshots() as Stream<DocumentSnapshot<T>>).doOnError((error, stackTrace) {
      DebugOld.logError("Error getting contents of a document reference stream: $error", asException: false);
      throw error;
    }).map((event) => event.data());
  }

  Future<T?> future<T>() async {
    return ((await get().onError((error, stackTrace) {
      DebugOld.logError("Error getting contents of a document reference future: $error", asException: false);
      throw error!;
    })) as DocumentSnapshot<T>)
        .data();
  }
}
