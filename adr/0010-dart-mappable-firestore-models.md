# dart_mappable models as the Firestore document contract

## Context

Firestore documents need typed Dart models with serialization, equality, and copy support. The mapping between a Dart field and its stored field name is a persistent schema: it must survive refactors, because renaming the stored name breaks every document already written.

## Decision

Models live in `packages/things_core/` (see `0012-pure-dart-core-package.md`). They are `*_fs.dart` classes that extend `FirestoreDocument` and mix in the generated `<Name>Mappable`. `FirestoreDocument` is annotated `@MappableClass(discriminatorKey: "documentType")`; each concrete model sets its `@MappableClass(discriminatorValue: "<Name>")`, so polymorphic documents can be read back as the right type. Every persisted field carries `@MappableField(key: "...")`; that `key` string is the stored Firestore field name and is the schema. Renaming a Dart field is safe; changing a `key` breaks existing documents and needs an explicit data migration (the `rename-symbol` skill enforces this). Custom value mappers (such as `DurationMapper`) register through `includeCustomMappers` on the model, so `fromMap` works with no global setup. Validation needs localization, so it lives in app extensions (`ThingFSApp.getInvalidErrors(BuildContext)` and `GroupFSApp.getInvalidErrors`), which return a localized error string or `null`; pages call it to block saving. The app re-exports each core model from its old `*_fs.dart` path.

The generated mapper files (`*.mapper.dart`) are committed to git alongside the source, and codegen regenerates them locally and in CI after a model changes. Run `dart run build_runner build --delete-conflicting-outputs` in `packages/things_core` for the models, and in `things/` for the routes. A golden test pins the stored JSON. Never hand-edit a generated file.

A new stored key must also go into the matching `isValid*()` key list in `things/firestore.rules` in the same change; `packages/things_core/test/firestore_rules_keys_test.dart` fails otherwise (see `0002-firestore-security-rules-authorization.md`).

**Rejected alternatives:** freezed + json_serializable (more boilerplate for the same result here; rejected); hand-written `toMap`/`fromMap` (drifts from the fields and loses the explicit stored-key contract; rejected).

## Consequences

**Positive:** the stored schema is explicit and grep-able (`@MappableField(key:`); each model carries its own validation.

**Trade-offs and follow-up:** codegen must run after every model change (a `.claude/settings.json` hook reminds about it); the `key:` strings are a public contract that a refactor must not touch without a migration.
