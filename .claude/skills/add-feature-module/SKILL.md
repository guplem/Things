---
name: add-feature-module
description: Add a new feature module to the Things app - model, repository, UI widgets, route, translations, and tests. Use when creating any new feature, page, or entity.
---

# Add a feature module

Before writing code, delegate to the **pattern-scout** agent on the closest existing module (for example `things/lib/module/group/`) and mirror what it reports. The steps below are the checklist; the existing modules are the spec.

All paths are under `things/lib/` and all commands run from `things/`.

1. **Model** at `module/<feature>/data/<feature>_fs.dart`:
   - Extend `FirestoreDocument`, annotate `@MappableClass(discriminatorValue: "<Feature>")`, mix in `<Feature>FSMappable`, and annotate each field with `@MappableField(key: "...")`.
   - Implement `getInvalidErrors(context)` returning a localized error string or `null`; pages use it to block saving.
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
6. **Tests** in `things/test/`, modeled after `algorithm_test.dart` / `categorization_test.dart` (pure Dart, no Firestore emulator). Call `LoggedUserService();` at the start of `main()` so singletons resolve. Per the TDD rule in `AGENTS.md`, write each behaviour's failing test before the code that makes it pass: in practice, write the model test alongside step 1, red first.

Finish by delegating to the **validate** agent.
