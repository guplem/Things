import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/router/guards/access_guard.dart';
import 'package:things/router/guards/auth_guard.dart';
import 'package:things/router/guards/debug_guard.dart';
import 'package:things/theme/m3_demo/main.dart';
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
        AutoRoute(page: GroupSelectorRoute.page, path: "/group/select", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(page: GroupDetailsRoute.page, path: "/group/:groupId", guards: [AuthGuard(), AccessGuard()]),
        AutoRoute(
          page: ThingDetailsRoute.page,
          path: "/thing/:groupId/:thingId",
          guards: [AuthGuard(), AccessGuard()],
          children: [
            AutoRoute(page: RejectionRoute.page, path: 'rejection', guards: [AuthGuard(), AccessGuard()]),
          ],
        ),
        AutoRoute(page: SettingsRoute.page, path: "/settings", guards: [AuthGuard()]),
        AutoRoute(page: AuthRoute.page, path: "/auth"), // It is required to have the route listed here in order to be usable by guards (like AuthGuard)
        AutoRoute(page: TrashRoute.page, path: "/trash", guards: [AuthGuard()]),
        AutoRoute(page: SandboxRoute.page, path: "/sandbox", guards: [DebugGuard()]),
        AutoRoute(page: Material3DemoRoute.page, path: "/m3demo", guards: [DebugGuard()]),
        AutoRoute(page: UnauthorizedRoute.page, path: "/unauthorized", guards: [DebugGuard()]),
        AutoRoute(page: PageNotFoundRoute.page, path: '*'), // https://github.com/Milad-Akarie/auto_route_library#wildcards
      ];
}
