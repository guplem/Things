import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/i_repository.dart";

class NeedRepository extends iRepository<NeedFS> {
  // Static private reference to the instance
  static NeedRepository? _instance;

  // Singleton pattern
  factory NeedRepository() => _instance ??= NeedRepository._();

  // Private constructor
  NeedRepository._()
      : super(
          repositoryName: "NeedRepository",
          collectionPath: ["needs"],
        );

  @override
  @protected
  CollectionReference<NeedFS> collectionReference([List<String>? parentDocumentIds]) {
    cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)] ??= collectionPath(parentDocumentIds).withConverter<NeedFS>(
      fromFirestore: (snapshot, _) => NeedFSMapper.fromMap({...snapshot.data()!, "id": snapshot.id}), // Because ID is not stored as a property in the database, it is the document "name"
      toFirestore: (dataObj, _) {
        Map<String, dynamic> json = dataObj.toMap();
        json.remove("id"); // Because the ID is not stored as a property in the database, it is the document "name"
        return json;
      },
    );

    return cachedCollectionsReference[getCachedCollectionReferenceKey(parentDocumentIds)]!;
  }

//#region Fetching

//#endregion

//#region Update

//#endregion
}
