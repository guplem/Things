import 'package:flutter/foundation.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/utils/debug.dart';

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
// Provider.of<X> vs. Consumer<X> https://stackoverflow.com/a/58774889/7927429
class LoggedUserProvider extends ChangeNotifier {

  LoggedUserProvider() {
    instance = this; // Singleton pattern
  }

  static late final LoggedUserProvider instance; // Singleton pattern

  /// Internal, private state of the provider.
  UserFS? _user;

  /// A way to share the state of the provider without allowing direct modifications.
  UserFS get user {
    assert(_user != null,
        'No LoggedUser in LoggedUserProvider. LoggedUser is null in provider.'); // TODO: Change all "if(sth == null) throw Exception" to assert https://dart.dev/guides/language/language-tour#assert
    return _user!; // Should never be asked if null
  }

  bool get userIsLogged => _user != null;

  void setAndNotifyIfUpdated(UserFS? user) {
    if (_user != user) {
      Debug.logUpdate("User has been updated. Notifying listeners.");
      _user = user;

      notifyListeners(); // This call tells the widgets that are listening to this model to rebuild.
    } else {
      // Debug.logDev("User has not been updated.", signature: "👤 ");
    }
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
