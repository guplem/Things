import "dart:async";

import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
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

      if (user?.id != userNotifier.value?.id) {
        Debug.logUpdate("A new user has been set: ${user?.toJson() ?? "null"}");
        // Assigning the new user. It notifies the listeners since it is a ValueNotifier
        userNotifier.value = user;

        _setupLoggedUserStream();

        GroupRepository().setupStream(
          shouldBeCleared: !userIsLogged,
          newStream: GroupRepository().groupsOfUser().stream(),
          afterChanges: (_, __, ___) => GroupRepository().updateDependantStreams(),
        );

        NeedRepository().setupStream(
          shouldBeCleared: !userIsLogged,
          // ignore: deprecated_member_use_from_same_package
          newStream: NeedRepository().fetchAll().stream(),
          afterChanges: (Set<String> added, Set<String> kept, Set<String> removed) => Debug.logUpdate("Needs: added: $added, kept: $kept, removed: $removed"),
        );
      }
    }
  }

  void _setupLoggedUserStream() {
    _userStreamSubscription?.cancel();

    if (userNotifier.value == null) {
      Debug.log("Clearing data of  logged user", signature: "🧹");
      _userStream = Stream.value(null);
      return;
    } else {
      Debug.log("Setting up stream of logged user", signature: "🔧");
    }

    _userStream = UserRepository().fetchLoggedUser().stream();
    _userStreamSubscription = _userStream.listen((UserFS? newUser) {
      Debug.logDownloaded("Fetched update of logged user via stream: ${newUser?.toJson() ?? "null"}");

      if (newUser != userNotifier.value) {
        setUser(newUser);
        if (newUser != null) {
          // TODO: Re-understand why this is necessary:
          // Seems unnecessary but it only updates the photoURL, email and displayName. If no changes on those are found, it does nothing.
          UserRepository().updateDatabaseWithFirebaseAuthUserData();

          DynamicTheme.instance.updateTheme(
            color: Color(newUser.colorSelected),
            themeMode: newUser.useLightMode == null ? ThemeMode.system : (newUser.useLightMode! ? ThemeMode.light : ThemeMode.dark),
            materialVersion: newUser.materialVersion,
          );
        }
      }
    });

    Debug.logDev("Stream of logged user has been set up");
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

// TODO: Remove
  Set<String> get unmetNeedsIds => {...userNotifier.value!.unmetNeeds};

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsNotDeleted => ThingRepository().dataNotifiers.value.where((element) => element.value.deletionDate == null).map((e) => e.value).toSet();

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsNotCompleted => PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false).toSet();

// TODO: Move to ThingRepository
  Set<ThingFS> get thingsThatAreRequiredByAnyOtherThing => ThingFS.getThoseThatAreRequiredByOtherThings(
        allThings: ThingRepository().data,
        allDependencies: DependencyRepository().data,
      );
}
