import "package:cloud_firestore/cloud_firestore.dart";

extension QueryExtensions on Query {
  Stream<QuerySnapshot<T>> stream<T>() { // TODO: Can it return directly Stream<List<T>> ?
    return snapshots() as Stream<QuerySnapshot<T>>;
  }

  Future<List<T>> future<T>() async {
    return (await get()).docs.map((doc) => doc.data() as T).toList();
  }
}