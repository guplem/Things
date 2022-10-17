import 'package:cloud_firestore/cloud_firestore.dart';

extension DocumentReferenceExtensions on DocumentReference {
  Stream<DocumentSnapshot<T>> stream<T>() {
    return snapshots() as Stream<DocumentSnapshot<T>>;
  }

  Future<DocumentSnapshot<T>> future<T>() async {
    return (await get()) as DocumentSnapshot<T>;
  }
}