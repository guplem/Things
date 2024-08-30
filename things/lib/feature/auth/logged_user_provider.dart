import "dart:async";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/dynamic_theme.dart";

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
// getProvider<X> vs. Consumer<X> https://stackoverflow.com/a/58774889/7927429
class LoggedUserProvider extends ChangeNotifier {
  LoggedUserProvider() {
    instance = this; // Singleton pattern
  }

  /// Recommended to use this when notifications about updates are not required instead of using getProvider<LoggedUserProvider>(context, listen: false). Reason: avoid over use of context
  static late final LoggedUserProvider instance; // Singleton pattern

  void setAndNotifyIfUpdated(UserFS? user) {
    if (_user != user) {
      Debug.logWarning(user?.id != FirebaseAuth.instance.currentUser?.uid, "Logged user set in provider is not the same as the one in FirebaseAuth. Logged user in provider: ${_user?.id}, FirebaseAuth: ${FirebaseAuth.instance.currentUser?.uid}");

      if (user?.id != _user?.id) {
        Debug.logUpdate("User streams have been updated");
        _setupUserStream(user);
        _setupGroupsStream(user);
      }

      // The user must be the same (same ID) in order to have the schedule working properly with the streams of dependencies, groups, things, ...
      if (user != null && user.id == _user?.id) {
        if (_schedule == null || _user?.activeThing != user.activeThing || _user?.sessionDuration != user.sessionDuration || _user?.sessionStart != user.sessionStart) {
          updateSchedule(user: _user, notify: true); // "Notify" was "false" before but idk why...
        }
      } else {
        _schedule = null;
      }

      _user = user;
      Debug.logUpdate("User has been updated. Notifying listeners.");
      notifyListeners(); // This call tells the widgets that are listening to this model to rebuild.
    }
  }

  static bool hasAccessToGroup(String groupId) {
    Debug.logWarning(instance._user == null, "The user is null in LoggedUserProvider. Denied access to group '$groupId'.");
    Debug.logWarning(instance.groups.isEmpty, "Groups stream is empty");
    return instance.groups.map((group) => group.id).contains(groupId);
  }

  void updateSchedule({Duration? remainingAvailableTime, DateTime? start, bool notify = true, UserFS? user, Set<String>? avoidedGroups}) {
    start ??= DateTime.now();
    assert(user == null || remainingAvailableTime == null, "Either user or remainingAvailableTime must not be provided");
    assert(user != null || remainingAvailableTime != null, "Either user or remainingAvailableTime must be provided");
    remainingAvailableTime ??= user!.remainingAvailableTime(date: start); // If user is null, remainingAvailableTime must not be null
    assert(user != null || avoidedGroups != null, "Either user or avoidedGroups must be provided");
    avoidedGroups ??= user!.avoidedGroups;
    _schedule = PrioritizationAlgorithm.getSchedule(avoidedGroups: avoidedGroups, endOfAvailableTime: start.add(remainingAvailableTime), start: start);
    if (notify) notifyListeners();
  }

// ----------------------------------- //
// ------------- STREAMS ------------- //
// ----------------------------------- //

//#region User + User Stream

  /// Internal, private state of the provider.
  UserFS? _user;

  /// A way to share the state of the provider without allowing direct modifications.
  UserFS get user {
    if (_user == null) Debug.logError("No LoggedUser in LoggedUserProvider. LoggedUser is null in provider.");
    return _user!; // Should never be asked if null
  }

  bool get userIsLogged => _user != null;

  List<ThingFS> get schedule => [...(_schedule ?? [])];
  List<ThingFS>? _schedule;

  bool get scheduleSet => _schedule != null;

  Stream<UserFS?> get userStream => _userStream;
  Stream<UserFS?> _userStream = const Stream.empty();
  StreamSubscription<UserFS?>? _userStreamSubscription;

  void _setupUserStream(UserFS? user) {
    // Cancel previous stream subscription
    instance._userStreamSubscription?.cancel();

    // Disable stream if user is null
    if (user == null) {
      instance._userStream = Stream.value(null);
      return;
    }

    // Setup new stream and subscription if user is not null
    instance._userStream = UserRepository().fetchLoggedUser().stream();
    instance._userStreamSubscription = instance._userStream.listen((UserFS? newUser) {
      Debug.logSuccessDownload("Fetched update of logged user via stream: ${newUser?.toJson() ?? "null"}");

      setAndNotifyIfUpdated(newUser);
      if (newUser != null) {
        UserRepository().updateDatabaseWithFirebaseAuthUserData();
        DynamicTheme.instance.updateTheme(color: Color(newUser.colorSelected), themeMode: newUser.useLightMode == null ? ThemeMode.system : (newUser.useLightMode! ? ThemeMode.light : ThemeMode.dark), materialVersion: newUser.materialVersion);
      }
    });
  }

//#endregion

//#region Groups + Groups Stream

