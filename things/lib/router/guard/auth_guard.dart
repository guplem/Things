import "package:auto_route/auto_route.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/flutter_essentials/library.dart";

/// A guard/middleware that allows navigation only if the user is authenticated.
class AuthGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    // How to get the context in the guard https://stackoverflow.com/a/71532150/7927429:
    // final context = router.navigatorKey.currentContext;

    // the navigation is paused until resolver.next() is called with either true to resume/continue navigation or false to abort navigation

    bool userIsLogged = false;
    try {
      userIsLogged = LoggedUserService().userIsLogged;
    } catch (e) {
      Debug.logWarning(
        "AuthGuard: userIsLogged error: ${e.toString()}\nIt might be expected if the app is starting for the first time.\n",
        asAssertionInDevelopment: false,
      );
    }

    if (userIsLogged) {
      // if user is authenticated we continue
      resolver.next(true);
      // Important: resolver.next() should only be called once.
    } else {
      // we redirect the user to our login page
      Debug.log("Authentication is required. Navigating to AuthRoute");

      router.navigate(
        LoginRoute(
          onResult: (didLogin) {
            if (didLogin) {
              Debug.logSuccess("Guard Authentication successful");
            } else {
              Debug.log("Guard Authentication unsuccessful", messageColor: ColorsConsole.yellow);
            }
            resolver.next(didLogin);
            router.removeWhere((route) => route.name == LoginRoute.name);
          },
        ),
      );
    }
  }
}
