import 'package:auto_route/auto_route.dart';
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
    AutoRoute(page: GroupSelectorRoute.page, path: "/group/select"),
    AutoRoute(page: GroupDetailsRoute.page, path: "/group/:id"),
    AutoRoute(
      page: ThingDetailsRoute.page,
      path: "/thing/:group/:id",
      children: [
        AutoRoute(page: RejectionRoute.page, path: 'rejection'),
      ],
    ),
    AutoRoute(page: SettingsRoute.page, path: "/settings"),
    AutoRoute(page: TrashRoute.page, path: "/trash"),
    AutoRoute(page: AuthRoute.page, path: "/"),
    AutoRoute(page: AuthRoute.page, path: '*'), // https://github.com/Milad-Akarie/auto_route_library#wildcards
  ];
}
