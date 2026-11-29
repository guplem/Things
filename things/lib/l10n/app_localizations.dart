import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('es')];

  /// The conventional newborn programmer greeting
  ///
  /// In en, this message translates to:
  /// **'Hello World!'**
  String get helloWorld;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Things - Time manager'**
  String get appName;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading {name}...'**
  String loading(Object name);

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Things!'**
  String get welcome;

  /// No description provided for @signInRequest.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue.'**
  String get signInRequest;

  /// No description provided for @registerRequest.
  ///
  /// In en, this message translates to:
  /// **'Please create an account to continue'**
  String get registerRequest;

  /// No description provided for @bySigningInYouAgreeToOur.
  ///
  /// In en, this message translates to:
  /// **'By signing in, you agree to our'**
  String get bySigningInYouAgreeToOur;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms and conditions'**
  String get termsAndConditions;

  /// No description provided for @personalInstanceNotice.
  ///
  /// In en, this message translates to:
  /// **'This is a personal instance, with no guarantees. Its administrators can read the data that you store here, and that data can be lost at any time.'**
  String get personalInstanceNotice;

  /// No description provided for @runYourOwnInstance.
  ///
  /// In en, this message translates to:
  /// **'Run your own instance'**
  String get runYourOwnInstance;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{s} other{s}}'**
  String secondsShort(num count);

  /// No description provided for @minuteShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{min} other{mins}}'**
  String minuteShort(num count);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{hr} other{hrs}}'**
  String hoursShort(num count);

  /// No description provided for @requiredThings.
  ///
  /// In en, this message translates to:
  /// **'Required Things'**
  String get requiredThings;

  /// No description provided for @dependantThings.
  ///
  /// In en, this message translates to:
  /// **'Dependant Things'**
  String get dependantThings;

  /// No description provided for @addRequirement.
  ///
  /// In en, this message translates to:
  /// **'Add a requirement for this Thing'**
  String get addRequirement;

  /// No description provided for @setAsDependency.
  ///
  /// In en, this message translates to:
  /// **'Set this Things as a dependency for another Thing'**
  String get setAsDependency;

  /// No description provided for @thingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Thing {thingId} not found'**
  String thingNotFound(Object thingId);

  /// No description provided for @missingDependencyExplanation.
  ///
  /// In en, this message translates to:
  /// **'This dependency has been deleted or you no longer have access to it. Consider removing it to keep your dependencies up to date.'**
  String get missingDependencyExplanation;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveTheFem.
  ///
  /// In en, this message translates to:
  /// **'Save the {name}'**
  String saveTheFem(Object name);

  /// No description provided for @saveTheMasc.
  ///
  /// In en, this message translates to:
  /// **'Save the {name}'**
  String saveTheMasc(Object name);

  /// No description provided for @saveSomething.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String saveSomething(Object name);

  /// No description provided for @selectTheFem.
  ///
  /// In en, this message translates to:
  /// **'Select the {name}'**
  String selectTheFem(Object name);

  /// No description provided for @selectTheMasc.
  ///
  /// In en, this message translates to:
  /// **'Select the {name}'**
  String selectTheMasc(Object name);

  /// No description provided for @selectAFem.
  ///
  /// In en, this message translates to:
  /// **'Select a {name}'**
  String selectAFem(Object name);

  /// No description provided for @selectAMasc.
  ///
  /// In en, this message translates to:
  /// **'Select a {name}'**
  String selectAMasc(Object name);

  /// No description provided for @selectSomething.
  ///
  /// In en, this message translates to:
  /// **'Select {name}'**
  String selectSomething(Object name);

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Group} other{Groups}}'**
  String group(num count);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @createNewFem.
  ///
  /// In en, this message translates to:
  /// **'Create a new {name}'**
  String createNewFem(Object name);

  /// No description provided for @createNewMasc.
  ///
  /// In en, this message translates to:
  /// **'Create a new {name}'**
  String createNewMasc(Object name);

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @groupSelection.
  ///
  /// In en, this message translates to:
  /// **'Group selection'**
  String get groupSelection;

  /// No description provided for @switchGroup.
  ///
  /// In en, this message translates to:
  /// **'Switch group'**
  String get switchGroup;

  /// No description provided for @somethingWentWrongWith.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with {explanation}'**
  String somethingWentWrongWith(Object explanation);

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @member.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Member} other{Members}}'**
  String member(num count);

  /// No description provided for @noSomethingExist.
  ///
  /// In en, this message translates to:
  /// **'No {name} exists'**
  String noSomethingExist(Object name);

  /// No description provided for @noSomethingHaveBeenCreated.
  ///
  /// In en, this message translates to:
  /// **'No {name} have been created'**
  String noSomethingHaveBeenCreated(Object name);

  /// No description provided for @withoutName.
  ///
  /// In en, this message translates to:
  /// **'Without name'**
  String get withoutName;

  /// No description provided for @withoutDescription.
  ///
  /// In en, this message translates to:
  /// **'Without description'**
  String get withoutDescription;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @nor.
  ///
  /// In en, this message translates to:
  /// **'nor'**
  String get nor;

  /// No description provided for @thing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Thing} other{Things}}'**
  String thing(num count);

  /// No description provided for @addSomethingToTheGroup.
  ///
  /// In en, this message translates to:
  /// **'Add {something} to the group {groupName}'**
  String addSomethingToTheGroup(Object groupName, Object something);

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{User} other{Users}}'**
  String user(num count);

  /// No description provided for @removalOfUserFromAGroupConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {userName} from the group {groupName}?'**
  String removalOfUserFromAGroupConfirmation(Object groupName, Object userName);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get active;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @getARandomMasc.
  ///
  /// In en, this message translates to:
  /// **'Get a random {name}'**
  String getARandomMasc(Object name);

  /// No description provided for @getARandomFem.
  ///
  /// In en, this message translates to:
  /// **'Get a random {name}'**
  String getARandomFem(Object name);

  /// No description provided for @loggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged'**
  String get loggedIn;

  /// No description provided for @newFem.
  ///
  /// In en, this message translates to:
  /// **'New {name}'**
  String newFem(Object name);

  /// No description provided for @newMasc.
  ///
  /// In en, this message translates to:
  /// **'New {name}'**
  String newMasc(Object name);

  /// No description provided for @appSlogan.
  ///
  /// In en, this message translates to:
  /// **'What is next?'**
  String get appSlogan;

  /// No description provided for @activeThing.
  ///
  /// In en, this message translates to:
  /// **'Active Thing'**
  String get activeThing;

  /// No description provided for @getNewActiveThing.
  ///
  /// In en, this message translates to:
  /// **'What is next?'**
  String get getNewActiveThing;

  /// No description provided for @getNewActiveThingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Get a new recommended Thing to do right now'**
  String get getNewActiveThingExplanation;

  /// No description provided for @dependency.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Dependency} other{Dependencies}}'**
  String dependency(num count);

  /// No description provided for @requirement.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Requirement} other{Requirements}}'**
  String requirement(num count);

  /// No description provided for @importance.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Importance} other{Importances}}'**
  String importance(num count);

  /// No description provided for @setAnImportanceLevelFor.
  ///
  /// In en, this message translates to:
  /// **'Set an importance level for the {name}'**
  String setAnImportanceLevelFor(Object name);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @aesthetics.
  ///
  /// In en, this message translates to:
  /// **'Aesthetics'**
  String get aesthetics;

  /// No description provided for @toggleSomething.
  ///
  /// In en, this message translates to:
  /// **'Toggle {name}'**
  String toggleSomething(Object name);

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get brightness;

  /// No description provided for @switchToSomething.
  ///
  /// In en, this message translates to:
  /// **'Switch to {name}'**
  String switchToSomething(Object name);

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @main.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get main;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @use24hourFormat.
  ///
  /// In en, this message translates to:
  /// **'Use 24-hour format'**
  String get use24hourFormat;

  /// No description provided for @noSomethingHasBeenSelectedMasc.
  ///
  /// In en, this message translates to:
  /// **'No {name} has been selected'**
  String noSomethingHasBeenSelectedMasc(Object name);

  /// No description provided for @noSomethingHasBeenSelectedFem.
  ///
  /// In en, this message translates to:
  /// **'No {name} has been selected'**
  String noSomethingHasBeenSelectedFem(Object name);

  /// No description provided for @whoAreYouMissing.
  ///
  /// In en, this message translates to:
  /// **'Who are you missing?'**
  String get whoAreYouMissing;

  /// No description provided for @invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invalid;

  /// No description provided for @markAsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get markAsCompleted;

  /// No description provided for @completedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed on'**
  String get completedOn;

  /// No description provided for @setAsActiveThing.
  ///
  /// In en, this message translates to:
  /// **'Set as Thing to do'**
  String get setAsActiveThing;

  /// No description provided for @doYouWantToSetAsActiveThing.
  ///
  /// In en, this message translates to:
  /// **'Do you want to set this Thing as the Thing to do now?'**
  String get doYouWantToSetAsActiveThing;

  /// No description provided for @requiredDependencies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Required dependency} other{Required dependencies}}'**
  String requiredDependencies(num count);

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trash;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @tools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get tools;

  /// No description provided for @unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized'**
  String get unauthorized;

  /// No description provided for @unauthorizedExplanation.
  ///
  /// In en, this message translates to:
  /// **'Oops! You don’t have permission to interact with this resource. Please reach out to the administrators or try logging in with a different account.'**
  String get unauthorizedExplanation;

  /// No description provided for @loginSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Login successful'**
  String get loginSuccessful;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Uh oh! This page seems to have vanished into thin air. Maybe it was abducted by aliens or maybe it just got lost on its way back from lunch. Either way, it’s not here right now. (404 error)'**
  String get pageNotFound;

  /// No description provided for @goBackHome.
  ///
  /// In en, this message translates to:
  /// **'Go back home'**
  String get goBackHome;

  /// No description provided for @logoutSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Logout successful'**
  String get logoutSuccessful;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saveChangesExitWarning.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Are you sure you want to leave?'**
  String get saveChangesExitWarning;

  /// No description provided for @exitWithoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Exit without saving'**
  String get exitWithoutSaving;

  /// No description provided for @deleteWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String deleteWarning(Object name);

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @deletePermanentlyWarning.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to permanently delete {name}?'**
  String deletePermanentlyWarning(Object name);

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and signs you out. You will lose access to all your Things. This cannot be undone.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountConfirmButton;

  /// No description provided for @noThingsInTrash.
  ///
  /// In en, this message translates to:
  /// **'There are no Things in the trash'**
  String get noThingsInTrash;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @thisHasBeenDeleted.
  ///
  /// In en, this message translates to:
  /// **'This {name} has been deleted'**
  String thisHasBeenDeleted(Object name);

  /// No description provided for @proceed.
  ///
  /// In en, this message translates to:
  /// **'Proceed'**
  String get proceed;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @searchSomething.
  ///
  /// In en, this message translates to:
  /// **'Search {name}'**
  String searchSomething(Object name);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @thingStatusRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'This Thing is no longer required'**
  String get thingStatusRejectionTitle;

  /// No description provided for @thingStatusRejectionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Mark this Thing as completed or delete it'**
  String get thingStatusRejectionExplanation;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @thingNeedsRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'There is an unmet need'**
  String get thingNeedsRejectionTitle;

  /// No description provided for @thingNeedsRejectionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Add a need for this Thing'**
  String get thingNeedsRejectionExplanation;

  /// No description provided for @thingDependencyRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Another Thing must be completed before'**
  String get thingDependencyRejectionTitle;

  /// No description provided for @thingDependencyRejectionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Add a requirement for this Thing'**
  String get thingDependencyRejectionExplanation;

  /// No description provided for @thingTimeRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough time'**
  String get thingTimeRejectionTitle;

  /// No description provided for @thingTimeRejectionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Select the time that you need to do this Thing'**
  String get thingTimeRejectionExplanation;

  /// No description provided for @thingTimeRejectionSelected.
  ///
  /// In en, this message translates to:
  /// **'How much time does this Thing require?'**
  String get thingTimeRejectionSelected;

  /// No description provided for @propertiesOfSomethingSomething.
  ///
  /// In en, this message translates to:
  /// **'{name} properties'**
  String propertiesOfSomethingSomething(Object name);

  /// No description provided for @thingImportanceRejectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Not as important'**
  String get thingImportanceRejectionTitle;

  /// No description provided for @thingImportanceRejectionExplanation.
  ///
  /// In en, this message translates to:
  /// **'Set the importance level for this Thing'**
  String get thingImportanceRejectionExplanation;

  /// No description provided for @getANewActiveThing.
  ///
  /// In en, this message translates to:
  /// **'Get a new Thing to do'**
  String get getANewActiveThing;

  /// No description provided for @rejectWarningWithoutUpdate.
  ///
  /// In en, this message translates to:
  /// **'If there are no modifications to this Thing, you should be able to complete it.\nIf you are sure you want to reject it, click on the button below.'**
  String get rejectWarningWithoutUpdate;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @importanceMaxFem.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Critical} other{Critical}}'**
  String importanceMaxFem(num count);

  /// No description provided for @importanceMaxMasc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Critical} other{Critical}}'**
  String importanceMaxMasc(num count);

  /// No description provided for @importanceMidFem.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mandatory} other{Mandatory}}'**
  String importanceMidFem(num count);

  /// No description provided for @importanceMidMasc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mandatory} other{Mandatory}}'**
  String importanceMidMasc(num count);

  /// No description provided for @importanceMinFem.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Desirable} other{Desirable}}'**
  String importanceMinFem(num count);

  /// No description provided for @importanceMinMasc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Desirable} other{Desirable}}'**
  String importanceMinMasc(num count);

  /// No description provided for @importanceNoneFem.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Negligible} other{Negligible}}'**
  String importanceNoneFem(num count);

  /// No description provided for @importanceNoneMasc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Negligible} other{Negligible}}'**
  String importanceNoneMasc(num count);

  /// No description provided for @importanceMaxExplanation.
  ///
  /// In en, this message translates to:
  /// **'Must be done. Failure to complete may result in severe consequences.'**
  String get importanceMaxExplanation;

  /// No description provided for @importanceMidExplanation.
  ///
  /// In en, this message translates to:
  /// **'Should be done. Necessary and required.'**
  String get importanceMidExplanation;

  /// No description provided for @importanceMinExplanation.
  ///
  /// In en, this message translates to:
  /// **'Could be done. Intended to be done but not essential.'**
  String get importanceMinExplanation;

  /// No description provided for @importanceNoneExplanation.
  ///
  /// In en, this message translates to:
  /// **'Won\'t Hurt. Could be removed without any noticeable effect.'**
  String get importanceNoneExplanation;

  /// No description provided for @sessionRemainingTime.
  ///
  /// In en, this message translates to:
  /// **'Session remaining time'**
  String get sessionRemainingTime;

  /// No description provided for @sessionEndTimeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Until when are you available?'**
  String get sessionEndTimeQuestion;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cloudConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to the cloud'**
  String get cloudConnected;

  /// No description provided for @cloudDisconnected.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get cloudDisconnected;

  /// No description provided for @noThingToActivateFound.
  ///
  /// In en, this message translates to:
  /// **'No things can be done now'**
  String get noThingToActivateFound;

  /// No description provided for @noThingToActivateFoundExplanation.
  ///
  /// In en, this message translates to:
  /// **'There are no Things that can be done right now.\nYou can create a new Thing or update your session configuration\n\nIf your session configuration is correct, you can rest 😉'**
  String get noThingToActivateFoundExplanation;

  /// No description provided for @thingsHeldBackByUnmetNeeds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Thing waits} other{{count} Things wait}} for a need that is not covered. Mark your covered needs again to make {count, plural, =1{it} other{them}} available.'**
  String thingsHeldBackByUnmetNeeds(num count);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @newActiveThingRecommended.
  ///
  /// In en, this message translates to:
  /// **'New active Thing recommended'**
  String get newActiveThingRecommended;

  /// No description provided for @newActiveThingRecommendedDescription.
  ///
  /// In en, this message translates to:
  /// **'A different Thing is recommended for this moment. Do you want to switch your active Thing?'**
  String get newActiveThingRecommendedDescription;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste here'**
  String get pasteHere;

  /// No description provided for @cut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get cut;

  /// No description provided for @cutToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Cut to clipboard'**
  String get cutToClipboard;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @duplicateSomething.
  ///
  /// In en, this message translates to:
  /// **'Duplicate {name}'**
  String duplicateSomething(Object name);

  /// No description provided for @circularDependenciesHaveBeenCreated.
  ///
  /// In en, this message translates to:
  /// **'Circular dependencies have been created. This means that a Thing depends on itself. Please remove the circular dependencies.'**
  String get circularDependenciesHaveBeenCreated;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @session.
  ///
  /// In en, this message translates to:
  /// **'Session'**
  String get session;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @selectStartDate.
  ///
  /// In en, this message translates to:
  /// **'Select a start date'**
  String get selectStartDate;

  /// No description provided for @selectEndDate.
  ///
  /// In en, this message translates to:
  /// **'Select an end date'**
  String get selectEndDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @setDate.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get setDate;

  /// No description provided for @selectStartTime.
  ///
  /// In en, this message translates to:
  /// **'Select a start time'**
  String get selectStartTime;

  /// No description provided for @selectEndTime.
  ///
  /// In en, this message translates to:
  /// **'Select an end time'**
  String get selectEndTime;

  /// No description provided for @abandonGroup.
  ///
  /// In en, this message translates to:
  /// **'Abandon group'**
  String get abandonGroup;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ by {name}'**
  String credits(String name);

  /// No description provided for @canNotBeDoneNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t be done now'**
  String get canNotBeDoneNowTitle;

  /// No description provided for @canNotBeDoneNowExplanation.
  ///
  /// In en, this message translates to:
  /// **'The Thing can not be done now, set a schedule'**
  String get canNotBeDoneNowExplanation;

  /// No description provided for @doIt.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get doIt;

  /// No description provided for @timesEvery.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Time every} other{Times every}}'**
  String timesEvery(num count);

  /// No description provided for @timesPer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Time per} other{Times per}}'**
  String timesPer(num count);

  /// No description provided for @timesIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Time in} other{Times in}}'**
  String timesIn(num count);

  /// No description provided for @wait.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get wait;

  /// No description provided for @afterCompleting.
  ///
  /// In en, this message translates to:
  /// **'After completing'**
  String get afterCompleting;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Minute} other{Minutes}}'**
  String minute(num count);

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hour} other{Hours}}'**
  String hour(num count);

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Day} other{Days}}'**
  String day(num count);

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Week} other{Weeks}}'**
  String week(num count);

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Month} other{Months}}'**
  String month(num count);

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Year} other{Years}}'**
  String year(num count);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @anyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get anyTime;

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Time} other{Times}}'**
  String times(num count);

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @frequencyDescription.
  ///
  /// In en, this message translates to:
  /// **'How often do you want this Thing to be recommended?'**
  String get frequencyDescription;

  /// No description provided for @scheduleThing.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleThing;

  /// No description provided for @scheduleThingDescription.
  ///
  /// In en, this message translates to:
  /// **'Set up the time configuration to do this Thing'**
  String get scheduleThingDescription;

  /// No description provided for @addWeeklySchedule.
  ///
  /// In en, this message translates to:
  /// **'Add time slot'**
  String get addWeeklySchedule;

  /// No description provided for @tooMuchFrequencyTitle.
  ///
  /// In en, this message translates to:
  /// **'I have completed this Thing not long ago'**
  String get tooMuchFrequencyTitle;

  /// No description provided for @tooMuchFrequencyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Select the frequency with which you want to do this Thing'**
  String get tooMuchFrequencyExplanation;

  /// No description provided for @okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get okay;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @getNewThingToDoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Get a new Thing to make that fits the current situation'**
  String get getNewThingToDoTooltip;

  /// No description provided for @thingHasBeenSetAsActiveLongTimeAgoExplanation.
  ///
  /// In en, this message translates to:
  /// **'This Thing has been started a long time ago'**
  String get thingHasBeenSetAsActiveLongTimeAgoExplanation;

  /// No description provided for @rejectConfirmationVersusUpdateThing.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject the Thing or do you prefer trying to update the active Thing with the current session configuration?'**
  String get rejectConfirmationVersusUpdateThing;

  /// No description provided for @shouldBeCompletedBefore.
  ///
  /// In en, this message translates to:
  /// **'Should be completed before'**
  String get shouldBeCompletedBefore;

  /// No description provided for @until.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get until;

  /// No description provided for @deadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get deadline;

  /// No description provided for @fullyFinished.
  ///
  /// In en, this message translates to:
  /// **'Fully Finished'**
  String get fullyFinished;

  /// No description provided for @fullyFinishedExplanation.
  ///
  /// In en, this message translates to:
  /// **'This Thing has been fully finished and will not be done again'**
  String get fullyFinishedExplanation;

  /// No description provided for @temporallyFinished.
  ///
  /// In en, this message translates to:
  /// **'Temporarily Finished'**
  String get temporallyFinished;

  /// No description provided for @temporallyFinishedExplanation.
  ///
  /// In en, this message translates to:
  /// **'This Thing has been temporarily finished, but will be done again in the future'**
  String get temporallyFinishedExplanation;

  /// No description provided for @ongoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get ongoing;

  /// No description provided for @ongoingExplanation.
  ///
  /// In en, this message translates to:
  /// **'This Thing has been started but has not been completed'**
  String get ongoingExplanation;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get notStarted;

  /// No description provided for @notStartedExplanation.
  ///
  /// In en, this message translates to:
  /// **'This Thing has not been started yet'**
  String get notStartedExplanation;

  /// No description provided for @recurrent.
  ///
  /// In en, this message translates to:
  /// **'Recurrent'**
  String get recurrent;

  /// No description provided for @waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waiting;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @thingBlockedByStartDate.
  ///
  /// In en, this message translates to:
  /// **'Starts on {date}'**
  String thingBlockedByStartDate(Object date);

  /// No description provided for @thingBlockedByDeletion.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get thingBlockedByDeletion;

  /// No description provided for @thingBlockedBySchedule.
  ///
  /// In en, this message translates to:
  /// **'Not scheduled for now'**
  String get thingBlockedBySchedule;

  /// No description provided for @thingBlockedByTime.
  ///
  /// In en, this message translates to:
  /// **'Not enough time available'**
  String get thingBlockedByTime;

  /// No description provided for @thingBlockedByNextExecution.
  ///
  /// In en, this message translates to:
  /// **'Waiting for next scheduled time'**
  String get thingBlockedByNextExecution;

  /// No description provided for @thingBlockedByCompletion.
  ///
  /// In en, this message translates to:
  /// **'Already completed'**
  String get thingBlockedByCompletion;

  /// No description provided for @thingBlockedByRecentRejection.
  ///
  /// In en, this message translates to:
  /// **'Recently rejected'**
  String get thingBlockedByRecentRejection;

  /// No description provided for @thingBlockedByDependency.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a requirement'**
  String get thingBlockedByDependency;

  /// No description provided for @quickThing.
  ///
  /// In en, this message translates to:
  /// **'Speedy Thing'**
  String get quickThing;

  /// No description provided for @quickThingExplanation.
  ///
  /// In en, this message translates to:
  /// **'Get a short thing to do right now'**
  String get quickThingExplanation;

  /// No description provided for @thingsThatCanBeDoneNow.
  ///
  /// In en, this message translates to:
  /// **'Things that can be done right now'**
  String get thingsThatCanBeDoneNow;

  /// No description provided for @completionDates.
  ///
  /// In en, this message translates to:
  /// **'Completion dates'**
  String get completionDates;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @completionsOf.
  ///
  /// In en, this message translates to:
  /// **'Completions of {date}'**
  String completionsOf(Object date);

  /// No description provided for @selectCompletionTime.
  ///
  /// In en, this message translates to:
  /// **'Select the completion time'**
  String get selectCompletionTime;

  /// No description provided for @preferredGroups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Preferred group} other{Preferred groups}}'**
  String preferredGroups(num count);

  /// No description provided for @doYouWantToGetANewActiveThing.
  ///
  /// In en, this message translates to:
  /// **'Do you want to get a new Thing to do?'**
  String get doYouWantToGetANewActiveThing;

  /// No description provided for @ofCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar {timePeriod}'**
  String ofCalendar(Object timePeriod);

  /// No description provided for @mustBeGreaterThan.
  ///
  /// In en, this message translates to:
  /// **'Must be greater than {min}'**
  String mustBeGreaterThan(Object min);

  /// No description provided for @filtersAndStats.
  ///
  /// In en, this message translates to:
  /// **'Filters and stats'**
  String get filtersAndStats;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendarConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Calendar configuration'**
  String get calendarConfiguration;

  /// No description provided for @calendarConfigurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the time frames where you will be available to do Things'**
  String get calendarConfigurationDescription;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @timeUntilAutomaticDeletionOfFinalizedThings.
  ///
  /// In en, this message translates to:
  /// **'Move finished Things to the trash after'**
  String get timeUntilAutomaticDeletionOfFinalizedThings;

  /// No description provided for @timeUntilPermanentDeletionOfDeletedThings.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete things after'**
  String get timeUntilPermanentDeletionOfDeletedThings;

  /// No description provided for @need.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Need} other{Needs}}'**
  String need(num count);

  /// No description provided for @needsLongDescription.
  ///
  /// In en, this message translates to:
  /// **'Needs are the elements required to do a Thing.\nThey can be objects, people, places, weather conditions, etc.'**
  String get needsLongDescription;

  /// No description provided for @needsDescription.
  ///
  /// In en, this message translates to:
  /// **'What do you need to do this Thing?'**
  String get needsDescription;

  /// No description provided for @addNeed.
  ///
  /// In en, this message translates to:
  /// **'Add a need'**
  String get addNeed;

  /// No description provided for @noNeedsInGroup.
  ///
  /// In en, this message translates to:
  /// **'No needs defined for this group yet'**
  String get noNeedsInGroup;

  /// No description provided for @needAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A need with this name already exists'**
  String get needAlreadyExists;

  /// No description provided for @deleteNeedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the need \"{name}\"?'**
  String deleteNeedConfirmation(String name);

  /// No description provided for @needUsedByThings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This need is used by 1 Thing} other{This need is used by {count} Things}}'**
  String needUsedByThings(int count);

  /// No description provided for @thingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Thing} other{{count} Things}}'**
  String thingsCount(int count);

  /// No description provided for @metNeeds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Covered need} other{Covered needs}}'**
  String metNeeds(num count);

  /// No description provided for @verificationEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent'**
  String get verificationEmailSent;

  /// No description provided for @sendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Send verification email'**
  String get sendVerificationEmail;

  /// No description provided for @verifyEmailToAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to see the people who allow you to add them. Open the link in the email, then come back here.'**
  String get verifyEmailToAddMembers;

  /// No description provided for @nobodyAllowsYouYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody has allowed you to add them yet. Ask the person to add your email in their settings, under \"People who can add me to groups\".'**
  String get nobodyAllowsYouYet;

  /// No description provided for @allowListDescription.
  ///
  /// In en, this message translates to:
  /// **'Add the email of each person who may add you to their groups. Only these people can find you when they add members.'**
  String get allowListDescription;

  /// No description provided for @allowListTitle.
  ///
  /// In en, this message translates to:
  /// **'People who can add me to groups'**
  String get allowListTitle;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a complete email address, without accents or spaces'**
  String get invalidEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @couldNotSaveChange.
  ///
  /// In en, this message translates to:
  /// **'Could not save the change. Check your connection and try again.'**
  String get couldNotSaveChange;

  /// No description provided for @couldNotSendVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Could not send the verification email. Try again in a few minutes.'**
  String get couldNotSendVerificationEmail;

  /// No description provided for @couldNotLoadPeopleWhoAllowYou.
  ///
  /// In en, this message translates to:
  /// **'Could not load the people who allow you to add them. Check your connection and try again later.'**
  String get couldNotLoadPeopleWhoAllowYou;

  /// No description provided for @verifyEmailToEditAllowList.
  ///
  /// In en, this message translates to:
  /// **'Verify your email to choose who can add you to groups. The people you allow see this email, so it must be yours.'**
  String get verifyEmailToEditAllowList;

  /// No description provided for @memberWithoutProfile.
  ///
  /// In en, this message translates to:
  /// **'Has not opened the app since the last update'**
  String get memberWithoutProfile;

  /// No description provided for @tooManyMembersAddedAtOnce.
  ///
  /// In en, this message translates to:
  /// **'You can add at most {count} people at once. Save, then add the others.'**
  String tooManyMembersAddedAtOnce(int count);

  /// No description provided for @memberDidNotAllowYou.
  ///
  /// In en, this message translates to:
  /// **'Could not add one of these people: they have not allowed you to add them to groups. Ask them to add your email in their settings, under \"People who can add me to groups\".'**
  String get memberDidNotAllowYou;

  /// No description provided for @couldNotDeleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the whole group. It still exists with the Things that are left: delete it again to finish.'**
  String get couldNotDeleteGroup;

  /// No description provided for @deleteGroupWarning.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and its {count, plural, =0{0 Things} =1{1 Thing} other{{count} Things}} for good? You are its only member. Nobody can get them back, and your Things in other groups lose their dependencies on them.'**
  String deleteGroupWarning(String name, num count);

  /// No description provided for @groupHasOtherMembersNow.
  ///
  /// In en, this message translates to:
  /// **'{name} has other members now, so you cannot delete it. Leave it instead.'**
  String groupHasOtherMembersNow(String name);

  /// No description provided for @couldNotLoadGroupFromServer.
  ///
  /// In en, this message translates to:
  /// **'Could not load the group from the server. Check your connection and try again.'**
  String get couldNotLoadGroupFromServer;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished.
  ///
  /// In en, this message translates to:
  /// **'Dependencies for this Thing which require the other Thing to be fully finished have been created, but those Things cannot be fully finished. Adjust these dependencies so that they only require the other Thing to be temporarily finished, or modify the other Thing to not be infinitely recurrent.'**
  String get hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished;

  /// No description provided for @hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished.
  ///
  /// In en, this message translates to:
  /// **'There are dependants on this Thing that require this Thing to be fully finished. Please change the dependants so that they only require this Thing to be temporarily finished, or adjust this Thing to not be infinitely recurrent.'**
  String get hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished;

  /// No description provided for @finishedStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, fullyFinished{Fully Finished} temporallyFinished{Temporarily Finished} other{Unknown Status}}'**
  String finishedStatus(String status);

  /// No description provided for @completionCriteria.
  ///
  /// In en, this message translates to:
  /// **'Completion Criteria'**
  String get completionCriteria;

  /// No description provided for @nameOrDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Name or description must be filled'**
  String get nameOrDescriptionRequired;

  /// No description provided for @circularDependenciesError.
  ///
  /// In en, this message translates to:
  /// **'This Thing has circular dependencies'**
  String get circularDependenciesError;

  /// No description provided for @incompatibleDependenciesError.
  ///
  /// In en, this message translates to:
  /// **'Dependencies require full completion from a Thing that can never be fully completed'**
  String get incompatibleDependenciesError;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get nameRequired;

  /// No description provided for @nothingToSave.
  ///
  /// In en, this message translates to:
  /// **'Nothing to save'**
  String get nothingToSave;

  /// No description provided for @allChangesSavedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Changes to required Things are saved automatically'**
  String get allChangesSavedAutomatically;

  /// No description provided for @readiness.
  ///
  /// In en, this message translates to:
  /// **'Readiness'**
  String get readiness;

  /// No description provided for @completion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completion;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @timeRequired.
  ///
  /// In en, this message translates to:
  /// **'Time Required'**
  String get timeRequired;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @filterByGroup.
  ///
  /// In en, this message translates to:
  /// **'Filter by group'**
  String get filterByGroup;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortByUpdateDate.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortByUpdateDate;

  /// No description provided for @sortByPrioritization.
  ///
  /// In en, this message translates to:
  /// **'Prioritization'**
  String get sortByPrioritization;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @userInformation.
  ///
  /// In en, this message translates to:
  /// **'User Information'**
  String get userInformation;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @noSessionOngoing.
  ///
  /// In en, this message translates to:
  /// **'No session ongoing'**
  String get noSessionOngoing;

  /// No description provided for @whichGroupsToWorkOn.
  ///
  /// In en, this message translates to:
  /// **'Which groups do you want to work on?'**
  String get whichGroupsToWorkOn;

  /// No description provided for @selectGroupsForSession.
  ///
  /// In en, this message translates to:
  /// **'Select the groups you want to include in this session'**
  String get selectGroupsForSession;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @removeSomething.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeSomething(Object name);

  /// No description provided for @whichNeedsAreCovered.
  ///
  /// In en, this message translates to:
  /// **'Which needs are covered?'**
  String get whichNeedsAreCovered;

  /// No description provided for @selectCoveredNeedsForSession.
  ///
  /// In en, this message translates to:
  /// **'Select the needs that are currently covered'**
  String get selectCoveredNeedsForSession;

  /// No description provided for @groupsAvoidanceType.
  ///
  /// In en, this message translates to:
  /// **'How to treat non-selected groups'**
  String get groupsAvoidanceType;

  /// No description provided for @deprioritize.
  ///
  /// In en, this message translates to:
  /// **'Deprioritize'**
  String get deprioritize;

  /// No description provided for @deprioritizeGroupsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Non-selected groups will have reduced priority but may still appear'**
  String get deprioritizeGroupsTooltip;

  /// No description provided for @avoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get avoid;

  /// No description provided for @avoidGroupsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Non-selected groups will only appear when no other Things are available'**
  String get avoidGroupsTooltip;

  /// No description provided for @highlyAvoid.
  ///
  /// In en, this message translates to:
  /// **'Highly Avoid'**
  String get highlyAvoid;

  /// No description provided for @highlyAvoidGroupsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Non-selected groups will only appear when no other Things are available'**
  String get highlyAvoidGroupsTooltip;

  /// No description provided for @completelyAvoid.
  ///
  /// In en, this message translates to:
  /// **'Completely Avoid'**
  String get completelyAvoid;

  /// No description provided for @completelyAvoidGroupsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Non-selected groups will never appear'**
  String get completelyAvoidGroupsTooltip;

  /// No description provided for @couldNotFinish.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t finish'**
  String get couldNotFinish;

  /// No description provided for @updateRemainingTime.
  ///
  /// In en, this message translates to:
  /// **'Set remaining time'**
  String get updateRemainingTime;

  /// No description provided for @thingDurationWillBeAdjustedForAllIterations.
  ///
  /// In en, this message translates to:
  /// **'The duration of this Thing will be adjusted for all iterations'**
  String get thingDurationWillBeAdjustedForAllIterations;

  /// No description provided for @dontChange.
  ///
  /// In en, this message translates to:
  /// **'Don\'t change'**
  String get dontChange;

  /// No description provided for @minimumImportanceRequired.
  ///
  /// In en, this message translates to:
  /// **'Minimum importance required'**
  String get minimumImportanceRequired;

  /// No description provided for @minimumImportanceRequiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Only Things with at least this importance level will be recommended'**
  String get minimumImportanceRequiredDescription;

  /// No description provided for @selectMinimumImportance.
  ///
  /// In en, this message translates to:
  /// **'What is the minimum importance level for this session?'**
  String get selectMinimumImportance;

  /// No description provided for @anyImportance.
  ///
  /// In en, this message translates to:
  /// **'Any importance'**
  String get anyImportance;

  /// No description provided for @endSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get endSession;

  /// No description provided for @areYouSureEndSession.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to end the session?'**
  String get areYouSureEndSession;

  /// No description provided for @removeActiveThingOnEndSessionQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you also want to remove \"{thingName}\" as your active Thing?'**
  String removeActiveThingOnEndSessionQuestion(Object thingName);

  /// No description provided for @startSessionWithShortTask.
  ///
  /// In en, this message translates to:
  /// **'Start session with a short task'**
  String get startSessionWithShortTask;

  /// No description provided for @startSessionWithShortTaskDescription.
  ///
  /// In en, this message translates to:
  /// **'Begin each session with a quick task to build momentum'**
  String get startSessionWithShortTaskDescription;

  /// No description provided for @motivationalMessageKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Let\'s keep going!'**
  String get motivationalMessageKeepGoing;

  /// No description provided for @motivationalMessageStart.
  ///
  /// In en, this message translates to:
  /// **'It\'s time to get started!'**
  String get motivationalMessageStart;

  /// No description provided for @sessionPlan.
  ///
  /// In en, this message translates to:
  /// **'Session Plan'**
  String get sessionPlan;

  /// No description provided for @sessionPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Here is the planing for your current session based on your preferences.'**
  String get sessionPlanDescription;

  /// No description provided for @instanceNotConfiguredTitle.
  ///
  /// In en, this message translates to:
  /// **'This instance is not configured'**
  String get instanceNotConfiguredTitle;

  /// No description provided for @instanceNotConfiguredMissingProjectId.
  ///
  /// In en, this message translates to:
  /// **'The build does not say which Firebase project it expects. Pass FIREBASE_PROJECT_ID with --dart-define (or --dart-define-from-file), with the id of your own Firebase project. See \"Instance values\" in things/README.md.'**
  String get instanceNotConfiguredMissingProjectId;

  /// No description provided for @instanceNotConfiguredProjectMismatch.
  ///
  /// In en, this message translates to:
  /// **'The build expects the Firebase project \"{expected}\", but firebase_options.dart points to \"{actual}\". Run \"flutterfire configure --project={expected}\" in the things folder, or fix FIREBASE_PROJECT_ID. See \"Instance values\" in things/README.md.'**
  String instanceNotConfiguredProjectMismatch(String expected, String actual);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
