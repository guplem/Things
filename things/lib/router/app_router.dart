import 'package:auto_route/auto_route.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/provider.dart';
import 'app_router.gr.dart';

// Command to regenerate routes:
// flutter pub run build_runner build --delete-conflicting-outputs
// or
// flutter packages pub run build_runner build --delete-conflicting-outputs
// Docs: https://github.com/Milad-Akarie/auto_route_library

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends $AppRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material(); //.cupertino, .adaptive ..etc

  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HubRoute.page, path: "/", guards: [AuthGuard()]),
        AutoRoute(page: GroupSelectorRoute.page, path: "/group/select", guards: [AuthGuard()]),
        AutoRoute(page: GroupDetailsRoute.page, path: "/group/:id", guards: [AuthGuard()]),
        AutoRoute(
          page: ThingDetailsRoute.page,
          path: "/thing/:group/:id",
          guards: [AuthGuard()],
          children: [
            AutoRoute(page: RejectionRoute.page, path: 'rejection', guards: [AuthGuard()]),
          ],
        ),
        AutoRoute(page: SettingsRoute.page, path: "/settings", guards: [AuthGuard()]),
        AutoRoute(page: AuthRoute.page, path: "/auth"), // It is required to have the route listed here in order to be usable by guards (like AuthGuard)
        AutoRoute(page: TrashRoute.page, path: "/trash", guards: [AuthGuard()]),
        // AutoRoute(page: HubRoute.page, path: '*'), // https://github.com/Milad-Akarie/auto_route_library#wildcards
      ];
}

class AuthGuard extends AutoRouteGuard {

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    // How to get the context in the guard https://stackoverflow.com/a/71532150/7927429:
    // final context = router.navigatorKey.currentContext;

    // the navigation is paused until resolver.next() is called with either true to resume/continue navigation or false to abort navigation

    bool userIsLogged = false;
    try {
      userIsLogged = LoggedUserProvider.instance.userIsLogged;
    } catch (e) {
      Debug.logWarning("AuthGuard: userIsLogged error: ${e.toString()}\nIt might be expected if the app is starting for the first time.\n");
    }

    if (userIsLogged) {
      // if user is authenticated we continue
      resolver.next(true);
      // Important: resolver.next() should only be called once.
    } else {
      // we redirect the user to our login page
      Debug.log("Authentication is required. Navigating to AuthRoute");
      router.push(AuthRoute(onResult: (didLogin) {
        if (didLogin) {
          Debug.logSuccess("Authentication successful");
        } else {
          Debug.log("Authentication unsuccessful", messageColor: ColorsConsole.yellow);
        }
        resolver.next(didLogin);
      }));
    }
  }
}
