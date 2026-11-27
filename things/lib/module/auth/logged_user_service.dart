import "dart:async";

import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/theme_dynamic.dart";
import "package:things_core/things_core.dart" show CoreLog;
import "package:universal_io/io.dart";

class LoggedUserService {
  // Static private reference to the instance
  static LoggedUserService? _instance;

  // Singleton pattern
  factory LoggedUserService() => _instance ??= LoggedUserService._initialize();

  // Private constructor
  LoggedUserService._initialize() {
    _routeCoreWarningsToDebug();
    _initializeAuthenticationStream();
  }

  /// Sends the core package's warnings to [Debug.logWarning], so they assert in development like the app's own warnings.
  /// This singleton is the app's first one, in the app and in the tests, so this covers every later core call.
  static void _routeCoreWarningsToDebug() {
    CoreLog.onWarning = (String message, {required bool assertInDevelopment}) =>
        Debug.logWarning(message, asAssertionInDevelopment: assertInDevelopment);
  }

  /// Stream of the authentication state and user data provided by Firebase Auth
  late final Stream<User?> _authStream;

  /// Initializes the authentication stream and listens to changes in the authentication state
  void _initializeAuthenticationStream() {
    Stream<User?> userStream = const Stream.empty();
    try {
      // If no Firebase app is initialized (common during tests), avoid registering to the auth stream.
      if (Firebase.apps.isEmpty) {
        Debug.logDev("No Firebase apps found, skipping authentication stream initialization.");
        _authStream = userStream;
        return;
      }
      userStream = FirebaseAuth.instance.userChanges();
    } on FirebaseException catch (e) {
      // This is expected while running tests, this is why we check the Platform.environment.containsKey("FLUTTER_TEST") to know if it was thrown by a test
      Debug.logError("Error initializing authentication stream. ${e.message}", asException: !Platform.environment.containsKey("FLUTTER_TEST"));
    }
    _authStream = userStream;

    _authStream.listen((firebaseUser) {
      if (firebaseUser == null) {
        // If the user is not logged in
        setUser(null);
      } else {
        // If the user is logged in
        UserRepository().fetchFirebaseAuthLoggedUserFromDatabase().future<UserFS>().then((UserFS? user) async {
          // If the user is not in the database, it means it is a new user, so it is created
          user ??= await UserRepository().create();
          // Set in the service so it is available to the app and all streams are set up
          LoggedUserService().setUser(user);
          // Update the firestore database user to match the firebase authentication user data, just in case it has changed
          UserRepository().updateDatabaseWithFirebaseAuthUserData();
        });
      }
    });
  }

  //#region User
  final ValueNotifier<UserFS?> userNotifier = ValueNotifier<UserFS?>(null);

  bool get userIsLogged => userNotifier.value != null;

  Stream<UserFS?> _userStream = const Stream.empty();
  StreamSubscription<UserFS?>? _userStreamSubscription;

  void setUser(UserFS? user) {
    if (userNotifier.value != user) {
      Debug.logWarningIf(
        user?.id != FirebaseAuth.instance.currentUser?.uid,
        "Logged user set in provider is not the same as the one in FirebaseAuth. Logged user in provider: ${userNotifier.value?.id}, FirebaseAuth: ${FirebaseAuth.instance.currentUser?.uid}",
      );

      if (user != null) {
        // Other users cannot read the user document, so the member list and the email lookup read these public copies.
        unawaited(UserRepository().publishPublicData(user));
      }

      if (user != null &&
          (userNotifier.value?.colorSelected != user.colorSelected ||
              userNotifier.value?.useLightMode != user.useLightMode ||
              userNotifier.value?.materialVersion != user.materialVersion)) {
        ThemeDynamic.instance.updateTheme(
          color: Color(user.colorSelected),
          themeMode: user.useLightMode == null ? ThemeMode.system : (user.useLightMode! ? ThemeMode.light : ThemeMode.dark),
          materialVersion: user.materialVersion,
        );
      }

      if (user != null && user.id == userNotifier.value?.id) {
        // It is the same user but with different data
        if (scheduleNotifier.value.isEmpty ||
            userNotifier.value?.activeThing != user.activeThing ||
            userNotifier.value?.sessionDuration != user.sessionDuration ||
            userNotifier.value?.sessionStart != user.sessionStart) {
          updateSchedule(user: user);
        }
        userNotifier.value = user;
        Debug.logSuccess("A new version of the user has been set.");
      } else if (user?.id != userNotifier.value?.id) {
        // It is a new user or a null (no) user
        userNotifier.value = user;

        Debug.logSuccess("A new user has been set: ${user?.id ?? "null"}. Now ${user == null ? "clearing" : "setting up"} streams...");

        _setupLoggedUserStream();

        GroupRepository().setupStream(
          clearAndIgnoreNewStream: !userIsLogged,
          // ignore: deprecated_member_use_from_same_package
          newStream: userIsLogged ? GroupRepository().groupsOfUser().stream() : Stream.value({}),
          afterChanges: (_, _, _) => GroupRepository().updateDependantStreams(clearAndIgnoreNewStream: !userIsLogged),
        );

        if (!userIsLogged) {
          scheduleNotifier.value = [];
          Debug.logDev("Finished clearing user");
        } else {
          Debug.logDev("Finished setting up user");
        }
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

      // ignore: deprecated_member_use_from_same_package
      _userStream = UserRepository().fetchLoggedUser().stream();
      _userStreamSubscription = _userStream.listen((UserFS? newUser) {
        Debug.logDownloaded("Fetched update of logged user via stream (user is ${newUser == null ? "null" : "present"})");
        setUser(newUser);
      });
    }

    Debug.logSuccess("Stream of logged user has been set up");
  }

  //#endregion

  //#region Schedule
  final ValueNotifier<List<ThingFS>> scheduleNotifier = ValueNotifier<List<ThingFS>>([]);

  void updateSchedule({Duration? remainingAvailableTime, DateTime? start, UserFS? user, Set<String>? avoidedGroups}) {
    Debug.logDev("Updating schedule");

    start ??= DateTime.now();
    assert(user == null || remainingAvailableTime == null, "Either user or remainingAvailableTime must not be provided");
    assert(user != null || remainingAvailableTime != null, "Either user or remainingAvailableTime must be provided");
    remainingAvailableTime ??= user!.getRemainingSessionTime(date: start);
    assert(user != null || avoidedGroups != null, "Either user or avoidedGroups must be provided");
    avoidedGroups ??= user!.avoidedGroups;

    scheduleNotifier.value = PrioritizationAlgorithm.getSchedule(
      avoidedGroups: avoidedGroups,
      endOfAvailableTime: start.add(remainingAvailableTime),
      start: start,
      unmetNeeds: user?.unmetNeeds,
    );
  }
}

//#endregion
