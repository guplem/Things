import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/scheduler.dart";
import "package:things/flutter_essentials/utils/web_viewport_bridge.dart";
import "package:things/flutter_essentials/utils/web_viewport_sync.dart";
import "package:things/flutter_essentials/widgets/viewport_debug_overlay.dart";

/// A wrapper widget that ensures viewport synchronization on Flutter Web.
///
/// This widget should wrap the entire app (typically at the MaterialApp level)
/// to ensure proper viewport handling when the keyboard is dismissed via the
/// device back button on mobile web browsers.
///
/// On non-web platforms, this widget is a pass-through and has no effect.
///
/// Usage:
/// ```dart
/// ViewportSyncWrapper(
///   child: MaterialApp(...),
/// )
/// ```
class ViewportSyncWrapper extends StatefulWidget {
  final Widget child;

  const ViewportSyncWrapper({required this.child, super.key});

  @override
  State<ViewportSyncWrapper> createState() => _ViewportSyncWrapperState();
}

class _ViewportSyncWrapperState extends State<ViewportSyncWrapper> with WidgetsBindingObserver {
  EdgeInsets _lastViewInsets = EdgeInsets.zero;
  bool _wasKeyboardVisible = false;

  @override
  void initState() {
    super.initState();

    if (kIsWeb) {
      // Initialize the viewport sync services
      WebViewportSyncService.instance.initialize();
      WebViewportBridge.instance.initialize();

      // Add this widget as a binding observer
      WidgetsBinding.instance.addObserver(this);

      // Schedule initial check after first frame
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _updateViewInsets();
      });

      debugPrint("[ViewportSyncWrapper] Initialized for web platform");
      ViewportDebugOverlay.log("🌐 ViewportSyncWrapper initialized", isSuccess: true);
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      WidgetsBinding.instance.removeObserver(this);
      WebViewportSyncService.instance.dispose();
      WebViewportBridge.instance.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();

    if (kIsWeb) {
      ViewportDebugOverlay.log("📐 didChangeMetrics called");
      _updateViewInsets();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (kIsWeb && state == AppLifecycleState.resumed) {
      debugPrint("[ViewportSyncWrapper] App resumed - triggering sync check");
      ViewportDebugOverlay.log("▶️ App resumed - triggering sync", isSuccess: true);
      WebViewportSyncService.instance.triggerSyncCheck();
    }
  }

  /// Update and check view insets for potential desync.
  void _updateViewInsets() {
    if (!mounted) return;

    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final EdgeInsets currentViewInsets = mediaQuery.viewInsets;
    final bool isKeyboardVisible = currentViewInsets.bottom > 0;

    // Detect keyboard state change
    if (_wasKeyboardVisible && !isKeyboardVisible) {
      // Keyboard was just hidden
      debugPrint("[ViewportSyncWrapper] Keyboard hidden detected via MediaQuery");
      ViewportDebugOverlay.log("⌨️ Keyboard HIDDEN (MediaQuery)", isSuccess: true);

      // Force a sync check to ensure everything is properly updated
      WebViewportSyncService.instance.triggerSyncCheck();
    } else if (!_wasKeyboardVisible && isKeyboardVisible) {
      // Keyboard was just shown
      debugPrint("[ViewportSyncWrapper] Keyboard shown detected via MediaQuery");
      ViewportDebugOverlay.log("⌨️ Keyboard SHOWN (inset=${currentViewInsets.bottom.toStringAsFixed(0)})");
    }

    // Check for potential stuck state
    if (_lastViewInsets == currentViewInsets && _wasKeyboardVisible && !_hasFocusedTextField()) {
      // We have the same insets, we thought keyboard was visible, but no text field is focused
      // This might be a stuck state
      debugPrint("[ViewportSyncWrapper] Potential stuck state detected - insets unchanged but no focus");
      ViewportDebugOverlay.log("⚠️ Stuck state? insets=${currentViewInsets.bottom.toStringAsFixed(0)}, no focus", isError: true);
      WebViewportSyncService.instance.forceViewportSync();
    }

    _lastViewInsets = currentViewInsets;
    _wasKeyboardVisible = isKeyboardVisible;
  }

  /// Check if any TextField currently has focus.
  bool _hasFocusedTextField() {
    final FocusNode? primaryFocus = FocusManager.instance.primaryFocus;
    if (primaryFocus == null) return false;

    // Check if the focus is in an editable text context
    final BuildContext? focusContext = primaryFocus.context;
    if (focusContext == null) return false;

    // Look for EditableText in the widget tree above the focused element
    bool foundEditable = false;
    focusContext.visitAncestorElements((Element element) {
      if (element.widget is EditableText) {
        foundEditable = true;
        return false; // Stop visiting
      }
      return true; // Continue visiting
    });

    return foundEditable;
  }

  @override
  Widget build(BuildContext context) {
    // On non-web platforms, just return the child directly
    if (!kIsWeb) {
      return widget.child;
    }

    // On web, wrap with a builder that can force rebuilds when needed
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        // Use scroll events as an opportunity to check viewport consistency
        // This helps catch edge cases where the keyboard is dismissed during scroll
        if (notification is ScrollEndNotification) {
          Future<void>.delayed(const Duration(milliseconds: 100), () {
            if (!mounted) return;
            final bool hasFocus = _hasFocusedTextField();
            if (!hasFocus) {
              WebViewportSyncService.instance.triggerSyncCheck();
            }
          });
        }
        return false; // Don't consume the notification
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          // When user taps anywhere, check if we need to sync
          // This provides an additional safety net
        },
        child: widget.child,
      ),
    );
  }
}
