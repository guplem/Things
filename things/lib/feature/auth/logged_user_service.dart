import "dart:async";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/dynamic_theme.dart";

class LoggedUserService {
  // Static private reference to the instance
  static LoggedUserService? _instance;

  // Singleton pattern
  factory LoggedUserService() => _instance ??= LoggedUserService._();

  // Private constructor
  LoggedUserService._();

//#region User
  final ValueNotifier<UserFS?> userNotifier = ValueNotifier<UserFS?>(null);

  bool get userIsLogged => userNotifier.value != null;

  Stream<UserFS?> _userStream = const Stream.empty();
  StreamSubscription<UserFS?>? _userStreamSubscription;

  void setUser(UserFS? user) {
    if (userNotifier.value != user) {
      Debug.logWarningIf(user?.id != FirebaseAuth.instance.currentUser?.uid, "Logged user set in provider is not the same as the one in FirebaseAuth. Logged user in provider: ${userNotifier.value?.id}, FirebaseAuth: ${FirebaseAuth.instance.currentUser?.uid}");

      if (user?.id != userNotifier.value?.id) {
        Debug.logUpdate("User streams have been updated");
        _setupUserStream(user);
        _setupGroupsStream(user);
        _setupNeedsStream();
      }

      if (user != null && user.id == userNotifier.value?.id) {
        if (scheduleNotifier.value.isEmpty || userNotifier.value?.activeThing != user.activeThing || userNotifier.value?.sessionDuration != user.sessionDuration || userNotifier.value?.sessionStart != user.sessionStart) {
          updateSchedule(user: userNotifier.value);
        }
      } else {
        scheduleNotifier.value = [];
      }

      // Assigning the new user. It notifies the listeners since it is a ValueNotifier
      userNotifier.value = user;
      Debug.logUpdate("User has been updated.");
    }
  }

  void _setupUserStream(UserFS? user) {
    _userStreamSubscription?.cancel();

    if (user == null) {
      _userStream = Stream.value(null);
      return;
    }

    _userStream = UserRepository().fetchLoggedUser().stream();
    _userStreamSubscription = _userStream.listen((UserFS? newUser) {
      Debug.logDownloaded("Fetched update of logged user via stream: ${newUser?.toJson() ?? "null"}");

      setUser(newUser);
      if (newUser != null) {
        // Seems unnecessary but it only updates the photoURL, email and displayName. If no changes on those are found, it does nothing.
        UserRepository().updateDatabaseWithFirebaseAuthUserData();

        DynamicTheme.instance.updateTheme(
          color: Color(newUser.colorSelected),
          themeMode: newUser.useLightMode == null ? ThemeMode.system : (newUser.useLightMode! ? ThemeMode.light : ThemeMode.dark),
          materialVersion: newUser.materialVersion,
        );
      }
    });
  }

//#endregion

//#region Schedule
  final ValueNotifier<List<ThingFS>> scheduleNotifier = ValueNotifier<List<ThingFS>>([]);

  void updateSchedule({Duration? remainingAvailableTime, DateTime? start, UserFS? user, Set<String>? avoidedGroups}) {
    start ??= DateTime.now();
    assert(user == null || remainingAvailableTime == null, "Either user or remainingAvailableTime must not be provided");
    assert(user != null || remainingAvailableTime != null, "Either user or remainingAvailableTime must be provided");
    remainingAvailableTime ??= user!.remainingAvailableTime(date: start);
    assert(user != null || avoidedGroups != null, "Either user or avoidedGroups must be provided");
    avoidedGroups ??= user!.avoidedGroups;

    scheduleNotifier.value = PrioritizationAlgorithm.getSchedule(
      avoidedGroups: avoidedGroups,
      endOfAvailableTime: start.add(remainingAvailableTime),
      start: start,
    );
  }

//#endregion

//#region Groups
  final ValueNotifier<Set<ValueNotifier<GroupFS>>> groupNotifiers = ValueNotifier<Set<ValueNotifier<GroupFS>>>({});

  Stream<Set<GroupFS>> get groupsStream => _groupsStream;
  Stream<Set<GroupFS>> _groupsStream = const Stream.empty();
  StreamSubscription<Set<GroupFS>>? _groupsStreamSubscription;

