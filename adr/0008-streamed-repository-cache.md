# Singleton repositories with an in-memory cache synced from Firestore streams

## Context

Widgets need instant reads and reactive updates across many screens without each widget querying Firestore on its own. Firestore bills per read, and its snapshot streams are the natural push channel (the server pushes changes to the client). Pure-Dart logic (the prioritization algorithm) has no `BuildContext` and must also get at this state.

## Decision

Each feature has one repository singleton (a factory constructor that returns a cached instance) extending `iStreamedRepository` (real-time cached collections) or `iRepository` (plain CRUD) from `lib/data/`. The streamed repository holds an in-memory cache kept in sync from Firestore snapshot streams. UI reads through `Repository().get([ids])` `ValueNotifier`s and rebuilds via `ValueListenableBuilder`; `rawData` is for instant synchronous calculations only. Pure logic in `packages/things_core/` never reads a repository: it takes cache data as arguments (`allThings`), and the app passes `rawData`. All mutations go through repository methods; widgets never write to Firestore directly.

**Rejected alternatives:** per-widget `StreamBuilder`s on Firestore queries (N parallel listeners, no shared cache, higher read cost; rejected); adopting a state-management package such as Provider or Riverpod (the singleton-repository plus `ValueNotifier` combination already covers the need without adding a dependency; rejected).

## Consequences

**Positive:** one source of truth per collection with push updates; pure-Dart logic gets the cache data without a `BuildContext`; read cost stays bounded.

**Trade-offs and follow-up:** the singletons must resolve in tests, so a test calls `LoggedUserService();` at the start of `main()`. The cache is correctness-critical, so its current behaviour is pinned by characterization tests in `things/test/streamed_repository_test.dart` (a change to that behaviour must update the matching test in the same commit).
