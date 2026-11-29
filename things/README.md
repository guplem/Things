# The "Things" App

**Things** is a Flutter web application that helps users manage tasks by automatically selecting the optimal task to work on at any given moment, eliminating decision fatigue.

## How It Works

### Core Concepts

| Concept | Description |
|---------|-------------|
| **Thing** | A task with properties like importance, duration, deadline, dependencies, and completion status |
| **Group** | A project or category that contains Things and its own set of Needs. Each Thing belongs to one Group and users can be members of multiple Groups. |
| **Dependency** | A Thing can require other Things to be completed first (either temporarily or fully finished) |
| **Session** | A work period where the app suggests Things based on user preferences and available time |
| **Need** | External requirements (e.g., "at computer", "has internet") defined per Group that affect which Things can be done. Each Group has its own set of Needs relevant to its Things. |

### Session Flow

1. User starts a session by configuring:
   - **Groups preference**: Which Groups to work on (avoid, deprioritize, or include)
   - **Covered needs**: What resources/conditions the user currently has (organized by Group)
   - **Minimum importance**: Threshold for task importance
   - **Duration**: How long the session will last

2. The app suggests the best Thing to work on using the prioritization algorithm

3. User can:
   - **Complete** the Thing → app suggests the next one
   - **Reject** the Thing → app updates rejection timestamp and suggests another

### Prioritization Algorithm

The algorithm in `PrioritizationAlgorithm.getBest()` (which calls `Prioritization.getBest()` in `packages/things_core`) selects the optimal Thing using this priority order:

1. **Importance** (highest first)
   - Base importance: 0.0 (none) to 1.0 (critical), default is ~0.67
   - Importance propagates UP from dependencies: if Thing A depends on Thing B, B inherits A's importance if higher
   - Avoided groups reduce importance (×0.9 for deprioritize, ×0.01 for avoid)

2. **Urgency** (closest deadline first)
   - Things with imminent deadlines take priority among equally important Things

3. **Duration** (longer tasks first, with inertia exception)
   - Among equally urgent Things, prefer longer tasks (better to tackle them early)
   - **Exception**: When starting a session and "Start with short task" is enabled, the first Thing will be a short task to help build momentum and overcome inertia

4. **Rejection history** (oldest rejection first)
   - Among equal duration Things, prefer those the user hasn't rejected recently

Before the ranking, the algorithm leaves out every Thing that cannot be done now. A Thing that needs a Need that the user marked as not covered is left out too. The pick of the active Thing (`Prioritization.pickActiveThing`) and the session schedule both apply this rule, so the app never proposes such a Thing.

**Thing States:**
- `blocked()`: Cannot be done now (future start date, unfinished dependency, recently rejected, deleted, outside weekly schedule, too long for remaining time, or fully finished)
- `impossibleToDo()`: Has an unmet need
- `readyToDo()`: Not blocked AND not impossible
- `temporallyFinished()`: Completed for the current time period (respects wait times and repetition schedules)
- `fullyFinished()`: Completed all required repetitions forever

## Development Philosophy

- **Fluidity**: Users expect a responsive, smooth experience
- **Simplicity**: Straightforward UI that doesn't require learning
- **Maintainability**: Clear, documented code that junior developers can understand and extend
- **Scalability**: Architecture that supports growing features

## Contributing

