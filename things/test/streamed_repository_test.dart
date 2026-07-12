// Characterization tests for the in-memory cache in `iStreamedRepository`.
//
// These tests pin down the CURRENT behavior of the cache that every repository
// in the app inherits (see `lib/data/i_streamed_repository.dart`). They inject
// synthetic `Stream<Set<FakeDoc>>` streams via `setupStream`, so no Firebase
// connection is needed. If a future refactor changes this behavior on purpose,
// update the matching test in the same commit and say so in the PR.

import "dart:async";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:flutter_test/flutter_test.dart";
import "package:things/data/firestore_document.dart";
import "package:things/data/i_streamed_repository.dart";

/// Minimal `FirestoreDocument` used only in these tests.
///
/// `==`/`hashCode` are overridden to depend on both `id` and [value] so that a
/// document emitted again with the same `id` but a changed [value] is detected
/// as an update by `setupStream` (which compares `existing.value != item`).
class FakeDoc extends FirestoreDocument {
  FakeDoc({required String super.id, this.value = ""});

  final String value;

  @override
  bool operator ==(Object other) => other is FakeDoc && other.id == id && other.value == value;

  @override
  int get hashCode => Object.hash(id, value);

  @override
  String toString() => "FakeDoc(id: $id, value: $value)";
}

/// Concrete repository over [FakeDoc]. The Firestore-only member
/// (`collectionReference`) throws: these tests must never reach it.
// ignore: camel_case_types
class FakeRepository extends iStreamedRepository<FakeDoc> {
  FakeRepository() : super(repositoryName: "FakeRepository", collectionPath: const ["fakes"]);

  @override
  CollectionReference<FakeDoc> collectionReference([List<String>? parentDocumentIds]) =>
      throw UnimplementedError("collectionReference must not be called in tests");
}

