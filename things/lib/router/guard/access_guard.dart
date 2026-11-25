import "package:auto_route/auto_route.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/flutter_essentials/library.dart";

/// A guard/middleware that allows navigation only if the user has access to the group
class AccessGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    // the navigation is paused until resolver.next() is called with either true to resume/continue navigation or false to abort navigation

    String parameterName = "groupId";
    String? groupId = resolver.route.params.get(parameterName);

    if (groupId == null) {
      String params = "";
      resolver.route.params.rawMap.forEach((key, value) => params += "\n - $key: $value");
      Debug.logError(
        "The parameter '$parameterName' is null or non existent in the path to navigate to the route '${resolver.route.name}', which uses the $AccessGuard.\nParams were (${resolver.route.params.rawMap.length}): $params",
      );
      resolver.next(false);
      return;
    }

    bool hasAccess = await GroupRepository().loggedUserHasAccessTo(groupId);

    if (!hasAccess) {
      Debug.log("User does not have access to the group with ID: $groupId");
      router.navigate(const UnauthorizedRoute());
    }

    resolver.next(hasAccess);
  }
}