### Software Requirements
- Flutter 3.47.9, the exact version in [`.fvmrc`](.fvmrc). CI uses the same version. Install it with [FVM](https://fvm.app) or by hand.
- Dart SDK >=3.10.0
- Firebase CLI (for manual deployments)
- Node.js and Java (only to run the Firestore rules tests)

### Setup
```bash
flutter doctor          # Verify Flutter installation
git clone <repository>  # Clone the repository
cd things
flutter pub get         # Install dependencies (also resolves the local things_core package)
```

First time here? Create and connect your own Firebase project first: see "Deploy your own instance" in the [root README](/README.md).

### Instance values

An "instance" is one deployment of Things on one Firebase project. The values below belong to an instance, not to the code. The repository holds none of their values, so a fork ships no value of another instance until its owner sets their own. None of them is a secret: they all end up in the web app that the browser downloads.

The app reads them at build time with `--dart-define` (a Flutter flag that compiles a value into the app). An empty value turns its feature off.

| Name | What it does | Empty means |
|---|---|---|
| `FIREBASE_PROJECT_ID` | The id of your Firebase project. It must match the `projectId` of the web options in `lib/global/firebase_options.dart`, which `flutterfire configure` writes. The deploy stops when they differ. **Required.** | The app does not start and shows what to configure. |
| `GOOGLE_OAUTH_CLIENT_ID` | The Web client id for "Sign in with Google" (Firebase console > Authentication > Sign-in method > Google > Web SDK configuration). | Email and password sign-in only. |
| `TERMS_AND_CONDITIONS_URL` | The link next to "terms and conditions" on the login page. | No link. |
| `CREDITS_NAME` | The name in the "Made with ❤️ by ..." line in Settings. | The line names the author of the project. To remove the line, change `lib/global/app_config.dart`. |
| `CREDITS_URL` | The page that opens when a person taps the credits line. | The line opens the author's page. |
| `ADMIN_USER_IDS` | Comma-separated Firebase Auth user ids (Firebase console > Authentication > Users) that may open the admin pages. Debug builds give admin access to everyone. | No admins in release builds. |

Where to set them:

- **Deploy (GitHub Actions):** set each one as a repository **variable** with the same name (Settings > Secrets and variables > Actions > Variables). The deploy workflow passes them to the build. The deploy also needs the secret `FIREBASE_SERVICE_ACCOUNT` and can take the variable `FIREBASE_HOSTING_SITES`; see "Deploy your own instance" in the [root README](/README.md).
- **Local runs:** copy `instance.example.json` to `instance.json` (git ignores it) and fill in your values. Then pass the file to every run and build: `flutter run -d chrome --dart-define-from-file=instance.json`. The VS Code and Android Studio run configurations in this folder already pass it.

Two other things carry an instance's identity, and you change them with tools, not with a value:

- `lib/global/firebase_options.dart` (with `ios/firebase_app_id_file.json` and `macos/firebase_app_id_file.json`): run `flutterfire configure --project=<your-project-id> --platforms=web` and commit the result. The command keeps the other platforms of an existing file unchanged, so the Android, iOS and macOS options still point to the original project. The deploy then shows a warning for each one. The web app does not use them; to fix them, run the command again with `--platforms=android,ios,macos`.
- The application ids of the mobile and desktop builds (`android/app/build.gradle` and the Kotlin package folder, the iOS and macOS Xcode project files, `macos/Runner/Configs/AppInfo.xcconfig`, `linux/CMakeLists.txt`, `windows/runner/Runner.rc`) still name the original author. Things deploys only the web app, so a web instance does not use them. Change them only if you build for those platforms.

### Git hooks (recommended)

This repo ships local git hooks through [lefthook](https://github.com/evilmartians/lefthook) (a small tool that runs scripts on git events). On every commit they run the same format check and `flutter analyze` that CI runs, so a problem is caught before you push instead of only at the merge gate. Install once per clone:

```bash
npm install -g lefthook   # you already have Node for the Firebase CLI; other options: https://github.com/evilmartians/lefthook/blob/master/docs/install.md
lefthook install          # run from the repo root; this wires the hooks into .git/hooks
```

After that, `git commit` runs the checks automatically. The hook config is [`lefthook.yml`](/lefthook.yml) at the repo root.

If your local Flutter SDK is older than the one CI uses, `flutter analyze` can report an error your change did not cause. When that happens, commit with `git commit --no-verify` to skip the hook once, and let CI (which uses the Flutter version in `.fvmrc`) be the source of truth.

### Running the Project

Every run needs your instance values (see "Instance values" above):

```bash
# Debug mode (hot reload enabled)
flutter run -d chrome --dart-define-from-file=instance.json

# Release mode (production performance)
flutter run --release -d chrome --dart-define-from-file=instance.json

# List available devices
flutter devices
```

### Code Generation

The project uses code generation for routing, serialization, and localization:

```bash
dart run build_runner build --delete-conflicting-outputs; flutter gen-l10n
```

The models and their mappers are generated in the core package: see [packages/things_core/README.md](/packages/things_core/README.md).

This generates:
- `*.mapper.dart` files for dart_mappable (serialization of the app's search filter)
- `*.gr.dart` files for auto_route (navigation)
- Localization files in `lib/l10n/`

### Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/algorithm_test.dart

# Run tests matching a name pattern
flutter test --name "getBest returns"
```

**Test files:**
- `algorithm_test.dart`: Prioritization algorithm and scheduling logic
- `categorization_test.dart`: Thing states (blocked, ready, finished, etc.)
- `widget_test.dart`: UI component tests

Tests of the models, the schedule classes, and the date extensions live in the core package: run `dart test` from `packages/things_core/`.

Tests of `firestore.rules` run in the Firestore emulator. Run `npm ci && npm test` in `firestore_rules_test/`. They need Node.js and Java, and CI runs them.

**Test account:** create your own test account with any email/password via the app's sign-up form.

### Command-line program (CLI)

`things` is a command-line program for the same data. It lets a person or an AI assistant use their Things from a terminal. It is a pure-Dart package (no Flutter) in [`packages/things_cli/`](/packages/things_cli/README.md), next to this app. It logs in with the email and password of your account and works with any deployed instance. The Firestore security rules apply to it exactly as to the app. To install it with one command, without Dart, see [Install](/packages/things_cli/README.md#install). Its README also explains how to build and use it, where it stores the login, and how to revoke access. To let an AI assistant (for example Eva) use your Things, follow ["Use Things with an AI assistant"](/packages/things_cli/README.md#use-things-with-an-ai-assistant) there.

CI checks every package under `packages/` with [`packages/check.sh`](/packages/check.sh): codegen (when the package has generated models), format check, `dart analyze`, and `dart test` (twice: in the zone of the machine, then with `TZ=Europe/Madrid`).

### Deployment

Deployment is automated via GitHub Actions: every push to `main` builds, tests, and deploys. The workflow needs the GitHub repository secret `FIREBASE_SERVICE_ACCOUNT` and the variable `FIREBASE_PROJECT_ID` (plus the optional variable `FIREBASE_HOSTING_SITES` for multi-site setups); see "Deploy your own instance" in the [root README](/README.md). It also passes the other [instance values](#instance-values) from repository variables. CI sets `version:` in `pubspec.yaml` at build time from the workflow run number and does not commit it back, so you never need to bump it by hand.

**Manual deployment:**
```bash
# Build
flutter build web --release --verbose --pwa-strategy none --dart-define-from-file=instance.json

# Post-process (versioned caching)
chmod +x deploy/post-process.sh && ./deploy/post-process.sh

# Optional: expand firebase.json to several hosting sites (skip this line for the project's default site)
./deploy/generate-hosting-config.sh "<comma-separated site ids>"

# Deploy
firebase deploy --only hosting --project <your-project-id>
```

See [deploy/README.md](deploy/README.md) for caching strategy details.

## Project Guidelines

### Architecture Overview

The app follows a **Model-Repository-View** pattern:

```
┌─────────────────────────────────────────────────────────────┐
│  UI Layer (Widgets)                                         │
│  ├── Pages (*_page.dart) - Full screens with ScaffoldCustom │
│  ├── Editors (*_editor.dart) - Data modification forms      │
│  ├── Selectors (*_selector.dart) - Data selection UI        │
│  └── Previews (*_preview.dart) - Compact data display       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  Data Layer                                                 │
│  ├── Models (*_fs.dart) - Data + logic (in things_core)     │
│  └── Repositories (*_repository.dart) - Firestore CRUD      │
│      ├── iRepository - Basic CRUD operations                │
│      └── iStreamedRepository - Real-time cached data        │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  Firebase Firestore                                         │
└─────────────────────────────────────────────────────────────┘
```

### Directory Structure

```
lib/
├── main.dart                 # Entry point
├── flutter_essentials/       # Extension methods and utility widgets
├── global/                   # Shared constants, utilities, Firebase config
├── l10n/                     # Localization files
├── module/                   # Feature modules
│   └── <feature>/
│       ├── data/
│       │   ├── <feature>_fs.dart         # Re-exports the core model + app-only extension
│       │   └── <feature>_repository.dart # CRUD operations
│       ├── <feature>_page.dart           # Main page
│       ├── <feature>_editor.dart         # Edit form (DataWidget)
│       ├── <feature>_selector.dart       # Selection UI
│       └── <feature>_preview.dart        # Compact display
├── router/                   # Navigation (auto_route)
└── theme/                    # Theme configuration
```

The models (`ThingFS`, `GroupFS`, `UserFS`, and their parts), the weekly schedule classes, and the pure decision methods live in the separate Dart package `packages/things_core/`. Its `lib/src/` folder holds the model files and their generated `*.mapper.dart` files. The app files `*_fs.dart` re-export them and add the code that needs Flutter, Firebase, or the repositories.

**Key modules:**
- `thing/` - Task management (core feature)
- `group/` - Project/category management (includes Need definitions)
- `need/` - Need editors and selection UI (Needs are stored within Groups)
- `hub/` - Main dashboard and session management
- `search/` - Search and filtering
- `auth/` - Authentication (Firebase Auth)
- `user/` - User preferences and settings
- `instance/` - The screen that replaces the app when the Firebase project check fails (see "Instance values")

### State Management

**Global state:** `ValueNotifier` and `ChangeNotifier` with `ValueListenableBuilder`

```dart
// Repository provides ValueNotifier for real-time updates
ValueListenableBuilder<ThingFS?>(
  valueListenable: ThingRepository().get([thingId]).first,
  builder: (context, thing, _) {
    if (thing == null) return CircularProgressIndicator();
    return Text(thing.nameFormatted);
  },
)
```

**Local state:** `StatefulWidget` for component-level state, but prefer `ValueNotifier` for finer rebuild control.

### Navigation

Uses [auto_route](https://github.com/Milad-Akarie/auto_route_library).

```dart
// Navigate to a page
AppRouter().navigate(ThingPageRoute(thingId: id, groupId: groupId));

// Pop current page
AppRouter().maybePopOnNextFrame();
```

**Adding new pages:**
1. Create `*_page.dart` using `ScaffoldCustom`
2. Add route in `lib/router/app_router.dart`
3. Run code generation
4. Navigate using `AppRouter().navigate(NewPageRoute())`

### Forms

Forms use a consistent pattern with `DataWidget.inCard`:

```dart
DataWidget.inCard(
  title: "Field Label",
  editor: TextFormFieldCustom(
    initialValue: savedValue,
    onUpdate: (text) {
      localValue = text;
      validateForm();
    },
  ),
)
```

**Validation pattern:**
- Store local edits in State variables
- Compare against saved values to detect changes
- Use `ValueNotifier<String?>` for error messages that control save button state

### Database Communication

**Streamed Repository Pattern:**

Repositories maintain an in-memory cache synchronized with Firestore via real-time streams:

```dart
// Get real-time data (returns ValueNotifier that updates automatically)
ThingRepository().get([thingId]).first

// Raw data access (use sparingly - may be stale)
ThingRepository().rawData

// CRUD operations
await ThingRepository().set(objects: {thing});
await ThingRepository().deleteHard(parentDocumentIds: [groupId], documentIds: {thingId});
```

**Public user data:** the `users/{uid}` document is private to its owner. Group member lists read `publicProfiles/{uid}`, which the app writes for the logged user. Each person keeps an allow-list in Settings ("People who can add me to groups"), stored in `users/{uid}/inviters/{email}`. The member picker shows only the people whose allow-list holds your verified email.

**Stream setup:** Occurs automatically in `LoggedUserService` after authentication.

### Localization

Uses Flutter's built-in localization with `flutter gen-l10n`:

```dart
// Get localized text
localizedText(context).someKey

// Check current language
currentLanguage(context) == 'en'
```

Add translations in `lib/l10n/app_*.arb` files.

### Theme

Follows Material 3 guidelines. Use `ThemeCustom` helper:

```dart
ThemeCustom.colorScheme(context).primary
ThemeCustom.textTheme(context).bodyLarge
```

### Code Standards

**General:**
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use explicit type annotations
- Document complex logic with comments

**Comment markers:**
- `//TODO`: Planned improvements
- `//FixMe`: Bugs (fix before PR)
- `//WaitingForUpdate`: Pending external package updates

**Performance considerations:**
- Avoid O(n²) operations in hot paths
- Use Map lookups instead of list iteration where possible
- Pre-compute values outside loops
- Use early returns when filtering reduces candidates to one
