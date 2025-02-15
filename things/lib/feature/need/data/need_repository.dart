import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:fuzzywuzzy/fuzzywuzzy.dart";
import "package:fuzzywuzzy/model/extracted_result.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/i_many_streamed_repository.dart";

class NeedRepository extends iManyStreamedRepository<NeedFS> {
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

  List<NeedFS> needsSearch({required String searchText, Set<NeedFS>? needs, int limit = 20}) {
    needs ??= dataNotifiers.value.map((e) => e.value).toSet();

    List<ExtractedResult<NeedFS>> results = extractTop<NeedFS>(
      query: searchText,
      limit: limit,
      choices: needs.toList(growable: false),
      getter: (thing) => thing.name.toLowerCase(),
      cutoff: 40, // out of 100 (?) - the higher the more accurate but less results
    );

    return results.map((e) => e.choice).toList();
  }

//#endregion

//#region data STREAM

  @override
  void setupStream() {
    streamSubscription?.cancel();

    if (!LoggedUserService().userIsLogged) {
      dataNotifiers.value = {};
      stream = Stream.value({});
      return;
    }

    stream = fetchAll().stream();
    streamSubscription = stream.listen((Set<NeedFS> needs) {
      Debug.logDev("Needs have been updated.");

      final Set<ValueNotifier<NeedFS>> newNeeds = {};
      final Set<ValueNotifier<NeedFS>> needsToMaintain = {};

      // Check if anything has changed

      for (NeedFS need in needs) {
        final ValueNotifier<NeedFS>? existingNeed = dataNotifiers.value.firstWhereOrNull((element) => element.value.id == need.id);
        if (existingNeed != null) {
          // The need already exists in the list
          // We add it from the list of needs to maintain, since it is still in use
          needsToMaintain.add(existingNeed);
          if (existingNeed.value != need) {
            // The need has changed, so we update it
            existingNeed.value = need;
          }
        } else {
          // The need is new
          newNeeds.add(ValueNotifier(need));
        }
      }

      if (newNeeds.isNotEmpty || needsToMaintain.length != dataNotifiers.value.length) {
        // Something has changed. Either new needs have been added or some have been removed
        dataNotifiers.value = {...newNeeds, ...needsToMaintain};
      }
    });
  }

//#endregion
}
