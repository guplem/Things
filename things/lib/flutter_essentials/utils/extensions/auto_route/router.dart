import "package:auto_route/auto_route.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";
import "package:things/flutter_essentials/library.dart";

extension StackRouterExtensions on StackRouter {
  void popUntilPoppedRouteWithName(String routeName) {
    bool pagePopped = false;
    popUntil((Route route) {
      bool wasPopped = pagePopped;
      pagePopped = route.settings.name == routeName;
      return wasPopped;
    });
  }

  void maybePopOnNextFrame<T extends Object?>([T? result]) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      Debug.log("maybePopOnNextFrame: $result");
      maybePop(result);
    });
  }
}
