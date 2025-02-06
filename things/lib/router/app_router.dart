import "package:auto_route/auto_route.dart";
import "package:flutter/widgets.dart";
import "package:things/router/guards/access_guard.dart";
import "package:things/router/guards/auth_guard.dart";
import "package:things/router/guards/debug_guard.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/router/guards/admin_guard.dart";

// Command to regenerate routes:
// dart run build_runner build --delete-conflicting-outputs
// or
// flutter packages pub run build_runner build --delete-conflicting-outputs
// Docs: https://github.com/Milad-Akarie/auto_route_library

@AutoRouterConfig(replaceInRouteName: "Screen,Route")
class AppRouter extends $AppRouter /*implements AutoRouteGuard*/ {
  @override
  RouteType get defaultRouteType => const RouteType.material(); //.cupertino, .adaptive ..etc

  BuildContext? get context => super.navigatorKey.currentContext;

  factory AppRouter() => _instance;

  static final AppRouter _instance = AppRouter.internal(GlobalKey<NavigatorState>());

  AppRouter.internal(GlobalKey<NavigatorState> navigatorKey) : super(navigatorKey: navigatorKey);

  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: HubRoute.page, path: "/", guards: [AuthGuard()]),
        AutoRoute(page: ThingsOfGroupRoute.page, path: "/group/:groupId/things", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(page: GroupRoute.page, path: "/group/:groupId", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(page: ThingRoute.page, path: "/thing/:groupId/:thingId", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(page: ThingsRoute.page, path: "/things", guards: [AuthGuard()]),
        AutoRoute(page: SearchRoute.page, path: "/things-search", guards: [AuthGuard()]),
        AutoRoute(page: CalendarConfigurationRoute.page, path: "/calendar-configuration", guards: [AuthGuard()]),
        AutoRoute(page: RejectionRoute.page, path: "/reject-thing/:groupId/:thingId", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(page: SettingsRoute.page, path: "/settings", guards: [AuthGuard()]),
        AutoRoute(page: AuthRoute.page, path: "/auth"), // It is required to have the route listed here in order to be usable by guards (like AuthGuard)
        AutoRoute(page: TrashRoute.page, path: "/trash", guards: [AuthGuard()]),
        AutoRoute(page: NeedsRoute.page, path: "/needs", guards: [AuthGuard(), AdminGuard()]),
        AutoRoute(page: SandboxRoute.page, path: "/sandbox", guards: [DebugGuard()]),
        AutoRoute(page: Material3DemoRoute.page, path: "/m3demo", guards: [DebugGuard()]),
        AutoRoute(page: UnauthorizedRoute.page, path: "/unauthorized", guards: [DebugGuard()]),
        AutoRoute(page: LogoutRoute.page, path: "/logout"),
        AutoRoute(page: PageNotFoundRoute.page, path: "*"), // https://github.com/Milad-Akarie/auto_route_library#wildcards
      ];
}