  Set<GroupFS> get groups => {..._groups};
  Set<GroupFS> _groups = {};

  Stream<Set<GroupFS>> get groupsStream => _groupsStream;
  Stream<Set<GroupFS>> _groupsStream = const Stream.empty();
  StreamSubscription<Set<GroupFS>>? _groupsStreamSubscription;

  Set<GroupFS> get avoidedGroups => {..._groups.where((element) => avoidedGroupsIds.contains(element.id))};

  Set<String> get avoidedGroupsIds => {...user.avoidedGroups};

  void _setupGroupsStream(UserFS? user) {
    // Cancel previous stream subscription
    _groupsStreamSubscription?.cancel();

    // Disable stream if user is null
    if (user == null) {
      _groupsStream = Stream.value({});
      return;
    }

    // Setup new stream and subscription if user is not null
    _groupsStream = GroupRepository().groupsOfUser(userId: user.id).stream();
    _groupsStreamSubscription = _groupsStream.listen((groups) {
      if (groups.length != _groups.length || groups.any((element) => !_groups.contains(element))) {
        Debug.logDev("Groups have been updated. Notifying listeners.");
        _setupThingsStream(groups);
        _setupDependenciesStream(groups);
        notifyListeners();
      }
      _groups = groups;
    });
  }

//#endregion

//#region Things + Things Stream

  Stream<Set<ThingFS>> get thingsStream => _thingsStream;
  Stream<Set<ThingFS>> _thingsStream = const Stream.empty();
  StreamSubscription<Set<ThingFS>>? _thingsStreamSubscription;

  /// All things
  Set<ThingFS> get things => {..._things};
  Set<ThingFS> _things = {};

  Set<ThingFS> get thingsNotDeleted => things.where((element) => element.deletionDate == null).toSet();

  Set<ThingFS> get thingsNotCompleted => PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false).toSet();

  Set<ThingFS> get thingsThatAreRequiredByAnyOtherThing => ThingFS.getThoseThatAreRequiredByOtherThings(allThings: things, allDependencies: dependencies);

  // The idea being that it will reset on every session. To avoid loops. Automatic action re-triggers the stream and the stream re-triggers the automatic action and so on.
  final Set<String> _thingsThatHaveBeenAlreadyProcessedForAutomaticActions = {};

  void _setupThingsStream(Set<GroupFS>? groups) {
    // Cancel previous stream subscription
    _thingsStreamSubscription?.cancel();

    // Disable stream if groups is null
    if (groups == null || groups.isEmpty) {
      _thingsStream = Stream.value({});
      return;
    }

    // Setup new stream and subscription if groups is not null
    final Set<List<String>> allRoutes = groups.map((group) => [group.id!]).toSet();
    _thingsStream = ThingRepository().fetchAllFromManyStream(parentDocumentIds: allRoutes);
    _thingsStreamSubscription = _thingsStream.listen((Set<ThingFS> data) {
      Debug.logDev("Things have been updated. Notifying listeners.");

      _things = data;

      for (ThingFS thing in data) {
        if (!_thingsThatHaveBeenAlreadyProcessedForAutomaticActions.contains(thing.id) && thing.id != null) {
          _thingsThatHaveBeenAlreadyProcessedForAutomaticActions.add(thing.id!);

          thing.processThingDeletionStages(
            daysFromFinalizedUntilSoftDeleted: user.daysUntilAutomaticDeletionOfFinalizedThings,
            daysFromSoftDeletedToPermanentlyDeleted: user.daysUntilPermanentDeletionOfDeletedThings,
          );
        }
      }

    });
  }

//#endregion

//#region Dependencies Stream

  Stream<Set<DependencyFS>> get dependenciesStream => _dependenciesStream;
  Stream<Set<DependencyFS>> _dependenciesStream = const Stream.empty();
  StreamSubscription<Set<DependencyFS>>? _dependenciesStreamSubscription;

  Set<DependencyFS> get dependencies => {..._dependencies};
  Set<DependencyFS> _dependencies = {};

  void _setupDependenciesStream(Set<GroupFS>? groups) {
    // Cancel previous stream subscription
    _dependenciesStreamSubscription?.cancel();

    // Disable stream if groups is null
    if (groups == null || groups.isEmpty) {
      _dependenciesStream = Stream.value({});
      return;
    }

    // Setup new stream and subscription if groups is not null
    _dependenciesStream = DependencyRepository().dependenciesOfGroupsStream(groups: groups);
    _dependenciesStreamSubscription = _dependenciesStream.listen((Set<DependencyFS> data) {
      _dependencies = data;
    });
  }

//#endregion
}
