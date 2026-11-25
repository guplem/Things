---
name: add-feature-module
description: Add a new feature module to the Things app - model, repository, UI widgets, route, translations, and tests. Use when creating any new feature, page, or entity.
---

# Add a feature module

Before writing code, delegate to the **pattern-scout** agent on the closest existing module (for example `things/lib/module/group/`) and mirror what it reports. The steps below are the checklist; the existing modules are the spec.

Paths are under `things/lib/` and commands run from `things/`, unless a step names `packages/things_core/`.

1. **Model** in the core package at `packages/things_core/lib/src/<feature>/<feature>_fs.dart`:
   - Export it from `packages/things_core/lib/things_core.dart`, and run `dart run build_runner build` from `packages/things_core/` to create its committed `*.mapper.dart`.
   - Extend `FirestoreDocument`, annotate `@MappableClass(discriminatorValue: "<Feature>")`, mix in `<Feature>FSMappable`, and annotate each field with `@MappableField(key: "...")`.
   - Add the pure logic here, with its inputs as arguments (no singletons, no Flutter).
   - Add an app file `module/<feature>/data/<feature>_fs.dart` that re-exports the model (see `module/thing/data/thing_fs.dart`). Put `getInvalidErrors(context)` in an extension there; it returns a localized error string or `null`, and pages use it to block saving.
2. **Repository** at `module/<feature>/data/<feature>_repository.dart`:
   - Singleton: `factory XRepository() => _instance ??= XRepository._initialize();`
   - Extend `iStreamedRepository` (real-time cached data) or `iRepository` (plain CRUD) from `lib/data/`.
3. **UI** in `module/<feature>/`:
   - `<feature>_page.dart` built on `ScaffoldCustom`.
   - Edit forms as `DataWidget`s (`initialValue` + `onUpdate` callback), wrapped with `DataWidget.inCard(...)`.
   - Form pages hold `ValueNotifier<bool> savingNotifier` and `ValueNotifier<String?> forbidingSaveErrorNotifier` to drive the save button (see `module/group/group_page.dart`).
   - Compact displays as `<feature>_preview.dart`; selection UIs as `<feature>_selector.dart`.
4. **Route**: add the page to `lib/router/app_router.dart` with the right guards (`AuthGuard`, `AccessGuard`, `AdminGuard`, `DebugGuard`), run codegen, then navigate with `AppRouter().navigate(<Feature>PageRoute(...))`. Never `push()`.
5. **Translations**: add every user-visible string to BOTH `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`, run `flutter gen-l10n`, and read them via `localizedText(context).<key>`.
6. **Tests** in `packages/things_core/test/` for the model and its pure logic (use `package:test` and pass every input), and in `things/test/` for the app, modeled after `algorithm_test.dart` / `categorization_test.dart` (pure Dart, no Firestore emulator). In `things/test/`, call `LoggedUserService();` at the start of `main()` so singletons resolve. Per the TDD rule in `AGENTS.md`, write each behaviour's failing test before the code that makes it pass: in practice, write the model test alongside step 1, red first.

Finish by delegating to the **validate** agent.
