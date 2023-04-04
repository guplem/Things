import 'package:auto_route/auto_route.dart';
import 'package:things/feature/trash/trash_screen.dart';
import 'app_router.gr.dart';

// Command to regenerate routes:
// flutter pub run build_runner build --delete-conflicting-outputs
// or
// flutter packages pub run build_runner build --delete-conflicting-outputs
// Docs: https://github.com/Milad-Akarie/auto_route_library

@AutoRouterConfig()
class AppRouter extends $AppRouter {

  @override
  RouteType get defaultRouteType => const RouteType.material(); //.cupertino, .adaptive ..etc

  @override
  final List<AutoRoute> routes = [
    AutoRoute(page: AuthGate.page, path: "/"),
    AutoRoute(page: GroupDetailsRoute.page, path: "/group/:id"),
    AutoRoute(page: GroupSelectorRoute.page, path: "/group-selection"),
    AutoRoute(page: RejectionRoute.page, path: "/thing/:id/rejection"),
    AutoRoute(page: SettingsRoute.page, path: "/settings"),
    AutoRoute(page: ThingDetailsRoute.page, path: "/thing/:id"),
    AutoRoute(page: TrashRoute.page, path: "/trash"),
    AutoRoute(page: AuthGate.page, path: '*'), // https://github.com/Milad-Akarie/auto_route_library#wildcards
  ];
}
