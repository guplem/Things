

<!-- toc -->

- [The "Things" App](#the-things-app)
  * [How it works](#how-it-works)
  * [Development Philosophy](#development-philosophy)
  * [Contributing](#contributing)
    + [Software requirements](#software-requirements)
    + [Setup](#setup)
      - [How to run the project](#how-to-run-the-project)
        * [Run Commands](#run-commands)
    + [Code generation](#code-generation)
    + [Deployment](#deployment)
      - [Automatic Deployment (CD)](#automatic-deployment-cd)
      - [Deploy Commands](#deploy-commands)
    + [Workflow](#workflow)
      - [Testing](#testing)
  * [Project Guidelines](#project-guidelines)
    + [Code Architecture](#code-architecture)
      - [App Flow](#app-flow)
      - [Directory and files structure](#directory-and-files-structure)
    + [Global State Management](#global-state-management)
      - [ChangeNotifier](#changenotifier)
      - [ValueNotifier](#valuenotifier)
    + [Local State Management](#local-state-management)
      - [initState()](#initstate)
    + [Navigation](#navigation)
      - [Creation of new pages](#creation-of-new-pages)
    + [Forms](#forms)
      - [Form Structure Example in GroupPage](#form-structure-example-in-grouppage)
      - [DataWidget Pattern](#datawidget-pattern)
    + [Aesthetics / UI / Theme](#aesthetics--ui--theme)
      - [ThemeCustom](#themecustom)
    + [Localization](#localization)
    + [DataBase (Firebase) communication](#database-firebase-communication)
      - [Streamed Repository Pattern](#streamed-repository-pattern)
      - [Getting Real-Time Data in Widgets](#getting-real-time-data-in-widgets)
      - [Example of some CRUD Operations](#example-of-some-crud-operations)
      - [Repository Stream Setup](#repository-stream-setup)
    + [Standards](#standards)
      - [Code Comments](#code-comments)
    + [Packages and Dependencies](#packages-and-dependencies)
- [Tips](#tips)
  * [File nesting in Android Studio](#file-nesting-in-android-studio)

<!-- tocstop -->

# The "Things" App

**Things** is a web application that helps you manage your tasks and projects. It is designed to be simple, intuitive, and efficient, allowing you to focus on what matters most and more importantly, to avoid wasting time choosing what to do next by selecting for you *thing* that you should do at any given time.

## How it works

The app allows you to create and organize *Things* (tasks) into *Groups* (projects). You can set priorities, requirements, ... and the app will suggest what to do next based on your preferences and the context.

Whenever the user wants to know what to do next, they can start a new "Session", configuring it with a few parameters (duration, Groups preference, ...). The app will then suggest a *Thing* to work on, based on the user's preferences and the context.

Whenever the user completes a *Thing*, they can mark it as done, and the app will suggest the next *Thing* to work on.

If the user wants to change the suggested *Thing*, they can reject it and get a new suggestion. By rejecting suggestions, the user can update the Thing's data (priority, requirements...) so that the THing is not suggested again until the situation changes so that new requirements are met.

## Development Philosophy

Users who will be using this app have high expectations regarding its fluidity, simplicity, and availability. They expect the app to provide a straightforward way to achieve their goals.

Any developers who will work on this app will expect the codebase to be clear, have good documentation, follow standards, and be scalable to handle increasing features as the application grows.

By providing developers with a reliable and easy-to-use codebase, they can focus on building new features and delivering value to the users, without worrying about the underlying technical details. 


## Contributing

### Software requirements
- Flutter ^3.29.2
- Dart SDK >=3.10.0 (comes with Flutter)
- Firebase CLI (for manual deployments)

### Setup
1. Make sure you have a proper flutter installation with `flutter doctor`
2. Clone the GitHub repository
3. Install packages running `flutter pub get` from the project's directory

#### How to run the project

Different "Run Configurations" are bundled with the source code.
> If using Android Studio as the IDE, the run configurations are available in the top bar

The run configurations will change the build mode:
 - A `Debug` build/run mode allows the developer to hot reload the app and easily read the debug console messages. It is intended for development.
 - A `Release` build/run mode will perform exactly as the released version of the app. It does not allow hot reloads or easily reading console debug messages.

##### Run Commands
Run *debug*:
```bash
flutter run
```
Run *release*:
```bash
flutter run --release
```

To run the app on a specific device:
```bash
flutter run -d <device_id>
```
> To know the device_id, use the command `flutter devices`. For example, `flutter run -d chrome` will run the app in Chrome.

### Code generation
The project uses code generation for routing, localization, and data mapping. To generate all required code files:

```bash
dart run build_runner build --delete-conflicting-outputs; flutter gen-l10n
```

This command will:
1. Generate the files for dart_mappable package (model serialization)
2. Generate auto_route files for navigation
3. Generate localization files

### Deployment

#### Automatic Deployment (CD)
The deployment is handled automatically by GitHub workflows. 

The main branch (`Main`) has a deployment workflow linked to it.
The workflow configuration file can be found in `.github/workflows/`

#### Deploy Commands

1. Build the app:
```bash
flutter build web --release --verbose --pwa-strategy none
```
2. Post-process for versioned deployment (cache busting):
```bash
chmod +x deploy/post-process.sh && ./deploy/post-process.sh
```
3. Deploy to all Firebase hostings:
```bash
firebase deploy --only hosting
```

To deploy to specific sites:
 - Default site:
    ```bash
    firebase deploy
    ```
 - ThingsApp site:
    ```bash
    firebase deploy --only hosting:thingsapp
    ```
 - WhatIsNext site:
    ```bash
    firebase deploy --only hosting:whatisnext
    ```

Complete build and deploy command:
```bash
flutter clean ; flutter pub get ; flutter build web --release --verbose --pwa-strategy none ; chmod +x deploy/post-process.sh && ./deploy/post-process.sh ; firebase deploy --only hosting
```

> **Note:** The post-process script restructures the build output into versioned directories 
> (e.g., `/dist/2025.1228.0+123/`) and modifies the `<base href>` tag in `index.html` to ensure 
> users always get the latest version on refresh, while allowing active sessions to continue 
> functioning with their current version.
>
> For detailed documentation on the caching strategy, see [deploy/README.md](deploy/README.md).

### Workflow
It is recommended to commit changes using the Android Studio "commit" tool, which will highlight issues that should be fixed before committing.

#### Testing
For testing, the following credentials can be used:
 - User: test@test.com
 - Password: 123456

## Project Guidelines

### Code Architecture

The architecture separates the application into two main components: `Data` and `Widgets`.

The data contains:
 - **model**: Classes containing the data structure of features. They follow dart_mappable package guidelines for Firestore serialization. Models contain both data and operations that act on that data.
 - **repository**: Classes that interact with the database. Repositories perform CRUD operations and other database interactions. The app uses two types:
   - `iRepository`: Basic repository pattern implementation
   - `iStreamedRepository`: Extended repository that stores and maintains database data in client-side memory for complex operations

The view contains visualizations linked to data (editors, selectors, previews, etc.).

#### App Flow

`main()` → `runApp(MyApp())` → `build()`:
1. Start → `main()`
   1. Configure Firebase
   2. Run App → `runApp(MyApp())`
2. Run App
   1. Init State
      1. Setup dynamic theme (listening to updates)
      2. Detect system language
   2. Build app
      1. Setup providers
      2. **Start** app (with router variant)
         1. Router Configuration
         2. Theme Setup
         3. Localization Setup
3. AppRouter class checks the route. If none, it goes to the "HubRoute" (HubPage).
   1. Navigation uses guards like `AuthGuard` and `AccessGuard`

#### Directory and files structure
```
.
├── lib                            
.   ├── flutter_essentials         # Extension methods and widgets missing in Flutter but helpful
.   ├── global                     # Global widgets, constants, and utilities
.   │   └── firebase_options.dart  # Firebase configuration
.   ├── l10n                       # Localization/Translation related files
.   ├── module                     # Feature modules of the app
.   │   └── MODULE_NAME            # One directory per feature
.   │       ├── data               # Contains data models and repositories
.   │       │   ├── module_fs.dart         # Model with Firestore integration
.   │       │   ├── module_fs.mapper.dart  # Auto-generated by dart_mappable
.   │       │   └── module_repository.dart  # Repository for CRUD operations
.   │       ├── module_editor.dart         # Handles data modification (DataWidget)
.   │       ├── module_selector.dart       # Handles data selection (DataWidget)
.   │       ├── module_preview.dart        # Short visualization component
.   │       ├── module_page.dart           # Main page using ScaffoldCustom
.   │       └── OTHER.dart                 # Other feature-specific components
.   ├── router                     # Navigation/routing
.   ├── theme                      # Theme configuration
.   └── main.dart                  # Entry point
└── test                           # Tests
```

### Global State Management
The app uses two primary approaches for state management:

#### ChangeNotifier
For complex state objects that need to notify listeners when multiple properties change.

Widgets using a `ChangeNotifier` provider access values and rebuild when `notifyListeners()` is called.

#### ValueNotifier
For simple state where listeners only need to watch a single value.

```dart
// Example of ValueNotifier usage
final ValueNotifier<bool> loadingNotifier = ValueNotifier<bool>(false);

// In widget:
ValueListenableBuilder<bool>(
  valueListenable: loadingNotifier,
  builder: (context, isLoading, child) {
    return isLoading ? CircularProgressIndicator() : child!;
  },
  child: SomeWidget(),
)
```

### Local State Management
Use StatefulWidget for component-level state.

Store initial values from the widget's constructor in the "widget" object.
Store mutable state in the State class.

> However, consider using `ValueNotifier` or `ChangeNotifier` since they allow for more flexibility, control over which parts of the widget tree rebuild, and thus better performance.

#### initState()
Use `initState()` to initialize state, always starting with `super.initState()`.

For operations requiring BuildContext:
```dart 
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // Access context safely here
  });
}
```

### Navigation
The app uses [auto_route](https://github.com/Milad-Akarie/auto_route_library) for navigation.

#### Creation of new pages
1. Create a new page using ScaffoldCustom in a file named *feature*_page.dart
2. Add the route in `lib/router/app_router.dart` with appropriate guards
3. Generate routing code: `dart run build_runner build --delete-conflicting-outputs`
4. Navigate to the page using: `AppRouter().navigate(NewPageRoute())`

> Use `navigate` instead of `push` to allow for better navigation control on the web.

### Forms
The app uses a layered approach to forms with a combination of:
1. StatefulWidget for maintaining form state
2. Custom form fields wrapped in `DataWidget.inCard`
3. ValueNotifiers for validation and state

#### Form Structure Example in GroupPage
```dart
class _GroupPageState extends State<GroupPage> {
  // Form state variables
  String? name;
  String? description;
  Set<String>? members;

  // Form validation/state notifiers
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GroupFS?>(
      valueListenable: GroupRepository().get([widget.groupId]).first,
      builder: (context, savedGroup, _) {
        // Validation
        setForbidingSaveErrorsFor(savedGroup);

        return ScaffoldCustom.scrollable(
          // ...scaffold properties...
          bodyBuilder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: SmartPaddingCenterColumn(
                child: Column(
                  children: [
                    // Name field
                    DataWidget.inCard(
                      title: null,
                      editor: TextFormFieldCustom(
                        initialValue: savedGroup?.name,
                        onUpdate: (text) {
                          name = text;
                          setForbidingSaveErrorsFor(savedGroup);
                        },
                        label: localizedText(context).name,
                      ),
                    ),
                    // ...other fields...
                    FilledButton(
                      onPressed: canSave ? () => _save(savedGroup) : null,
                      child: Text("Save"),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    );
  }

  // Form validation
  String? setForbidingSaveErrorsFor(GroupFS? savedGroup) {
    String? error;
    // Check if there are changes
    if (!_hasModifications(savedGroup)) {
      error = "Nothing to save";
    }
    // Check model-specific validation
    error ??= _getUpdated(savedGroup!).getInvalidErrors(context);
    
    // Update notifier to control button state
    forbidingSaveErrorNotifier.value = error;
    return error;
  }

  // Save action
  Future<void> _save(GroupFS? savedGroup) async {
    savingNotifier.value = true;
    
    // Create updated model with form values
    GroupFS newGroup = savedGroup!.copyWith(
      name: name ?? savedGroup.name,
      description: description ?? savedGroup.description,
      members: members ?? savedGroup.members,
    );
    
    // Save to database
    await GroupRepository().set(objects: {newGroup});
    
    // Navigate away or reset save state
    AppRouter().maybePopOnNextFrame();
  }
}
```

#### DataWidget Pattern
The `DataWidget` pattern used in forms provides:

1. **Consistent UI**: Wrapping form fields in cards with consistent styling
2. **Validation**: Centralizing validation logic 
3. **Two-way binding**: Passing initial values down and changes back up
4. **Reusability**: Common widgets like editors, selectors, and pickers

### Aesthetics / UI / Theme
The app follows [Material 3 guidelines](https://m3.material.io/).

#### ThemeCustom
A helper class for accessing theme properties:

```dart
// Instead of:
Theme.of(context).textTheme.bodyLarge

// Use:
ThemeCustom.textTheme(context).bodyLarge

// For colors:
ThemeCustom.colorScheme(context).primary

// For spacing:
const Gap.vertical()
```

### Localization
The app uses Flutter's built-in localization system with `flutter gen-l10n`.

To use localized text:
```dart
// Always use the wrapper method:
localizedText(context).someTranslatedText

// Check current language:
currentLanguage(context) == 'en'
```

### DataBase (Firebase) communication
The app uses a repository pattern with real-time data streams to interact with Firebase Firestore:

#### Streamed Repository Pattern
The app implements a custom repository pattern with two main interfaces:
- `iRepository`: Basic CRUD operations
- `iStreamedRepository`: Extends iRepository to maintain an in-memory cache of Firestore data and provide real-time updates

#### Getting Real-Time Data in Widgets
```dart
class ThingPreview extends StatefulWidget {
  final String thingId;
  // ...existing code...
}

class _ThingPreviewState extends State<ThingPreview> {
  // Get a ValueNotifier that will update when the Thing changes in Firestore
  late final ValueListenable<ThingFS?> _thingListenable;
  
  @override
  void initState() {
    super.initState();
    // Get real-time data stream from repository
    _thingListenable = ThingRepository().get([widget.thingId]).first;
  }
  
  @override
  Widget build(BuildContext context) {
    // Use ValueListenableBuilder to rebuild when data changes
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: _thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          return const CircularProgressIndicator();
        }
        
        // Build UI with the data
        return Text(thing.nameFormatted);
      },
    );
  }
}
```

#### Example of some CRUD Operations
```dart
// Create or Update
Future<void> saveGroup(GroupFS group) async {
  await GroupRepository().set(objects: {group});
}

// Delete
Future<void> delete(String thingId, String groupId) async {
  await ThingRepository().deleteHard(
    parentDocumentIds: [groupId], 
    documentIds: {thingId}
  );
}
```

#### Repository Stream Setup
When a user logs in, the `LoggedUserService` sets up streams for all repositories:

```dart
// This happens automatically in LoggedUserService after authentication
void setupRepositoryStreams() {
  // Set up group repository with user's groups
  GroupRepository().setupStream(
    clearAndIgnoreNewStream: false,
    newStream: GroupRepository().groupsOfUser().stream(),
    afterChanges: (_, _, _) => GroupRepository().updateDependantStreams(
      clearAndIgnoreNewStream: false
    ),
  );

  // Set up need repository
  NeedRepository().setupStream(
    clearAndIgnoreNewStream: false,
    newStream: NeedRepository().fetchAll().stream(),
  );
}
```

### Standards
Follow [Dart coding standards](https://dart.dev/guides/language/effective-dart).

#### Code Comments
- `//TODO`: Future changes (not errors or new features)
- `//FixMe`: Bugs in the code (fix before PRs)
- `//WaitingForUpdate`: Code to change once an external package is updated

### Packages and Dependencies
All packages are listed in `pubspec.yaml` with comments explaining their purpose.

# Tips
## File nesting in Android Studio
To make the file structure more readable, you can use the following settings in Android Studio:
1. In the "Project" view, click on the gear icon in the top right corner.
2. Select "File Nesting...".
3. Add the following nesting rules:

| Parent File Suffix | Child File Suffix                                      |
|--------------------|-------------------------------------------------------|
| .dart              | .dart.js; .dart.js.deps; .dart.js.map; .dart.js.tar.gz; .freezed.dart; .g.dart; .module |

> This will group related files together (generated files, etc.) and make the project structure cleaner.