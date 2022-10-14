import 'package:cloud_firestore/cloud_firestore.dart';

extension QueryExtensions on Query {
  Stream<QuerySnapshot<T>> stream<T>() {
    return snapshots() as Stream<QuerySnapshot<T>>;
  }

  Future<List<T>> future<T>() async {
    return (await get()).docs.map((doc) => doc.data()).toList() as List<T>;
  }
}