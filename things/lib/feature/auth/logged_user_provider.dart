import "dart:async";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/foundation.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";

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

  bool get userIsLogged => _user != null;

  Stream<QuerySnapshot<GroupFS>> _groupsStream = const Stream.empty();

  Stream<QuerySnapshot<GroupFS>> get groupsStream => _groupsStream;
  StreamSubscription<QuerySnapshot<GroupFS>>? _groupsStreamSubscription;

  List<GroupFS> get groups => [..._groups];
  List<GroupFS> _groups = [];

  void setAndNotifyIfUpdated(UserFS? user) {
    if (_user != user) {
      Debug.logUpdate("User has been updated. Notifying listeners.");
      _setupGroupsStream(user);
      _user = user;
      notifyListeners(); // This call tells the widgets that are listening to this model to rebuild.
    }
  }

  static void _setupGroupsStream(UserFS? user) {
    // Cancel previous stream subscription
    instance._groupsStreamSubscription?.cancel();
    // instance._groups = [];

    // Disable stream if user is null
    if (user == null) {
      instance._groupsStream = const Stream.empty();
      return;
    }

    // Setup new stream and subscription if user is not null
    instance._groupsStream = GroupFS.groupsOfUserStream(userId: user.id);
    instance._groupsStreamSubscription = instance._groupsStream.listen((data) {
      List<GroupFS> groupsFS = [];
      if (data.docs.isNotEmpty) {
        groupsFS = data.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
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
