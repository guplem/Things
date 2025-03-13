

<!-- toc -->

- [Main "Things" App](#main-things-app)
  * [Contributing](#contributing)
    + [Software requirements](#software-requirements)
    + [Setup](#setup)
      - [How to run the project](#how-to-run-the-project)
        * [Run Commands](#run-commands)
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
    + [Update of Data](#update-of-data)
    + [Navigation](#navigation)
      - [Creation of new screens](#creation-of-new-screens)
    + [Forms](#forms)
    + [Aesthetics / UI / Theme](#aesthetics--ui--theme)
      - [ThemeCustom](#themecustom)
    + [Web SEO](#web-seo)
    + [Localization](#localization)
    + [DataBase (Firebase) communication](#database-firebase-communication)
    + [Standards](#standards)
      - [Code Comments](#code-comments)
    + [Packages and Dependencies](#packages-and-dependencies)
    + [IDE Extensions and Configurations](#ide-extensions-and-configurations)
      - [Android Studio](#android-studio)
        * [IDE Settings](#ide-settings)
        * [Plugins](#plugins)
        * [Keymap](#keymap)
        * [Bug Resolution: JAVA_HOME is set to an invalid directory](#bug-resolution-java_home-is-set-to-an-invalid-directory)

<!-- tocstop -->

# Main "Things" App

Users who will be using this app have high expectations regarding its fluidity, simplicity, and availability. They expect the app to provide a straightforward way achieving their goals.

Any developers who will work on this app will expect the codebase to be clear, have good documentation, follow standards, … They also expect the app code to be scalable and capable of handling increasing amounts of features as the application grows.

By providing developers with a reliable and easy-to-use codebase, they can focus on building new features and delivering value to the users, without worrying about the underlying technical details. 


## Contributing

### Software requirements
- Flutter ^3.7.0
- Android Studio *(Flutter relies on a full installation of Android Studio to supply its Android platform dependencies)*

### Setup
1. Make sure you have a proper flutter installation with `flutter doctor`
1. Clone the GitHub repository
1. Install packages running `flutter pub get` from the project's directory

#### How to run the project

Different "Run Configurations" are bundled with the source code
> If using Android Studio as the IDE, the run configurations are available in the top bar

The run configurations will change the build mode.
 - A `Debug` build/run mode allows the developer to hot reload the app and easily read the debuc console mesasges. It is intended for development.
 - A `Release` build/run mode will perform exactly as the released version fo the app. It does not allow hot reloads neither easily reading the console debug messages.

##### Run Commands
Run *debug*
```bash
flutter run
```
Run *release*
```bash
flutter run --release
```

In case the app is desred to be ran in a specific device, the following command can be used:
```bash
flutter run -d <device_id>
```
> To know the device_id, the command `flutter devices` can be used. Then running the command `flutter run -d chrome` will run the app in the chrome device.

### Code generation
The project uses code generation to create the necessary files for the app to work such as the localization files, the routing files, the mappers, ...
To fully generate the code, the following command should be used:
```bash
dart run build_runner build --delete-conflicting-outputs; flutter gen-l10n
```

### Deployment

#### Automatic Deployment (CD)
The deployment is handled automatically by GitHub workflows. 

The main branch (`Main`) has a deployment workflow linked to it.
The file can be found in `\.github\workflows`

#### Deploy Commands

1. Build the app
```bash
flutter build web --release --verbose --web-renderer canvaskit
```
2. Deploy to all hostings
```bash
firebase deploy --only hosting
```

> Other hostings can be setup by following the instructions [here](https://firebase.google.com/docs/cli/targets#set-up-deploy-target-hosting)

To deploy to a specific site you can use: 
 - Default site
    ```bash
    firebase deploy
    ```
 - Default site (selecting hosting target)
    ```bash
    firebase target:apply hosting default things-7529c
    ```
 - ThingsApp site
    ```bash
    firebase deploy --only hosting:thingsapp
    ```
 - WhatIsNext site
    ```bash
    firebase deploy --only hosting:whatisnext
    ```

Alternatives: 
> To build and deploy to all hostings the following command can be used:
  ```bash
  flutter build web --release --verbose --web-renderer canvaskit; firebase deploy --only hosting
  ```

> The complete recommended suite of commands to build and deploy to all hostings are the following:
  ```bash
  flutter clean ; flutter pub get ; flutter build web --release --verbose --web-renderer canvaskit ; firebase deploy --only hosting
  ```

### Workflow
It is recommended to commit the changes using the Android Studio "commit" tool. It will highlight issues that should be fixed before committing.

#### Testing
For testing, the following credentials can be used:
 - User: test@test.com
 - Password: 123456

## Project Guidelines

### Code Architecture

The architecture separates the application into two main components: `Models` and `Views` (Widgets).

- The Model represents the data and business logic of the application
- The View represents the user interface (UI) of the application

> The architecture is inspired by MVP (Model-View-Presenter) and MVVM (Model-View-ViewModel), but it is not a strict implementation of them since the Presenter/ViewModel are ignored and the View communicates directly with the Model.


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
         4. Setup localization
         5. Etc.
3. AppRouter class checks the route. If none, it goes to the "HubRoute" (HubScreen).
   1. Navigation uses guards like `AuthGuard` and `AccessGuard`

#### Directory and files structure
```
.
├── lib                             # Contains all programmed files
.   ├── custom_widgets              # Contains the customized widgets used in the app that are not directly related to any particular feature (buttons, text fields, scaffold, gaps, shimmer, text, …)
.   ├── features                    # Contains all the features of the app, the actual widgets, models, ...
.   │   └── ANY_FEATURE             # Contains all the files related to a specific feature
.   │       ├── model               # Contains the model of the feature (alongside the automatically-generated dart_mappable files)
.   │       │   ├── feature_fs.dart          # The model of the feature (it includes logic and communicates to FireStore). It should follow the dart_mappable package guidelines.
.   │       │   └── feature_fs.mapper.dart   # Automatically generated by the dart_mappable package. It should not be modified.
.   │       ├── feature_editor.dart          # Handles the modification of a specific data. It inherits DataWidget. The concept is very similar to a "Text Field" 
.   │       ├── feature_selector.dart        # Handles the selection of a specific data. It inherits DataWidget. The concept is very similar to a "Drop Down"
.   │       ├── feature_preview.dart         # Shows a short visualization of a concept. Should usually be a stateless widget.
.   │       ├── feature_screen.dart          # Main screen of a feature. It uses ScaffoldCustom.
.   │       ├── feature_creation.dart        # Allows the creation of a new element of a feature. It usually provides an openInDialog method so the creation can be done without leaving the current screen.
.   │       ├── feature_list.dart            # Shows a list of elements of a feature.
.   │       └── OTHER.dart                   # Other files needed to have a fully working feature. They might be other widgets, such as panels, other types of previews, additional screens... 
.   ├── flutter_essentials          # Extension, methods and widgets that are found missing in the Flutter framework but they are helpful.
.   ├── l10n                        # Localization/Translation related files
.   ├── router                      # Navigation/routing file (app_router.dart) and auto-generated file (app_router.gr.dart).
.   ├── theme                       # Hosts the ThemeCustom class that defines the aesthetics of the app and the DynamicTheme class that handles the real-time updates of the theme. And also some material 3 demos to showcase widgets.
.   ├── sandbox                     # Contains files meant to do testing and experiments during development. They are not used in the app.
.   ├── firebase_options.dart       # Contains the Firebase configuration.
.   ├── constants.dart              # Constant values that require to be used in multiple occasions.
.   ├── main.dart                   # The entry/starting point of execution for the app. Integrates the routing, global providers, enables the web SeoController, MaterialApp, localization, theme, …
.   └── prioritization_algorithm.dart        # Contains all the logic of the prioritization algorithm of Things.
└── test                            # Contains all the tests of the app
```

### Global State Management
The app uses the [provider package](https://pub.dev/packages/provider) for state management.

#### ChangeNotifier
Providers that cast updates whenever `notifyListeners()` is called. 

The widgets using a `ChangeNotifier` provider can access any of the values in it and will be rebuilt (if listening) if `notifyListeners()` is called within the provider.

More documentation and examples can be found [here](https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple).

#### ValueNotifier
Instead of listening to a full class, the listeners only listen to a variable of type "ValueNotifier".

You can check out [here](https://www.youtube.com/watch?v=Jx7JzP3-KYE) an example with [code](https://github.com/ScottS2017/valuenotifier_simplified). 

### Local State Management
Use StatefulWidget widgets.

Store initial values used by the widget's constructor in the "widget" itself.

Anything that updates with the state must be stored within the State of the widget.

#### initState()
Use `initState` override to initialize the state (fetching data from the widget, …). 

Implementations of this method should start with a call to the inherited method, as in `super.initState()`.

If there is anything that requires of BuildContext to complete, use:
```dart 
WidgetsBinding.instance.addPostFrameCallback((_) => … )
```

### Update of Data

### Navigation
The navigation of the app is managed using the [auto_route library/package](https://github.com/Milad-Akarie/auto_route_library). It generates the required code to have a straightforward and consistent cross-platform navigation.

#### Creation of new screens
1. *Recommended:* Start by copy-pasting an existing screen and use it as a template. If you don't copy-paste the screen template, ensure the following:
    - The screen is using the ScaffoldCustom, not the default Scaffold.
    - The screen should be in a file named *feature*_screen.dart.
2. Add the route information in the `lib/router/app_router.dart` following the same pattern and using the appropriate guards.
3. Generate the routing code. [To generate the code](https://github.com/Milad-Akarie/auto_route_library#now-simply-run-the-generator), you should run the following command: `flutter packages pub run build_runner build --delete-conflicting-outputs`. 
4. Create a way to access the new screen. Probably by using some code like: `context.router.push(const NewScreenRoute())`.

### Forms
Forms are handled by widgets that inherit DataWidget (like Editors and Selectors).

The widget containing the form should be stateful. The initial values should be provided in a `const` constructor.

Any values that should be updated should be stored in the widget's state.
To propagate the data change, the onUpdate method should be called within the setState alongside the update of the state's variable. 

> If traditional forms (with default text fields, ...) are needed Use the [default form logic included in flutter](https://docs.flutter.dev/cookbook/forms).

### Aesthetics / UI / Theme
The standard [guidelines for Material 3](https://m3.material.io/) are mostly used.

Demos of components, typography, colors, ... can be found in the `lib/theme/m3_demo` folder.

#### ThemeCustom
A wrapper and helper class to fetch anything related to the theme of the app. It defines spacing, colors, typography, border radius…

This should be used instead of the default theme in flutter. **Do NOT use `Theme.of(context)`**. Instead, use `ThemeCustom.of(context)`. 
It provides access to the *text theme* with `ThemeCustom.textTheme(context)` and *color scheme* with `ThemeCustom.colorScheme(context)` among others.

> To update the color while the app is running use the `DynamicTheme` class.

### Web SEO
Flutter has a hard time creating webpages that can actually perform decently in search engines such as Google.

To mitigate this issue, creating a machine-readable HTML for the search engines and meta documentation, the package [seo](https://pub.dev/packages/seo) can be used.

> This is not currently in use

### Localization
The app uses the [default/advised way of localizing in Flutter](https://docs.flutter.dev/development/accessibility-and-localization/internationalization). 

The localized texts are found inside the folder lib/l10n within the files named app_LANG.

To be able to use localized texts, the command `flutter gen-l10n` must be used.

After generating the localization code, a file named `missingTranslations.json` will be generated, highlighting all the missing translations. 

The configuration of l10n can be found in the file `l10n.yaml`. *Because this file exists, the options in the command to generate the code will be ignored in favor of the configuration set in the file.*  

> In case an error related to "*URI does not exist*":
> * [Restart IDE or Dart Analysis Server](https://stackoverflow.com/a/67125026/7927429)
> * [Clean the cache and get the packages again](https://stackoverflow.com/a/71101161/7927429)

To use the localizations, you should always use the method localizedText in the wrapper file. That same file also provides easy access to the current language with the method currentLanguage and to the country of the language with the method currentCountryOfLanguage.

### DataBase (Firebase) communication
The communication with the Firestore database in Firebase services is done using the [cloud_firestore package](https://pub.dev/packages/cloud_firestore).
The communication with the Firebase Authentication is done using the [firebase_auth package](https://pub.dev/packages/firebase_auth).

All the communication with the database should be done using a the model's class.

### Standards
Use the default [dart coding standards and best practices](https://dart.dev/guides/language/effective-dart) whenever possible.

Follow the Dart Analysis recommendations. They have been personalized in the `analysis_options.yaml` file.

#### Code Comments
- `//TODO`: To inform of something that should change in the future, but it is not an error nor a new feature (new features should be proposed and tracked in the backlog). Example: "Call the actual API endpoint once it is deployed".
- `//Localize`: To mark a text that should be localized. It is normal that, while developing, localization might be done after all the functionality is implemented. So, to avoid forgetting pieces of code that needs to be localized, this comment tag should be used. **They should be all fixed before creating a pull request**.
- `//FixMe`: Marks bugs in the code. **They should be all fixed before creating a pull request**. Example: "The upper limit of the counter does not work"
- `//WaitingForUpdate`: To keep track of what pieces of code should change once an external package/framework is updated. Usually, a link to track the progress of the update should be provided. An example could be: "Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401"

### Packages and Dependencies
The packages used in the app appear in `pubspec.yaml` file in the root of the project.

They *all should have a comment justifying their use* to try to ensure a minimal consistency.

Before adding a new package, first check if there is any package already in use that can do the same work. If a new package is desired to be added happens to allow all the functionality of another package already in use, it might be wise to evaluate if a migration from the old to the new package is viable.

### IDE Extensions and Configurations
#### Android Studio
##### IDE Settings
The recommended configuration to work with the same settings as the teammates can be found in [this repository](https://github.com/Tunzaa/AndroidStudioSettings).

In order to use the settings from the repository:
  1. Create a [GitHub token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/creating-a-personal-access-token) [here](https://github.com/settings/tokens). The token should have permissions to `write:packages` and `read:packages`.
  2. In Android Studio: `File` > `Manage IDE Settings` > `Settings Repository`
  3. Add `https://github.com/Tunzaa/AndroidStudioSettings.git` as the `UpstreamURL` // TODO: Replace Tunzaa repo
  4. Add the *token key*.
  5. To apply/update the settings in Android Studio, go to `File` > `Manage IDE Settings` > `Sync with Settings Repository` > `Overwrite Local (or Merge)`

##### Plugins
- [Dart](https://plugins.jetbrains.com/plugin/6351-dart): Support for Dart language.
- [Flutter](https://plugins.jetbrains.com/plugin/9212-flutter): Support for developing Flutter applications.
- [Flutter Intl](https://plugins.jetbrains.com/plugin/index?xmlId=com.localizely.flutter-intl): For getting some help with localizations
- [GitHub Copilot](https://plugins.jetbrains.com/plugin/17718-github-copilot): A good coding companion to make your life easier. (recommended)

##### Keymap
ReSharper (recommended)

##### Bug Resolution: JAVA_HOME is set to an invalid directory
After updating to Android Studio 2022.1 [an issue related to the JDK](https://issuetracker.google.com/issues/265713286) might arise. [The solution](https://stackoverflow.com/questions/69448462/the-supplied-javahome-seems-to-be-invalid-i-cannot-find-the-java-executable-tr/75108953#75108953) is to run the following commands (in windows):
```bash
cd C:\Program Files\Android\Android Studio
```
```bash
mklink /D "jre" "jbr"
```
Also, it might be necessary to update the `JAVA_HOME` system variable from `C:\Program Files\Android\Android Studio\jre` to `C:\Program Files\Android\Android Studio\jbr`

Resolving this issue might generate new issues related to updating Android Studio. To fix them, [this](https://stackoverflow.com/a/50187359/7927429) has worked on the past.