import 'package:cloud_firestore/cloud_firestore.dart';

extension DocumentReferenceExtensions on DocumentReference {
  Stream<DocumentSnapshot<T>> stream<T>() { // TODO: Can it return directly Stream<T> ?
    return snapshots() as Stream<DocumentSnapshot<T>>;
  }

  Future<DocumentSnapshot<T>> future<T>() async { // TODO: Can it return directly Future<T> ?
    return (await get()) as DocumentSnapshot<T>;
  }
}