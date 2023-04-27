import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';

/// A guard/middleware that allows navigation only in debug mode.
class DebugGuard extends AutoRouteGuard {

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    // the navigation is paused until resolver.next() is called with either true to resume/continue navigation or false to abort navigation
    resolver.next(kDebugMode);
  }
}