void main() {
  group("Construction", () {
    test("Step 1: constructible and accepts a stream without touching Firebase", () async {
      final FakeRepository repo = FakeRepository();
      expect(
        () => repo.setupStream(clearAndIgnoreNewStream: false, newStream: Stream<Set<FakeDoc>>.value(<FakeDoc>{})),
        returnsNormally,
      );
      await pumpEventQueue();
      expect(repo.rawData, isEmpty);
    });
  });

  group("Cache behavior", () {
    late FakeRepository repo;
    late StreamController<Set<FakeDoc>> controller;

    setUp(() {
      repo = FakeRepository();
      controller = StreamController<Set<FakeDoc>>();
      repo.setupStream(clearAndIgnoreNewStream: false, newStream: controller.stream);
    });

    tearDown(() async {
      await controller.close();
    });

    test("Add: a new document lands in rawData, get() and getAllLoaded", () async {
      final FakeDoc docA = FakeDoc(id: "a", value: "v1");
      controller.add(<FakeDoc>{docA});
      await pumpEventQueue();

      expect(repo.rawData, {docA});
      expect(repo.get(["a"]).first.value, docA);
      expect(repo.getAllLoaded.value.length, 1);
    });

    test("Update: same ID with a changed field reuses the notifier and reports 'updated'", () async {
      final FakeDoc docA = FakeDoc(id: "a", value: "v1");
      final FakeDoc docAUpdated = FakeDoc(id: "a", value: "v2");

      controller.add(<FakeDoc>{docA});
      await pumpEventQueue();
      final ValueNotifier<FakeDoc?> notifierBefore = repo.get(["a"]).first;

      final List<Set<String>> updatedSets = [];
      final List<Set<String>> addedSets = [];
      repo.addUpdateListener((Set<String> added, Set<String> kept, Set<String> removed, Set<String> updated) {
        addedSets.add(added);
        updatedSets.add(updated);
      });

      controller.add(<FakeDoc>{docAUpdated});
      await pumpEventQueue();

      // Same notifier instance, new value.
      expect(identical(repo.get(["a"]).first, notifierBefore), true);
      expect(notifierBefore.value, docAUpdated);
      // The change is reported in the `updated` set, not the `added` set.
      expect(updatedSets.single, {"a"});
      expect(addedSets.single, isEmpty);
    });

    test("Remove: an absent document leaves rawData/getAllLoaded and its notifier is reset to null", () async {
      final FakeDoc docA = FakeDoc(id: "a", value: "v1");
      controller.add(<FakeDoc>{docA});
      await pumpEventQueue();
      final ValueNotifier<FakeDoc?> notifierBefore = repo.get(["a"]).first;
      int notifierFiredCount = 0;
      notifierBefore.addListener(() => notifierFiredCount++);

      final List<Set<String>> removedSets = [];
      repo.addUpdateListener((Set<String> added, Set<String> kept, Set<String> removed, Set<String> updated) {
        removedSets.add(removed);
      });

      controller.add(<FakeDoc>{});
      await pumpEventQueue();

      expect(repo.rawData, isEmpty);
      expect(repo.getAllLoaded.value, isEmpty);
      expect(removedSets.single, {"a"});
      // The notifier obtained earlier is reset to null and fires, so widgets
      // still holding it stop displaying the deleted object. A fresh get()
      // returns a new placeholder notifier (the old one left the map).
      expect(notifierBefore.value, isNull);
      expect(notifierFiredCount, 1);
      expect(repo.get(["a"]).first.value, isNull);
      expect(identical(repo.get(["a"]).first, notifierBefore), false);
    });

    test("Placeholder: get() of an unknown ID returns a null notifier that later receives the value", () async {
      final ValueNotifier<FakeDoc?> placeholder = repo.get(["x"]).first;
      expect(placeholder.value, isNull);
      // A placeholder is not loaded data, so it stays out of rawData/getAllLoaded.
      expect(repo.rawData, isEmpty);
      expect(repo.getAllLoaded.value, isEmpty);

      final List<Set<String>> addedSets = [];
      final List<Set<String>> keptSets = [];
      repo.addUpdateListener((Set<String> added, Set<String> kept, Set<String> removed, Set<String> updated) {
        addedSets.add(added);
        keptSets.add(kept);
      });

      final FakeDoc docX = FakeDoc(id: "x", value: "v1");
      controller.add(<FakeDoc>{docX});
      await pumpEventQueue();

      // The same notifier is reused and now holds the value.
      expect(identical(repo.get(["x"]).first, placeholder), true);
      expect(placeholder.value, docX);

      // Filling a placeholder counts as ADDED (not kept/updated), so getAllLoaded
      // is rebuilt and the document becomes visible in rawData. Before this was
      // fixed, the document stayed invisible to all bulk consumers (schedule,
      // search, dependant-stream setup) whenever nothing else changed alongside it.
      expect(addedSets.single, {"x"});
      expect(keptSets.single, isEmpty);
      expect(repo.rawData, {docX});
      expect(repo.getAllLoaded.value.length, 1);
    });

    test("Unregister: the returned function stops further callbacks", () async {
      int callCount = 0;
      final VoidCallback unregister = repo.addUpdateListener(
        (Set<String> added, Set<String> kept, Set<String> removed, Set<String> updated) => callCount++,
      );

      controller.add(<FakeDoc>{FakeDoc(id: "a", value: "v1")});
      await pumpEventQueue();
      expect(callCount, 1);

      unregister();
      controller.add(<FakeDoc>{FakeDoc(id: "b", value: "v1")});
      await pumpEventQueue();
      expect(callCount, 1);
    });
  });

  group("Placeholder visibility", () {
    test("afterChanges fires when a placeholder-fill is the only change in an emission", () async {
      // Regression for the single-group-user scenario: a page opened via direct URL
      // creates a placeholder before the first emission; if that document is the
      // ONLY one in the emission, afterChanges must still fire (in the app it is
      // what sets up the dependant Things stream for the groups repository).
      final FakeRepository repo = FakeRepository();
      final StreamController<Set<FakeDoc>> controller = StreamController<Set<FakeDoc>>();
      addTearDown(() async => controller.close());

      final List<Set<String>> afterChangesAdded = [];
      repo.setupStream(
        clearAndIgnoreNewStream: false,
        newStream: controller.stream,
        afterChanges: (Set<String> added, Set<String> kept, Set<String> removed) => afterChangesAdded.add(added),
      );

      repo.get(["only"]); // Placeholder created before the first emission
      controller.add(<FakeDoc>{FakeDoc(id: "only", value: "v1")});
      await pumpEventQueue();

      expect(afterChangesAdded.single, {"only"});
      expect(repo.rawData.length, 1);
    });
  });

  group("Clear and stream replacement", () {
    test("Clear: clearAndIgnoreNewStream empties the cache and reports all IDs as removed", () async {
      final FakeRepository repo = FakeRepository();
      final StreamController<Set<FakeDoc>> controller = StreamController<Set<FakeDoc>>();
      addTearDown(() async => controller.close());
      repo.setupStream(clearAndIgnoreNewStream: false, newStream: controller.stream);

      controller.add(<FakeDoc>{FakeDoc(id: "a", value: "v1"), FakeDoc(id: "b", value: "v1")});
      await pumpEventQueue();
      expect(repo.rawData.length, 2);

      Set<String>? removedReported;
      repo.setupStream(
        clearAndIgnoreNewStream: true,
        newStream: const Stream<Set<FakeDoc>>.empty(),
        afterChanges: (Set<String> added, Set<String> kept, Set<String> removed) => removedReported = removed,
      );

      expect(repo.rawData, isEmpty);
      expect(repo.getAllLoaded.value, isEmpty);
      expect(removedReported, {"a", "b"});
    });

    test("Stream replacement: calling setupStream again cancels the old subscription", () async {
      final FakeRepository repo = FakeRepository();
      final StreamController<Set<FakeDoc>> oldController = StreamController<Set<FakeDoc>>();
      final StreamController<Set<FakeDoc>> newController = StreamController<Set<FakeDoc>>();
      addTearDown(() async {
        await oldController.close();
        await newController.close();
      });

      repo.setupStream(clearAndIgnoreNewStream: false, newStream: oldController.stream);
      final FakeDoc docA = FakeDoc(id: "a", value: "v1");
      oldController.add(<FakeDoc>{docA});
      await pumpEventQueue();
      expect(repo.rawData, {docA});

      // Replace the stream. The old subscription is cancelled.
      repo.setupStream(clearAndIgnoreNewStream: false, newStream: newController.stream);

      // Emitting on the OLD controller now changes nothing.
      oldController.add(<FakeDoc>{FakeDoc(id: "b", value: "v1")});
      await pumpEventQueue();
      expect(repo.rawData.any((FakeDoc d) => d.id == "b"), false);

      // The NEW stream drives the cache.
      final FakeDoc docC = FakeDoc(id: "c", value: "v1");
      newController.add(<FakeDoc>{docC});
      await pumpEventQueue();
      expect(repo.rawData.contains(docC), true);
    });
  });
}
