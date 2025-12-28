# Copilot Instructions for AI Coding Agents

## Project Overview

**Things** is a Flutter/Dart web-first task management app. Users manage "Things" (tasks) organized into "Groups" (collections). The app auto-selects which task users should do next via a prioritization algorithm. Flutter code is in `things/` (monorepo structure).

## Architecture

### Directory Structure (`things/lib/`)

```
lib/
├── data/               # Base classes: FirestoreDocument, iRepository, iStreamedRepository
├── module/             # Feature modules (thing/, group/, auth/, need/, schedule/, etc.)
│   └── MODULE_NAME/
│       ├── data/       # Models (*_fs.dart) + repositories (*_repository.dart)
│       ├── *_page.dart       # Full page using ScaffoldCustom
│       ├── *_editor.dart     # DataWidget for editing
│       ├── *_selector.dart   # DataWidget for selection
│       └── *_preview.dart    # Compact visualization
├── router/             # auto_route config + guards (AuthGuard, AccessGuard)
├── global/             # Shared widgets and utilities
├── theme/              # ThemeCustom, ThemeDynamic
├── l10n/               # Localization (ARB files, wrapper.dart)
└── flutter_essentials/ # Extension methods and reusable widgets
```

### Key Patterns

**Singleton Repositories** – All repositories use the singleton pattern:

```dart
factory GroupRepository() => _instance ??= GroupRepository._initialize();
```

**Streamed Repositories** – `iStreamedRepository` maintains in-memory cache with real-time Firestore updates. Access data via `ValueNotifier`:

```dart
ValueListenableBuilder<ThingFS?>(
  valueListenable: ThingRepository().get([thingId]).first,
  builder: (context, thing, _) => thing == null ? Loading() : ThingView(thing),
)
```

**Dependencies & Dependants** – Core concept for task prerequisites:

- **Dependencies**: Things that THIS thing requires to be completed first. Stored in `ThingFS.dependencies`.
- **Dependants**: Other things that require THIS thing. Computed dynamically via `dependantsOfThing()`.
- The `Dependency` class includes a `dependantThingId` field to ensure uniqueness when used as Map keys, since multiple things can depend on the same required thing.

**Models** – Use `@MappableClass` with `dart_mappable`. Include validation via `getInvalidErrors(context)`:

```dart
@MappableClass(discriminatorValue: "Thing")
class ThingFS extends FirestoreDocument with ThingFSMappable {
  @MappableField(key: "name") final String? name;
  // ...
  @override
  String? getInvalidErrors(BuildContext context) => name == null ? localizedText(context).nameRequired : null;
}
```

**DataWidget Pattern** – Abstract class for form editors/selectors with `initialValue` and `onUpdate` callback. Use `DataWidget.inCard()` for consistent styling.

**Form Pages** – Pages use `ValueNotifier` for save state and validation:

```dart
final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);
```

**Navigation** – Use `auto_route` with guards. Always use `navigate()` instead of `push()` for web URL support.

## Commands

| Task                 | Command                                                                      |
| -------------------- | ---------------------------------------------------------------------------- |
| Install dependencies | `flutter pub get`                                                            |
| **Code generation**  | `dart run build_runner build --delete-conflicting-outputs; flutter gen-l10n` |
| Run debug            | `flutter run -d chrome`                                                      |
| Run release          | `flutter run --release`                                                      |
| Run tests            | `flutter test`                                                               |
| Build web            | `flutter build web --release --web-renderer canvaskit`                       |

**Critical:** Run code generation after changing models (`*_fs.dart`), routes (`app_router.dart`), or localization (`*.arb`).

## Adding a New Feature

1. **Model**: Create `lib/module/FEATURE/data/feature_fs.dart` with `@MappableClass`
2. **Repository**: Create singleton extending `iStreamedRepository` or `iRepository`
3. **UI**: Add `feature_page.dart` (using `ScaffoldCustom.scrollable`), editors, previews
4. **Route**: Add to `lib/router/app_router.dart` with appropriate guards, run codegen
5. **Localization**: Add strings to `lib/l10n/app_en.arb` and `app_es.arb`, run `flutter gen-l10n`
6. **Tests**: Add to `things/test/`

## Conventions

- **Theme**: Use `ThemeCustom.colorScheme(context)`, `ThemeCustom.textTheme(context)` instead of `Theme.of(context)`
- **Localization**: Always use `localizedText(context).stringKey`, never hardcode strings
- **State**: Prefer `ValueNotifier`/`ValueListenableBuilder` over `setState` for targeted rebuilds
- **Routing guards**: `AuthGuard` (requires login), `AccessGuard` (group membership), `AdminGuard`, `DebugGuard`

## Testing

Test credentials: `test@test.com` / `123456`

Tests use `flutter_test`. Initialize `LoggedUserService()` in tests to avoid null errors.
