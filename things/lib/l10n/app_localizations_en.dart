// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get helloWorld => 'Hello World!';

  @override
  String get appName => 'Things - Time manager';

  @override
  String loading(Object name) {
    return 'Loading $name...';
  }

  @override
  String get welcome => 'Welcome to Things!';

  @override
  String get signInRequest => 'Please sign in to continue.';

  @override
  String get registerRequest => 'Please create an account to continue';

  @override
  String get bySigningInYouAgreeToOur => 'By signing in, you agree to our';

  @override
  String get termsAndConditions => 'Terms and conditions';

  @override
  String get personalInstanceNotice =>
      'This is a personal instance, with no guarantees. Its administrators can read the data that you store here, and that data can be lost at any time.';

  @override
  String get runYourOwnInstance => 'Run your own instance';

  @override
  String secondsShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 's', one: 's');
    return '$_temp0';
  }

  @override
  String minuteShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'mins', one: 'min');
    return '$_temp0';
  }

  @override
  String hoursShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'hrs', one: 'hr');
    return '$_temp0';
  }

  @override
  String get requiredThings => 'Required Things';

  @override
  String get dependantThings => 'Dependant Things';

  @override
  String get addRequirement => 'Add a requirement for this Thing';

  @override
  String get setAsDependency => 'Set this Things as a dependency for another Thing';

  @override
  String thingNotFound(Object thingId) {
    return 'Thing $thingId not found';
  }

  @override
  String get missingDependencyExplanation =>
      'This dependency has been deleted or you no longer have access to it. Consider removing it to keep your dependencies up to date.';

  @override
  String get duration => 'Duration';

  @override
  String get save => 'Save';

  @override
  String saveTheFem(Object name) {
    return 'Save the $name';
  }

  @override
  String saveTheMasc(Object name) {
    return 'Save the $name';
  }

  @override
  String saveSomething(Object name) {
    return 'Save $name';
  }

  @override
  String selectTheFem(Object name) {
    return 'Select the $name';
  }

  @override
  String selectTheMasc(Object name) {
    return 'Select the $name';
  }

  @override
  String selectAFem(Object name) {
    return 'Select a $name';
  }

  @override
  String selectAMasc(Object name) {
    return 'Select a $name';
  }

  @override
  String selectSomething(Object name) {
    return 'Select $name';
  }

  @override
  String get select => 'Select';

  @override
  String group(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Groups', one: 'Group');
    return '$_temp0';
  }

  @override
  String get name => 'Name';

  @override
  String get description => 'Description';

  @override
  String createNewFem(Object name) {
    return 'Create a new $name';
  }

  @override
  String createNewMasc(Object name) {
    return 'Create a new $name';
  }

  @override
  String get details => 'Details';

  @override
  String get groupSelection => 'Group selection';

  @override
  String get switchGroup => 'Switch group';

  @override
  String somethingWentWrongWith(Object explanation) {
    return 'Something went wrong with $explanation';
  }

  @override
  String get error => 'Error';

  @override
  String member(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Members', one: 'Member');
    return '$_temp0';
  }

  @override
  String noSomethingExist(Object name) {
    return 'No $name exists';
  }

  @override
  String noSomethingHaveBeenCreated(Object name) {
    return 'No $name have been created';
  }

  @override
  String get withoutName => 'Without name';

  @override
  String get withoutDescription => 'Without description';

  @override
  String get or => 'or';

  @override
  String get and => 'and';

  @override
  String get nor => 'nor';

  @override
  String thing(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Things', one: 'Thing');
    return '$_temp0';
  }

  @override
  String addSomethingToTheGroup(Object groupName, Object something) {
    return 'Add $something to the group $groupName';
  }

  @override
  String user(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Users', one: 'User');
    return '$_temp0';
  }

  @override
  String removalOfUserFromAGroupConfirmation(Object groupName, Object userName) {
    return 'Are you sure you want to remove $userName from the group $groupName?';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get accept => 'Accept';

  @override
  String get cancel => 'Cancel';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get reject => 'Reject';

  @override
  String get active => 'Now';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String getARandomMasc(Object name) {
    return 'Get a random $name';
  }

  @override
  String getARandomFem(Object name) {
    return 'Get a random $name';
  }

  @override
  String get loggedIn => 'Logged';

  @override
  String newFem(Object name) {
    return 'New $name';
  }

  @override
  String newMasc(Object name) {
    return 'New $name';
  }

  @override
  String get appSlogan => 'What is next?';

  @override
  String get activeThing => 'Active Thing';

  @override
  String get getNewActiveThing => 'What is next?';

  @override
  String get getNewActiveThingExplanation => 'Get a new recommended Thing to do right now';

  @override
  String dependency(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Dependencies', one: 'Dependency');
    return '$_temp0';
  }

  @override
  String requirement(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Requirements', one: 'Requirement');
    return '$_temp0';
  }

  @override
  String importance(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Importances', one: 'Importance');
    return '$_temp0';
  }

  @override
  String setAnImportanceLevelFor(Object name) {
    return 'Set an importance level for the $name';
  }

  @override
  String get settings => 'Settings';

  @override
  String get aesthetics => 'Aesthetics';

  @override
  String toggleSomething(Object name) {
    return 'Toggle $name';
  }

  @override
  String get brightness => 'Brightness';

  @override
  String switchToSomething(Object name) {
    return 'Switch to $name';
  }

  @override
  String get material => 'Material';

  @override
  String get change => 'Change';

  @override
  String get main => 'Main';

  @override
  String get color => 'Color';

  @override
  String get version => 'Version';

  @override
  String get preferences => 'Preferences';

  @override
  String get use24hourFormat => 'Use 24-hour format';

  @override
  String noSomethingHasBeenSelectedMasc(Object name) {
    return 'No $name has been selected';
  }

  @override
  String noSomethingHasBeenSelectedFem(Object name) {
    return 'No $name has been selected';
  }

  @override
  String get whoAreYouMissing => 'Who are you missing?';

  @override
  String get invalid => 'Invalid';

  @override
  String get markAsCompleted => 'Mark as completed';

  @override
  String get completedOn => 'Completed on';

  @override
  String get setAsActiveThing => 'Set as Thing to do';

  @override
  String get doYouWantToSetAsActiveThing => 'Do you want to set this Thing as the Thing to do now?';

  @override
  String requiredDependencies(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Required dependencies', one: 'Required dependency');
    return '$_temp0';
  }

  @override
  String get trash => 'Trash';

  @override
  String get restore => 'Restore';

  @override
  String get delete => 'Delete';

  @override
  String get tools => 'Tools';

  @override
  String get unauthorized => 'Unauthorized';

  @override
  String get unauthorizedExplanation =>
      'Oops! You don’t have permission to interact with this resource. Please reach out to the administrators or try logging in with a different account.';

  @override
  String get loginSuccessful => 'Login successful';

  @override
  String get pageNotFound =>
      'Uh oh! This page seems to have vanished into thin air. Maybe it was abducted by aliens or maybe it just got lost on its way back from lunch. Either way, it’s not here right now. (404 error)';

  @override
  String get goBackHome => 'Go back home';

  @override
  String get logoutSuccessful => 'Logout successful';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saveChangesExitWarning => 'You have unsaved changes. Are you sure you want to leave?';

  @override
  String get exitWithoutSaving => 'Exit without saving';

  @override
  String deleteWarning(Object name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get warning => 'Warning';

  @override
  String deletePermanentlyWarning(Object name) {
    return 'Are you sure you want to permanently delete $name?';
  }

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'This permanently deletes your account and signs you out. You will lose access to all your Things. This cannot be undone.';

  @override
  String get deleteAccountConfirmButton => 'Delete my account';

  @override
  String get noThingsInTrash => 'There are no Things in the trash';

  @override
  String get remove => 'Remove';

  @override
  String thisHasBeenDeleted(Object name) {
    return 'This $name has been deleted';
  }

  @override
  String get proceed => 'Proceed';

  @override
  String get understood => 'Understood';

  @override
  String get goBack => 'Go back';

  @override
  String get open => 'Open';

  @override
  String get close => 'Close';

  @override
  String searchSomething(Object name) {
    return 'Search $name';
  }

  @override
  String get search => 'Search';

  @override
  String get other => 'Other';

  @override
  String get thingStatusRejectionTitle => 'This Thing is no longer required';

  @override
  String get thingStatusRejectionExplanation => 'Mark this Thing as completed or delete it';

  @override
  String get time => 'Time';

  @override
  String get thingNeedsRejectionTitle => 'There is an unmet need';

  @override
  String get thingNeedsRejectionExplanation => 'Add a need for this Thing';

  @override
  String get thingDependencyRejectionTitle => 'Another Thing must be completed before';

  @override
  String get thingDependencyRejectionExplanation => 'Add a requirement for this Thing';

  @override
  String get thingTimeRejectionTitle => 'Not enough time';

  @override
  String get thingTimeRejectionExplanation => 'Select the time that you need to do this Thing';

  @override
  String get thingTimeRejectionSelected => 'How much time does this Thing require?';

  @override
  String propertiesOfSomethingSomething(Object name) {
    return '$name properties';
  }

  @override
  String get thingImportanceRejectionTitle => 'Not as important';

  @override
  String get thingImportanceRejectionExplanation => 'Set the importance level for this Thing';

  @override
  String get getANewActiveThing => 'Get a new Thing to do';

  @override
  String get rejectWarningWithoutUpdate =>
      'If there are no modifications to this Thing, you should be able to complete it.\nIf you are sure you want to reject it, click on the button below.';

  @override
  String get stats => 'Stats';

  @override
  String importanceMaxFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Critical', one: 'Critical');
    return '$_temp0';
  }

  @override
  String importanceMaxMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Critical', one: 'Critical');
    return '$_temp0';
  }

  @override
  String importanceMidFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Mandatory', one: 'Mandatory');
    return '$_temp0';
  }

  @override
  String importanceMidMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Mandatory', one: 'Mandatory');
    return '$_temp0';
  }

  @override
  String importanceMinFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Desirable', one: 'Desirable');
    return '$_temp0';
  }

  @override
  String importanceMinMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Desirable', one: 'Desirable');
    return '$_temp0';
  }

  @override
  String importanceNoneFem(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Negligible', one: 'Negligible');
    return '$_temp0';
  }

  @override
  String importanceNoneMasc(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Negligible', one: 'Negligible');
    return '$_temp0';
  }

  @override
  String get importanceMaxExplanation => 'Must be done. Failure to complete may result in severe consequences.';

  @override
  String get importanceMidExplanation => 'Should be done. Necessary and required.';

  @override
  String get importanceMinExplanation => 'Could be done. Intended to be done but not essential.';

  @override
  String get importanceNoneExplanation => 'Won\'t Hurt. Could be removed without any noticeable effect.';

  @override
  String get sessionRemainingTime => 'Session remaining time';

  @override
  String get sessionEndTimeQuestion => 'Until when are you available?';

  @override
  String get done => 'Done';

  @override
  String get edit => 'Edit';

  @override
  String get cloudConnected => 'Connected to the cloud';

  @override
  String get cloudDisconnected => 'No internet connection';

  @override
  String get noThingToActivateFound => 'No things can be done now';

  @override
  String get noThingToActivateFoundExplanation =>
      'There are no Things that can be done right now.\nYou can create a new Thing or update your session configuration\n\nIf your session configuration is correct, you can rest 😉';

  @override
  String thingsHeldBackByUnmetNeeds(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Things wait', one: '1 Thing waits');
    String _temp1 = intl.Intl.pluralLogic(count, locale: localeName, other: 'them', one: 'it');
    return '$_temp0 for a need that is not covered. Mark your covered needs again to make $_temp1 available.';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get newActiveThingRecommended => 'New active Thing recommended';

  @override
  String get newActiveThingRecommendedDescription => 'A different Thing is recommended for this moment. Do you want to switch your active Thing?';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get paste => 'Paste';

  @override
  String get pasteHere => 'Paste here';

  @override
  String get cut => 'Cut';

  @override
  String get cutToClipboard => 'Cut to clipboard';

  @override
  String get duplicate => 'Duplicate';

  @override
  String duplicateSomething(Object name) {
    return 'Duplicate $name';
  }

  @override
  String get circularDependenciesHaveBeenCreated =>
      'Circular dependencies have been created. This means that a Thing depends on itself. Please remove the circular dependencies.';

  @override
  String get startDate => 'Start date';

  @override
  String get session => 'Session';

  @override
  String get schedule => 'Schedule';

  @override
  String get selectStartDate => 'Select a start date';

  @override
  String get selectEndDate => 'Select an end date';

  @override
  String get endDate => 'End date';

  @override
  String get setDate => 'Set date';

  @override
  String get selectStartTime => 'Select a start time';

  @override
  String get selectEndTime => 'Select an end time';

  @override
  String get abandonGroup => 'Abandon group';

  @override
  String get about => 'About';

  @override
  String credits(String name) {
    return 'Made with ❤️ by $name';
  }

  @override
  String get canNotBeDoneNowTitle => 'Can’t be done now';

  @override
  String get canNotBeDoneNowExplanation => 'The Thing can not be done now, set a schedule';

  @override
  String get doIt => 'Do';

  @override
  String timesEvery(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Times every', one: 'Time every');
    return '$_temp0';
  }

  @override
  String timesPer(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Times per', one: 'Time per');
    return '$_temp0';
  }

  @override
  String timesIn(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Times in', one: 'Time in');
    return '$_temp0';
  }

  @override
  String get wait => 'Wait';

  @override
  String get afterCompleting => 'After completing';

  @override
  String minute(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Minutes', one: 'Minute');
    return '$_temp0';
  }

  @override
  String hour(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Hours', one: 'Hour');
    return '$_temp0';
  }

  @override
  String day(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Days', one: 'Day');
    return '$_temp0';
  }

  @override
  String week(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Weeks', one: 'Week');
    return '$_temp0';
  }

  @override
  String month(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Months', one: 'Month');
    return '$_temp0';
  }

  @override
  String year(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Years', one: 'Year');
    return '$_temp0';
  }

  @override
  String get total => 'Total';

  @override
  String get anyTime => 'Any time';

  @override
  String times(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Times', one: 'Time');
    return '$_temp0';
  }

  @override
  String get frequency => 'Frequency';

  @override
  String get frequencyDescription => 'How often do you want this Thing to be recommended?';

  @override
  String get scheduleThing => 'Schedule';

  @override
  String get scheduleThingDescription => 'Set up the time configuration to do this Thing';

  @override
  String get addWeeklySchedule => 'Add time slot';

  @override
  String get tooMuchFrequencyTitle => 'I have completed this Thing not long ago';

  @override
  String get tooMuchFrequencyExplanation => 'Select the frequency with which you want to do this Thing';

  @override
  String get okay => 'Okay';

  @override
  String get update => 'Update';

  @override
  String get getNewThingToDoTooltip => 'Get a new Thing to make that fits the current situation';

  @override
  String get thingHasBeenSetAsActiveLongTimeAgoExplanation => 'This Thing has been started a long time ago';

  @override
  String get rejectConfirmationVersusUpdateThing =>
      'Are you sure you want to reject the Thing or do you prefer trying to update the active Thing with the current session configuration?';

  @override
  String get shouldBeCompletedBefore => 'Should be completed before';

  @override
  String get until => 'Until';

  @override
  String get deadline => 'Deadline';

  @override
  String get fullyFinished => 'Fully Finished';

  @override
  String get fullyFinishedExplanation => 'This Thing has been fully finished and will not be done again';

  @override
  String get temporallyFinished => 'Temporarily Finished';

  @override
  String get temporallyFinishedExplanation => 'This Thing has been temporarily finished, but will be done again in the future';

  @override
  String get ongoing => 'Ongoing';

  @override
  String get ongoingExplanation => 'This Thing has been started but has not been completed';

  @override
  String get notStarted => 'Not Started';

  @override
  String get notStartedExplanation => 'This Thing has not been started yet';

  @override
  String get recurrent => 'Recurrent';

  @override
  String get waiting => 'Waiting';

  @override
  String get blocked => 'Blocked';

  @override
  String thingBlockedByStartDate(Object date) {
    return 'Starts on $date';
  }

  @override
  String get thingBlockedByDeletion => 'Deleted';

  @override
  String get thingBlockedBySchedule => 'Not scheduled for now';

  @override
  String get thingBlockedByTime => 'Not enough time available';

  @override
  String get thingBlockedByNextExecution => 'Waiting for next scheduled time';

  @override
  String get thingBlockedByCompletion => 'Already completed';

  @override
  String get thingBlockedByRecentRejection => 'Recently rejected';

  @override
  String get thingBlockedByDependency => 'Waiting for a requirement';

  @override
  String get quickThing => 'Speedy Thing';

  @override
  String get quickThingExplanation => 'Get a short thing to do right now';

  @override
  String get thingsThatCanBeDoneNow => 'Things that can be done right now';

  @override
  String get completionDates => 'Completion dates';

  @override
  String get add => 'Add';

  @override
  String completionsOf(Object date) {
    return 'Completions of $date';
  }

  @override
  String get selectCompletionTime => 'Select the completion time';

  @override
  String preferredGroups(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Preferred groups', one: 'Preferred group');
    return '$_temp0';
  }

  @override
  String get doYouWantToGetANewActiveThing => 'Do you want to get a new Thing to do?';

  @override
  String ofCalendar(Object timePeriod) {
    return 'Calendar $timePeriod';
  }

  @override
  String mustBeGreaterThan(Object min) {
    return 'Must be greater than $min';
  }

  @override
  String get filtersAndStats => 'Filters and stats';

  @override
  String get list => 'List';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarConfiguration => 'Calendar configuration';

  @override
  String get calendarConfigurationDescription => 'Select the time frames where you will be available to do Things';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get timeUntilAutomaticDeletionOfFinalizedThings => 'Move finished Things to the trash after';

  @override
  String get timeUntilPermanentDeletionOfDeletedThings => 'Permanently delete things after';

  @override
  String need(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Needs', one: 'Need');
    return '$_temp0';
  }

  @override
  String get needsLongDescription => 'Needs are the elements required to do a Thing.\nThey can be objects, people, places, weather conditions, etc.';

  @override
  String get needsDescription => 'What do you need to do this Thing?';

  @override
  String get addNeed => 'Add a need';

  @override
  String get noNeedsInGroup => 'No needs defined for this group yet';

  @override
  String get needAlreadyExists => 'A need with this name already exists';

  @override
  String deleteNeedConfirmation(String name) {
    return 'Are you sure you want to delete the need \"$name\"?';
  }

  @override
  String needUsedByThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This need is used by $count Things',
      one: 'This need is used by 1 Thing',
    );
    return '$_temp0';
  }

  @override
  String thingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Things', one: '1 Thing');
    return '$_temp0';
  }

  @override
  String metNeeds(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Covered needs', one: 'Covered need');
    return '$_temp0';
  }

  @override
  String get verificationEmailSent => 'Verification email sent';

  @override
  String get sendVerificationEmail => 'Send verification email';

  @override
  String get verifyEmailToAddMembers =>
      'Verify your email to see the people who allow you to add them. Open the link in the email, then come back here.';

  @override
  String get nobodyAllowsYouYet =>
      'Nobody has allowed you to add them yet. Ask the person to add your email in their settings, under \"People who can add me to groups\".';

  @override
  String get allowListDescription =>
      'Add the email of each person who may add you to their groups. Only these people can find you when they add members.';

  @override
  String get allowListTitle => 'People who can add me to groups';

  @override
  String get invalidEmail => 'Enter a complete email address, without accents or spaces';

  @override
  String get email => 'Email';

  @override
  String get couldNotSaveChange => 'Could not save the change. Check your connection and try again.';

  @override
  String get couldNotSendVerificationEmail => 'Could not send the verification email. Try again in a few minutes.';

  @override
  String get couldNotLoadPeopleWhoAllowYou => 'Could not load the people who allow you to add them. Check your connection and try again later.';

  @override
  String get verifyEmailToEditAllowList =>
      'Verify your email to choose who can add you to groups. The people you allow see this email, so it must be yours.';

  @override
  String get memberWithoutProfile => 'Has not opened the app since the last update';

  @override
  String tooManyMembersAddedAtOnce(int count) {
    return 'You can add at most $count people at once. Save, then add the others.';
  }

  @override
  String get memberDidNotAllowYou =>
      'Could not add one of these people: they have not allowed you to add them to groups. Ask them to add your email in their settings, under \"People who can add me to groups\".';

  @override
  String get couldNotDeleteGroup => 'Could not delete the whole group. It still exists with the Things that are left: delete it again to finish.';

  @override
  String deleteGroupWarning(String name, num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count Things', one: '1 Thing', zero: '0 Things');
    return 'Delete $name and its $_temp0 for good? You are its only member. Nobody can get them back, and your Things in other groups lose their dependencies on them.';
  }

  @override
  String groupHasOtherMembersNow(String name) {
    return '$name has other members now, so you cannot delete it. Leave it instead.';
  }

  @override
  String get couldNotLoadGroupFromServer => 'Could not load the group from the server. Check your connection and try again.';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished =>
      'Dependencies for this Thing which require the other Thing to be fully finished have been created, but those Things cannot be fully finished. Adjust these dependencies so that they only require the other Thing to be temporarily finished, or modify the other Thing to not be infinitely recurrent.';

  @override
  String get hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished =>
      'There are dependants on this Thing that require this Thing to be fully finished. Please change the dependants so that they only require this Thing to be temporarily finished, or adjust this Thing to not be infinitely recurrent.';

  @override
  String finishedStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'fullyFinished': 'Fully Finished',
      'temporallyFinished': 'Temporarily Finished',
      'other': 'Unknown Status',
    });
    return '$_temp0';
  }

  @override
  String get completionCriteria => 'Completion Criteria';

  @override
  String get nameOrDescriptionRequired => 'Name or description must be filled';

  @override
  String get circularDependenciesError => 'This Thing has circular dependencies';

  @override
  String get incompatibleDependenciesError => 'Dependencies require full completion from a Thing that can never be fully completed';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get nothingToSave => 'Nothing to save';

  @override
  String get allChangesSavedAutomatically => 'Changes to required Things are saved automatically';

  @override
  String get readiness => 'Readiness';

  @override
  String get completion => 'Completion';

  @override
  String get archive => 'Archive';

  @override
  String get timeRequired => 'Time Required';

  @override
  String get filters => 'Filters';

  @override
  String get filterByGroup => 'Filter by group';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortByUpdateDate => 'Recent';

  @override
  String get sortByPrioritization => 'Prioritization';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get userInformation => 'User Information';

  @override
  String get userId => 'User ID';

  @override
  String get noSessionOngoing => 'No session ongoing';

  @override
  String get whichGroupsToWorkOn => 'Which groups do you want to work on?';

  @override
  String get selectGroupsForSession => 'Select the groups you want to include in this session';

  @override
  String get continueText => 'Continue';

  @override
  String removeSomething(Object name) {
    return 'Remove $name';
  }

  @override
  String get whichNeedsAreCovered => 'Which needs are covered?';

  @override
  String get selectCoveredNeedsForSession => 'Select the needs that are currently covered';

  @override
  String get groupsAvoidanceType => 'How to treat non-selected groups';

  @override
  String get deprioritize => 'Deprioritize';

  @override
  String get deprioritizeGroupsTooltip => 'Non-selected groups will have reduced priority but may still appear';

  @override
  String get avoid => 'Avoid';

  @override
  String get avoidGroupsTooltip => 'Non-selected groups will only appear when no other Things are available';

  @override
  String get highlyAvoid => 'Highly Avoid';

  @override
  String get highlyAvoidGroupsTooltip => 'Non-selected groups will only appear when no other Things are available';

  @override
  String get completelyAvoid => 'Completely Avoid';

  @override
  String get completelyAvoidGroupsTooltip => 'Non-selected groups will never appear';

  @override
  String get couldNotFinish => 'I couldn\'t finish';

  @override
  String get updateRemainingTime => 'Set remaining time';

  @override
  String get thingDurationWillBeAdjustedForAllIterations => 'The duration of this Thing will be adjusted for all iterations';

  @override
  String get dontChange => 'Don\'t change';

  @override
  String get minimumImportanceRequired => 'Minimum importance required';

  @override
  String get minimumImportanceRequiredDescription => 'Only Things with at least this importance level will be recommended';

  @override
  String get selectMinimumImportance => 'What is the minimum importance level for this session?';

  @override
  String get anyImportance => 'Any importance';

  @override
  String get endSession => 'End session';

  @override
  String get areYouSureEndSession => 'Are you sure you want to end the session?';

  @override
  String removeActiveThingOnEndSessionQuestion(Object thingName) {
    return 'Do you also want to remove \"$thingName\" as your active Thing?';
  }

  @override
  String get startSessionWithShortTask => 'Start session with a short task';

  @override
  String get startSessionWithShortTaskDescription => 'Begin each session with a quick task to build momentum';

  @override
  String get motivationalMessageKeepGoing => 'Let\'s keep going!';

  @override
  String get motivationalMessageStart => 'It\'s time to get started!';

  @override
  String get sessionPlan => 'Session Plan';

  @override
  String get sessionPlanDescription => 'Here is the planing for your current session based on your preferences.';

  @override
  String get instanceNotConfiguredTitle => 'This instance is not configured';

  @override
  String get instanceNotConfiguredMissingProjectId =>
      'The build does not say which Firebase project it expects. Pass FIREBASE_PROJECT_ID with --dart-define (or --dart-define-from-file), with the id of your own Firebase project. See \"Instance values\" in things/README.md.';

  @override
  String instanceNotConfiguredProjectMismatch(String expected, String actual) {
    return 'The build expects the Firebase project \"$expected\", but firebase_options.dart points to \"$actual\". Run \"flutterfire configure --project=$expected\" in the things folder, or fix FIREBASE_PROJECT_ID. See \"Instance values\" in things/README.md.';
  }
}
