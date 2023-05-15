
<!-- toc -->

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

#### Executing the project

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
### Deployment

#### Automatic Deployment (CD)
The deployment is handled automatically by GitHub workflows. 

The main branc (```Main```) has a deployment workflow linked to it.
The file can be found in ```\.github\workflows```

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

> The complete recomended suite of commands to build and deploy to all hostings the following are the following:
  ```bash
  flutter clean ; flutter pub get ; flutter build web --release --verbose --web-renderer canvaskit ; firebase deploy --only hosting
  ```

### Workflow
It is recommended to commit the changes using the Android Studio “commit” tool. It will highlight issues that should be fixed before committing.

#### Testing
For testing, the following credentials can be used:
 - User: test@test.com
 - Password: 123456

## Project Guidelines

// TODO: --- Everything from here on must be re-written ---

### Code Architecture

The architecture separates the application into two main components: `Models` and `Views` (Widgets).

- The Model represents the data and business logic of the application
- The View represents the user interface (UI) of the application

> The architecture is inspired in MVP (Model-View-Presenter) and MVVM (Model-View-ViewModel), but it is not a strict implementation of them since the Presenter/ViewModel are ignored and the View communicates directly with the Model.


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
3. AppRouter class checks the route. If none, it goes to the “HubRoute” (HubScreen).
   1. Navigation uses guards like `AuthGuard` and `AccessGuard`

#### Directory and files structure
// TODO: Fully explain the app flow, route guards, ... (the explainied things are not correct)
```
.
├── lib                             # Contains all programmed files
.   ├── custom_widgets              # Contains the customized widgets used in the app that are not directly related to any particular feature (buttons, text fields, scaffold, gaps, shimmer, text, …)
.   ├── features                    # Contains all the features of the app, the actual widgets, models, ...
.   │   └── ANY_FEATURE             # Contains all the files related to a specific feature
.   │       ├── model               # Contains the model of the feature (alongside the automatically-generated freezed files)
.   │       │   ├── feature_fs.dart          # The model of the feature (it includes logic and comunicates to FireStore). It should follow the freezed package guidelines.
.   │       │   ├── feature_fs.freezed.dart  # Automatically generated by the freezed package. It should not be modified.
.   │       │   └── feature_fs.g.dart        # Automatically generated by the freezed package. It should not be modified.
.   │       ├── feature_editor.dart          # Handles the modification of a specific data. It inherits DataWidget. The concept is very similar to a "Text Field" 
.   │       ├── feature_selector.dart        # Handles the selection of a specific data. It inherits DataWidget. The concept is very similar to a "Drop Down"
.   │       ├── feature_preview.dart         # Shows a short visualization of a concept.
.   │       ├── feature_screen.dart          # Main screen of a feature. It uses ScaffoldCustom.
.   │       ├── feature_creation.dart        # Allows the creation of a new element of a feature. It usually provides an openInDialog method so the creation can be done without leaving the current screen.
.   │       ├── feature_list.dart            # Shows a list of elements of a feature.
.   │       └── OTHER.dart                   # Other files needed to have a fully working feature. They might be other widgets, such as panels, other types of previews, additional screens... 
.   ├── flutter_essentials          # Extension, methods and widgets that are found missing in the Flutter framework but they are helpful.
.   ├── l10n                        # Localization/Translation related files
.   ├── router                      # Navigation/routing file (app_router.dart) and auto-generated file (app_router.gr.dart).
.   ├── theme                       # Hosts the ThemeCustom class that defines the aesthetics of the app and the DynamicTheme class that handles the real-time updates of the theme. And also some material 3 demos to showcase widgets.
.   ├── sandbox                     # Contains files meant to do testing and experiments during development. They are not used in the app.
.   ├── theme                       # Helper class to create API requests.
.   ├── firebase_options.dart       # Contains the Firebase configuration.
.   ├── constants.dart              # Constant values that require to be used in multiple occasions.
.   ├── main.dart                   # The entry/starting point of execution for the app. Integrates the routing, global providers, enables the web SeoController, MaterialApp, localization, theme, …
.   └── prioritization_algorithm.dart        # Contains all the logic of the prioritization algorithm of Things.
└── test                            # Contains all the tests of the app
```

