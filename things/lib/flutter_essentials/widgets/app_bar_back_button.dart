import "package:flutter/material.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";

/// A custom back button for AppBars that handles navigation intelligently.
///
/// When pressed:
/// - If there's a route to pop, it pops the current route
/// - If this is the only page (can't pop), it navigates to the root "/"
///
/// This ensures users always have a way to navigate back or return home.
class AppBarBackButton extends StatelessWidget {
  const AppBarBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BackButton(onPressed: () => _handleBackNavigation());
  }

  /// Handles the back navigation logic.
  /// Pops if possible, otherwise navigates to the root route.
  void _handleBackNavigation() {
    final AppRouter router = AppRouter();

    // Check if we can pop (there's a previous route in the stack)
    if (router.canPop()) {
      router.maybePop();
    } else {
      // Navigate to root if we can't pop
      router.replaceAll([const HubRoute()]);
    }
  }
}
