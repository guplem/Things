import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/utils/debug.dart';

/// A guard/middleware that allows navigation only if the user has access to the group
class AccessGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    // the navigation is paused until resolver.next() is called with either true to resume/continue navigation or false to abort navigation

    String parameterName = "groupId";
    String? groupId = resolver.route.pathParams.get(parameterName);

    if (groupId == null) {
      Debug.logError("The parameter '$parameterName' is null or non existent in the path to navigate to the route '${resolver.route.name}', which uses the $AccessGuard.");
      resolver.next(false);
      return;
    }

    bool hasAccess = LoggedUserProvider.hasAccessToGroup(groupId);

    if (!hasAccess) {
      router.push(const UnauthorizedRoute());
    }

    resolver.next(hasAccess);
  }
}
