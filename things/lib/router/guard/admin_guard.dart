import "package:auto_route/auto_route.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_fs.dart";

/// A guard/middleware that allows navigation only to specific users.
class AdminGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (LoggedUserService().userNotifier.value?.hasAdminAccess() ?? false) {
      resolver.next(true);
      // Important: resolver.next() should only be called once.
    } else {
      resolver.next(false);
    }
  }
}