### Global State Management
It uses the [provider package](https://pub.dev/packages/provider).

#### ChangeNotifier
Providers that cast updates whenever `notifyListeners()` is called. 

The widgets using a `ChangeNotifier` provider can access any of the values ini it and will be rebuilt (if listening) if `notifyListeners()` is called within the provider.

More documentation and examples can be found [here](https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple).

#### ValueNotifier
Instead of listening to a full class, the listeners only listen to a variable of type “ValueNotifier”.

You can check out [here](https://www.youtube.com/watch?v=Jx7JzP3-KYE) an example with [code](https://github.com/ScottS2017/valuenotifier_simplified). 

### Local State Management
Use StatefulWidget widgets.

Store initial values used by the widget’s constructor in the “widget” itself.

Anything that updates with the state must be stored within the State of the widget.

#### initState()
Use `initState` override to initialize the state (fetching data from the widget, …). 

Implementations of this method should start with a call to the inherited method, as in `super.initState()`.

If there is anything that requires of BuildContext to complete, use:
```dart 
WidgetsBinding.instance.addPostFrameCallback((_) => … )
```

### Local Storage
It is managed using the `LocalStorageManager` class *that uses the [SharedPreferences package](https://pub.dev/packages/shared_preferences/example)*.

#### Loading Data on Startup
The data is loaded on startup by the `ConfigurationHandler` widget.

If there is any data that is wanted to be persistent in a state/store between app runs: 
  1. Save the data to the local storage
  1. Modify the method `loadConfigurationFromLocalStorage` in the `ConfigurationHandler` class to fetch that data and save it to the appropriate provider.

### Navigation
The navigation of the app is managed using the [auto_route library/package](https://github.com/Milad-Akarie/auto_route_library). It generates the required code to have a straightforward and consistent cross-platform navigation.

#### Creation of new screens
1. *Recommended:* Start by copy-pasting the `lib/z-demos_and_templates/feature_template/screen.dart` and use it as a template. If you don’t copy-paste the screen template, ensure the following:
    - The screen is using the ScaffoldCustom, not the default Scaffold.
    - The screen should be in a file named screen.dart.
1. Add the  route information in the `lib/router/app_router.dart` following the same pattern (Adding an AutoRoute with the appropriate name, linking it to the new page and using a newly created route constant as the path).
1. Generate the routing code. [To generate the code](https://github.com/Milad-Akarie/auto_route_library#now-simply-run-the-generator), you should run the following command: `flutter packages pub run build_runner build --delete-conflicting-outputs`. 
1. Create a way to access the new screen. Probably by using some code like: `AutoRouter.of(context).push(const NewScreenRoute())`.
An example of the process can be found in a commit [here](https://github.com/Tunzaa/MarketplaceApp/commit/94475eed6f5e8efd7a3dcd50162308f3f131bad1). *Note that the auto-generated code is not part of that commit.*

### Forms
Use the [default form logic included in flutter](https://docs.flutter.dev/cookbook/forms).

You can see an example of a form in the `AuthenticationScreen` that uses the `LoginForm` and the `RegisterForm`

### Aesthetics / UI / Theme
The standard [guidelines for Material 3](https://m3.material.io/) are used.

Demos of components can be found in the `lib/theme` folder.

#### ThemeCustom
A wrapper and helper class for anything related to the theme of the app. It defines spacing, colors, typography, border radius…

This should be used instead of the default theme in flutter. **Do NOT use `Theme.of(context)`**. Instead, use `ThemeCustom.of(context)`. 
It provides access to the *text theme* with `ThemeCustom.textTheme(context)` and *color scheme* with `ThemeCustom.colorScheme(context)` among others.

### Web SEO
Flutter has a hard time creating webpages that can actually perform decently in search engines such as Google.

To mitigate this issue, creating a machine-readable HTML for the search engines and meta documentation, the package [seo](https://pub.dev/packages/seo) is used.

### Localization
The app uses the [default/advised way of localizing in Flutter](https://docs.flutter.dev/development/accessibility-and-localization/internationalization). 

The localized texts are found inside the folder lib/l10n within the files named app_LANG.

To be able to use localized texts, the command `flutter gen-l10n` must be used.

After generating the localization code, a file named `missingTranslations.json` will be generated, highlighting all the missing translations. 

The configuration of l10n can be found in the file `l10n.yaml`. *Because this file exists, the options in the command to generate the code will be ignored in favor of the configuration set in the file.*  

> In case an error related to “*URI does not exist*”:
> * [Restart IDE or Dart Analysis Server](https://stackoverflow.com/a/67125026/7927429)
> * [Clean the cache and get the packages again](https://stackoverflow.com/a/71101161/7927429)

To use the localizations, you should always use the method localizedText in the wrapper file. That same file also provides easy access to the current language with the method currentLanguage and to the country of the language with the method currentCountryOfLanguage.

### API usage
The communication with the API is done using the [UNO package](https://pub.dev/packages/uno). 

Each feature should have an `api.dart` file within its folder containing all API calls related to that feature. All the methods in those files/classes should be direct calls to the API and should return a “uno” Response or the simplest dart object related to the request (like Product, Order, …).

All calls to the API should use the `TunzaaAPI` class, it handles the authentication (header) token and makes it straightforward to select the API version and dynamically selects the endpoint depending on the run/build configuration.

To select a specific API endpoint (dev, test or prod) the run option can be selected in Android Studio or the following arguments can be used while running or building the app:
  - DEV: `--dart-define=API_ENDPOINT=dev`
  - TEST: `--dart-define=API_ENDPOINT=test`
  - PROD: `--dart-define=API_ENDPOINT=prod`

If no endpoint is selected, the default one for the “development” version of the app is DEV, while for the “release” version of the app is PROD.

### Standards
Use the default [dart codding standards and best practices](https://dart.dev/guides/language/effective-dart) whenever prossible.

#### Code Comments
- `//TODO`: To inform of something that should change in the future, but it is not an error nor a new feature (new features should be proposed and tracked in the backlog). Example: “Call the actual API endpoint once it is deployed”.
- `//Localize`: To mark a text that should be localized. It is normal that, while developing, localization might be done after all the functionality is implemented. So, to avoid forgetting pieces of code that needs to be localized, this comment tag should be used. **They should be all fixed before creating a pull request**.
- `//FixMe`: Marks bugs in the code. **They should be all fixed before creating a pull request**. Example: “The upper limit of the counter does not work”
- `//WaitingForUpdate`: To keep track of what pieces of code should change once an external package/framework is updated. Usually, a link to track the progress of the update should be provided. An example could be: “Once this issue is completed, delete this class. https://github.com/flutter/flutter/issues/119401”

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
  1. In Android Studio: `File` > `Manage IDE Settings` > `Settings Repository`
  1. Add `https://github.com/Tunzaa/AndroidStudioSettings.git` as the `UpstreamURL`
  1. Add the *token key*.
  1. To apply/update the settings in Android Studio, go to `File` > `Manage IDE Settings` > `Sync with Settings Repository` > `Overwrite Local (or Merge)`

##### Plugins
- [Dart](https://plugins.jetbrains.com/plugin/6351-dart): Support for Dart language.
- [Flutter](https://plugins.jetbrains.com/plugin/9212-flutter): Support for developing Flutter applications.
- [Flutter](https://plugins.jetbrains.com/plugin/index?xmlId=com.localizely.flutter-intl) Intl: For getting some help with localizations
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

## Custom Widgets
They are widgets created to improve those available by default in flutter or in other packages.

### Text `ShimmerEffect`
Wrapper around the default Text widget to integrate SEO for the web.
It has an alternative constructor `TextCustom.linK` that should be used for buttons that link to new pages or sites.

### Slider Thumb `CustomSliderThumbRect`
A custom shape for the thumb of the sliders to display the amount on top of them while the user slides. Used in the sliders of the installments screen.

### Shimmer `ShimmerEffect`
A shimmer effect that is applied to the widget that wraps. This effect will be only applied to the opaque zones of the widget (considering the opacity percentage, so less opaque areas will have a lesser opaque shimmer effect).
If the shimmer effect is desired to ignore the opacity of the child (like while trying to shimmer a TextCustom wiget), the constructor `ShimmerEffect.filledChild` should be used.
It is possible to need multiple lines of a shimmer effect to represent a long text loading. This can be easily achieved with the constructor `ShimmerEffect.lines`. 

### Scaffold `ScaffoldCustom`
A custom scaffold meant to handle all typical needs of a page/screen. All screens should be wrapped in one.
Integrates the option to enable/disable the default horizontal padding, big margins for horizontal screens, automatic scroll, floating action button, a popup warning the user if leaving without saving, … 

### Loading Spinner Indicator: `LoadingSpinnerIndicator` and `LoadingSpinnerIndicatorFullscreen`
A normalized way of  displaying a Loading Spinner indicator.
If the loading spinner indicator is intended to go inside a button, a parameter named small in the constructor can be used.
If the loading indicator is the only thing in the page, so it should be full screen, an alternative widget `LoadingSpinnerIndicatorFullscreen` can be used.

### Image Network `ImageNetworkCustom`
A simple way of catching images at the same time of integrating SEO data and introducing a shimmer effect while loading.

### Gap `Gap`
A standard way of creating vertical and horizontal gaps (usually in columns and rows) to separate widgets.
If the intended separation goes before creating a new section (like in a column you have first top products and then recommended products), the gap between those sections should use the constructor `Gap.verticalNewSection`. 

### Clickable Surface `ClickableSurface`
A simple way of creating a surface that can be clicked. It displays the “clickable” mouse while hovering over it (if using a device that supports a mouse).

### Center Column Dynamic Padding `CenterColumnDynamicPadding`
A simple way of creating the big horizontal margins for horizontal screens.
It should rarely be used since it is used by the `ScaffoldCustom`.

### Forms
A set of widgets meant to make it easier and consistent to create forms (or simply fields).
#### Text form field `TextFormFieldCustom`
A basic text field used to enter a String. Almost all string-based fields (such as the phone, currency, … form fields use it)
#### Phone form field `PhoneFormFieldCustom`
#### Password form field `PasswordFormFieldCustom`
#### Email form field `EmailFormFieldCustom`
#### Dropdown form field `DropdownFormFieldCustom`
#### Currency form field `CurrencyFormFieldCustom`
#### Country form field `CountryPickerFieldCustom`
#### Checkbox form field `CheckboxFormFieldCustom`

### Cards
Widgets to imitate material 3 cards that are not yet supported by Flutter. Probably all of them should be removed or simplified at some point.
#### Card `CardCustom`
The default Card, but with an `onTap` parameter and a consistent inner padding. It is used by all the other cards (elevated, filled and outlined).
#### Elevated Card `ElevatedCard`
#### Filled Card `FilledCard`
#### Outlined Card `OutlinedCard`

### Buttons
Widgets to imitate material 3 buttons that are not yet supported by Flutter. Probably all of them should be removed at some point.
#### Icon Button Filled `IconButtonFilled`
#### Icon Button Filled Tonal `IconButtonFilledTonal`
