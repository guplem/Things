import 'package:cloud_firestore/cloud_firestore.dart';

extension QueryExtensions on Query {
  Stream<QuerySnapshot<T>> stream<T>() {
    return snapshots() as Stream<QuerySnapshot<T>>;
  }

  Future<List<QueryDocumentSnapshot>> future() async {
    return (await this.get()).docs;
  }
}