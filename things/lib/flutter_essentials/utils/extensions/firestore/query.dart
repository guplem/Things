import "package:cloud_firestore/cloud_firestore.dart";

extension QueryExtensions on Query {
  Stream<List<T>> stream<T>() {
    return (snapshots() as Stream<QuerySnapshot<T>>).map((event) => event.docs.map((doc) => doc.data()).toList());
  }

  Future<List<T>> future<T>() async {
    return (await get()).docs.map((doc) => doc.data() as T).toList();
  }
}