  void _setupGroupsStream(UserFS? user) {
    _groupsStreamSubscription?.cancel();

    if (user == null) {
      _groupsStream = Stream.value({});
      return;
    }

    _groupsStream = GroupRepository().groupsOfUser(userId: user.id).stream();
    _groupsStreamSubscription = _groupsStream.listen((groups) {
      Debug.logDev("Groups have been updated.");

      _setupThingsStream(groups);
      _setupDependenciesStream(groups);

      final Set<ValueNotifier<GroupFS>> newGroups = {};
      final Set<ValueNotifier<GroupFS>> groupsToMaintain = {};

      for (GroupFS group in groups) {
        final ValueNotifier<GroupFS>? existingGroup = groupNotifiers.value.firstWhereOrNull((element) => element.value.id == group.id);
        if (existingGroup != null) {
          // The group already exists in the list
          // We add it from the list of groups to maintain since it is still in use
          groupsToMaintain.add(existingGroup);
          if (existingGroup.value != group) {
            // The group has changed, so we update it
            existingGroup.value = group;
          }
        } else {
          // The group is new
          newGroups.add(ValueNotifier(group));
        }
      }

      // We remove the groups that are not in the new list and add the new ones
      if (newGroups.isNotEmpty || groupsToMaintain.length != groupNotifiers.value.length) {
        groupNotifiers.value = {...newGroups, ...groupsToMaintain};
      }
    });
  }

//#endregion

//#region Things
  final ValueNotifier<Set<ThingFS>> thingsNotifier = ValueNotifier<Set<ThingFS>>({});

  Set<ThingFS> get thingsNotDeleted => thingsNotifier.value.where((element) => element.deletionDate == null).toSet();

  Set<ThingFS> get thingsNotCompleted => PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false).toSet();

  Set<ThingFS> get thingsThatAreRequiredByAnyOtherThing => ThingFS.getThoseThatAreRequiredByOtherThings(
        allThings: thingsNotifier.value,
        allDependencies: dependenciesNotifier.value,
      );

  Stream<Set<ThingFS>> get thingsStream => _thingsStream;
  Stream<Set<ThingFS>> _thingsStream = const Stream.empty();
  StreamSubscription<Set<ThingFS>>? _thingsStreamSubscription;

  final Set<String> _thingsThatHaveBeenAlreadyProcessedForAutomaticActions = {};

  void _setupThingsStream(Set<GroupFS>? groups) {
    _thingsStreamSubscription?.cancel();

    if (groups == null || groups.isEmpty) {
      _thingsStream = Stream.value({});
      return;
    }

    final Set<List<String>> allRoutes = groups.map((group) => [group.id!]).toSet();
    _thingsStream = ThingRepository().fetchAllFromManyStream(parentDocumentIds: allRoutes);
    _thingsStreamSubscription = _thingsStream.listen((Set<ThingFS> data) {
      Debug.logDev("Things have been updated.");

      thingsNotifier.value = data;

      for (ThingFS thing in data) {
        if (!_thingsThatHaveBeenAlreadyProcessedForAutomaticActions.contains(thing.id) && thing.id != null) {
          _thingsThatHaveBeenAlreadyProcessedForAutomaticActions.add(thing.id!);

          thing.processThingDeletionStages(
            daysFromFinalizedUntilSoftDeleted: userNotifier.value!.daysUntilAutomaticDeletionOfFinalizedThings,
            daysFromSoftDeletedToPermanentlyDeleted: userNotifier.value!.daysUntilPermanentDeletionOfDeletedThings,
          );
        }
      }
    });
  }

//#endregion

//#region Dependencies
  final ValueNotifier<Set<DependencyFS>> dependenciesNotifier = ValueNotifier<Set<DependencyFS>>({});

  Stream<Set<DependencyFS>> get dependenciesStream => _dependenciesStream;
  Stream<Set<DependencyFS>> _dependenciesStream = const Stream.empty();
  StreamSubscription<Set<DependencyFS>>? _dependenciesStreamSubscription;

  void _setupDependenciesStream(Set<GroupFS>? groups) {
    _dependenciesStreamSubscription?.cancel();

    if (groups == null || groups.isEmpty) {
      _dependenciesStream = Stream.value({});
      return;
    }

    _dependenciesStream = DependencyRepository().dependenciesOfGroupsStream(groups: groups);
    _dependenciesStreamSubscription = _dependenciesStream.listen((Set<DependencyFS> data) {
      Debug.logDev("Dependencies have been updated.");
      dependenciesNotifier.value = data;
    });
  }

//#endregion

//#region Needs

  final ValueNotifier<Set<NeedFS>> needsNotifier = ValueNotifier<Set<NeedFS>>({});

  Set<String> get unmetNeedsIds => {...userNotifier.value!.unmetNeeds};

  Stream<Set<NeedFS>> get needsStream => _needsStream;
  Stream<Set<NeedFS>> _needsStream = const Stream.empty();
  StreamSubscription<Set<NeedFS>>? _needsStreamSubscription;

  void _setupNeedsStream() {
    _needsStreamSubscription?.cancel();

    _needsStream = NeedRepository().fetchAll().stream();
    _needsStreamSubscription = _needsStream.listen((Set<NeedFS> data) {
      Debug.logDev("Needs have been updated.");
      needsNotifier.value = data;
    });
  }

//#endregion
}
