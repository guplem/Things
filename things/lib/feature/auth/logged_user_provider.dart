import "dart:async";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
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

  /// Internal, private state of the provider.
  UserFS? _user;

  /// A way to share the state of the provider without allowing direct modifications.
  UserFS get user {
    assert(_user != null,
        "No LoggedUser in LoggedUserProvider. LoggedUser is null in provider."); // TODO: Change all "if(sth == null) throw Exception" to assert https://dart.dev/guides/language/language-tour#assert
    return _user!; // Should never be asked if null
  }

  // TODO: Remove the check of userIsLogged in most places thanks to the AuthGuard
  bool get userIsLogged => _user != null;

  Stream<DocumentSnapshot<UserFS>?> _userStream = const Stream.empty();

  Stream<DocumentSnapshot<UserFS>?> get userStream => _userStream;
  StreamSubscription<DocumentSnapshot<UserFS>?>? _userStreamSubscription;

  Stream<QuerySnapshot<GroupFS>?> _groupsStream = const Stream.empty();

  Stream<QuerySnapshot<GroupFS>?> get groupsStream => _groupsStream;
  StreamSubscription<QuerySnapshot<GroupFS>?>? _groupsStreamSubscription;

  List<GroupFS> get groups => [..._groups];
  List<GroupFS> _groups = [];

  void setAndNotifyIfUpdated(UserFS? user) {
    if (_user != user) {
      if (_user?.id != FirebaseAuth.instance.currentUser?.uid) {
        Debug.logError("Logged user set in provider is not the same as the one in FirebaseAuth. Logged user in provider: ${_user?.id}, FirebaseAuth: ${FirebaseAuth.instance.currentUser?.uid}");
      }

      Debug.logUpdate("User has been updated. Notifying listeners.");
      _setupGroupsStream(user);
      _setupUserStream(user == null);
      _user = user;
      notifyListeners(); // This call tells the widgets that are listening to this model to rebuild.
    }
  }

  void _setupUserStream(bool isNull) {
    // Cancel previous stream subscription
    instance._userStreamSubscription?.cancel();

    // Disable stream if user is null
    if (isNull) {
      instance._userStream = Stream.value(null);
      return;
    }

    // Setup new stream and subscription if user is not null
    instance._userStream = UserFS.loggedUserStream();
    instance._userStreamSubscription = instance._userStream.listen((data) {
      UserFS? userFS;
      if (data?.exists?? false) {
        userFS = data!.data() as UserFS;
        Debug.logSuccessDownload("Fetched update of logged user via stream: ${userFS.toJson()}");
      } else {
        UserFS.create(userId: FirebaseAuth.instance.currentUser!.uid);
      }
      setAndNotifyIfUpdated(userFS);
      if (userFS != null) {
        UserFS.saveLocalUpdatesOfLoggedUser();
        DynamicTheme.instance.updateTheme(
            color: Color(userFS.colorSelected),
            themeMode: userFS.useLightMode == null ? ThemeMode.system : (userFS.useLightMode! ? ThemeMode.light : ThemeMode.dark),
            materialVersion: userFS.materialVersion);
      }
    });
  }

  static void _setupGroupsStream(UserFS? user) {
    // Cancel previous stream subscription
    instance._groupsStreamSubscription?.cancel();
    // instance._groups = [];

    // Disable stream if user is null
    if (user == null) {
      instance._groupsStream = Stream.value(null);
      return;
    }

    // Setup new stream and subscription if user is not null
    instance._groupsStream = GroupFS.groupsOfUserStream(userId: user.id);
    instance._groupsStreamSubscription = instance._groupsStream.listen((data) {
      List<GroupFS> groupsFS = [];
      if (data?.docs.isNotEmpty ?? false) {
        groupsFS = data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
      }
      instance._groups = groupsFS;
    });
  }

  static bool hasAccessToGroup(String groupId) {
    if (instance._user == null) {
      Debug.logWarning("The user is null in LoggedUserProvider. Denied access to group '$groupId'.");
      return false;
    }
    if (instance.groups.isEmpty) Debug.logWarning("Groups stream is empty");
    return instance.groups.map((group) => group.id).contains(groupId);
  }

// FROM EXAMPLE: https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple#changenotifier
//
// /// The current total price of all items (assuming all items cost $42).
// int get totalPrice => _items.length * 42;
//
// /// Adds [item] to cart. This and [removeAll] are the only ways to modify the
// /// cart from the outside.
// void add(Item item) {
//   _items.add(item);
//   // This call tells the widgets that are listening to this model to rebuild.
//   notifyListeners();
// }
//
// /// Removes all items from the cart.
// void removeAll() {
//   _items.clear();
//   // This call tells the widgets that are listening to this model to rebuild.
//   notifyListeners();
// }
}
