import "dart:async";

import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";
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

      if (user != null && user.id == userNotifier.value?.id) {
        if (scheduleNotifier.value.isEmpty || userNotifier.value?.activeThing != user.activeThing || userNotifier.value?.sessionDuration != user.sessionDuration || userNotifier.value?.sessionStart != user.sessionStart) {
          updateSchedule(user: userNotifier.value);
        }
      } else {
        scheduleNotifier.value = [];
      }

      // Assigning the new user. It notifies the listeners since it is a ValueNotifier
      if (user?.id != userNotifier.value?.id) {
        userNotifier.value = user;
        _setupLoggedUserStream(user);
        GroupRepository().setupStream();
        NeedRepository().setupStream();
      }
      Debug.logUpdate("User has been updated.");
    }
  }

  void _setupLoggedUserStream(UserFS? user) {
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

//#region Dependencies
  final ValueNotifier<Set<DependencyFS>> dependenciesNotifier = ValueNotifier<Set<DependencyFS>>({});

  Stream<Set<DependencyFS>> get dependenciesStream => _dependenciesStream;
  Stream<Set<DependencyFS>> _dependenciesStream = const Stream.empty();
  StreamSubscription<Set<DependencyFS>>? _dependenciesStreamSubscription;

  void setupDependenciesStream(Set<GroupFS>? groups) {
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

// TODO: Remove
  Set<String> get unmetNeedsIds => {...userNotifier.value!.unmetNeeds};

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsNotDeleted => ThingRepository().dataNotifiers.value.where((element) => element.value.deletionDate == null).map((e) => e.value).toSet();

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsNotCompleted => PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false).toSet();

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsThatAreRequiredByAnyOtherThing => ThingFS.getThoseThatAreRequiredByOtherThings(
        allThings: ThingRepository().data,
        allDependencies: dependenciesNotifier.value,
      );
}
