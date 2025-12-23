// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import "dart:async";
import "dart:html" as html;
import "dart:js" as js;

import "package:flutter/widgets.dart";
import "package:things/flutter_essentials/utils/web_viewport_sync.dart";
import "package:things/flutter_essentials/widgets/viewport_debug_overlay.dart";

/// Web-specific implementation for viewport synchronization.
///
/// This class sets up JavaScript event listeners to detect when the keyboard
/// is dismissed via the back button and triggers Flutter's viewport sync.
class WebViewportBridge {
  WebViewportBridge._internal();

  static final WebViewportBridge _instance = WebViewportBridge._internal();
  static WebViewportBridge get instance => _instance;

  bool _initialized = false;
  html.VisualViewport? _visualViewport;
  double _lastViewportHeight = 0.0;
  Timer? _resizeDebounceTimer;

  /// Initialize the web viewport bridge.
  /// This sets up JavaScript event listeners for viewport changes.
  void initialize() {
    if (_initialized) return;
    _initialized = true;

    _setupVisualViewportListener();
    _setupBackButtonListener();
    _injectBlurEnforcer();

    debugPrint("[WebViewportBridge] Initialized JavaScript bridge");
    ViewportDebugOverlay.log("🌉 JS Bridge initialized", isSuccess: true);
  }

  /// Set up listener for visualViewport resize events.
  void _setupVisualViewportListener() {
    _visualViewport = html.window.visualViewport;

    if (_visualViewport != null) {
      _lastViewportHeight = _visualViewport!.height?.toDouble() ?? 0.0;

      _visualViewport!.addEventListener("resize", _onVisualViewportResize);

      debugPrint("[WebViewportBridge] Visual viewport listener attached. Initial height: $_lastViewportHeight");
      ViewportDebugOverlay.log("📏 visualViewport attached, h=${_lastViewportHeight.toStringAsFixed(0)}");
    } else {
      debugPrint("[WebViewportBridge] Warning: visualViewport API not available");
      ViewportDebugOverlay.log("⚠️ visualViewport API NOT available!", isError: true);

      // Fallback to window resize
      html.window.addEventListener("resize", _onWindowResize);
    }
  }

  /// Handle visualViewport resize events.
  void _onVisualViewportResize(html.Event event) {
    final double newHeight = _visualViewport?.height?.toDouble() ?? 0.0;
    final double heightDifference = newHeight - _lastViewportHeight;

    debugPrint("[WebViewportBridge] Viewport resize detected. Old: $_lastViewportHeight, New: $newHeight, Diff: $heightDifference");
    ViewportDebugOverlay.log(
      "📐 JS resize: ${_lastViewportHeight.toStringAsFixed(0)} → ${newHeight.toStringAsFixed(0)} (Δ${heightDifference.toStringAsFixed(0)})",
    );

    // Significant height increase indicates keyboard dismissal
    // Typical keyboard heights are 200-400 pixels
    if (heightDifference > 100) {
      debugPrint("[WebViewportBridge] Detected keyboard dismissal (height increased by $heightDifference)");
      ViewportDebugOverlay.log("🎹 JS: Keyboard DISMISSED! (Δ${heightDifference.toStringAsFixed(0)})", isSuccess: true);
      _handleKeyboardDismissal();
    } else if (heightDifference < -100) {
      ViewportDebugOverlay.log("🎹 JS: Keyboard OPENED? (Δ${heightDifference.toStringAsFixed(0)})");
    }

    _lastViewportHeight = newHeight;
  }

  /// Handle window resize events (fallback).
  void _onWindowResize(html.Event event) {
    // Debounce resize events
    _resizeDebounceTimer?.cancel();
    _resizeDebounceTimer = Timer(const Duration(milliseconds: 150), () {
      debugPrint("[WebViewportBridge] Window resize detected (fallback)");
      ViewportDebugOverlay.log("📐 Window resize (fallback)");
      WebViewportSyncService.instance.triggerSyncCheck();
    });
  }

  /// Set up listener for the browser back button / history changes.
  void _setupBackButtonListener() {
    // Listen for popstate events which can indicate back button press
    html.window.addEventListener("popstate", (html.Event event) {
      debugPrint("[WebViewportBridge] Popstate event detected");
      ViewportDebugOverlay.log("🔙 BACK BUTTON (popstate) detected!", isSuccess: true);
      _handleKeyboardDismissal();
    });

    // Also listen for focus loss on the document
    html.document.addEventListener("focusout", (html.Event event) {
      // Delay to allow focus to potentially move to another element
      Timer(const Duration(milliseconds: 50), () {
        final html.Element? activeElement = html.document.activeElement;
        final bool isInputFocused = activeElement?.tagName.toLowerCase() == "input" || activeElement?.tagName.toLowerCase() == "textarea";

        if (!isInputFocused) {
          debugPrint("[WebViewportBridge] Focus lost from input element");
          ViewportDebugOverlay.log("👆 DOM focusout (not on input)");
          WebViewportSyncService.instance.triggerSyncCheck();
        }
      });
    });

    ViewportDebugOverlay.log("🔙 Back button listener attached");
  }

  /// Handle keyboard dismissal event.
  void _handleKeyboardDismissal() {
    ViewportDebugOverlay.log("🎹 Handling keyboard dismissal...");

    // Force blur on any active input element
    _forceBlurActiveElement();

    // Trigger sync check with staggered delays for race condition handling
    Timer(const Duration(milliseconds: 50), () {
      ViewportDebugOverlay.log("  → 50ms: triggerSyncCheck");
      WebViewportSyncService.instance.triggerSyncCheck();
    });

    Timer(const Duration(milliseconds: 150), () {
      ViewportDebugOverlay.log("  → 150ms: triggerSyncCheck");
      WebViewportSyncService.instance.triggerSyncCheck();
    });

    Timer(const Duration(milliseconds: 300), () {
      ViewportDebugOverlay.log("  → 300ms: forceViewportSync");
      WebViewportSyncService.instance.forceViewportSync();
    });

    // Dispatch resize event to wake up Flutter engine
    _dispatchResizeEvent();
  }

  /// Force blur on the currently active element.
  void _forceBlurActiveElement() {
    final html.Element? activeElement = html.document.activeElement;
    if (activeElement != null) {
      ViewportDebugOverlay.log("  → Blurring: ${activeElement.tagName}");
      try {
        // Check if it's an input or textarea element
        if (activeElement is html.InputElement) {
          activeElement.blur();
          debugPrint("[WebViewportBridge] Blurred active InputElement");
        } else if (activeElement is html.TextAreaElement) {
          activeElement.blur();
          debugPrint("[WebViewportBridge] Blurred active TextAreaElement");
        } else {
          // Try to blur via JavaScript for Shadow DOM elements
          js.context.callMethod("eval", ["document.activeElement && document.activeElement.blur && document.activeElement.blur()"]);
          debugPrint("[WebViewportBridge] Attempted JavaScript blur on active element");
        }
      } catch (e) {
        debugPrint("[WebViewportBridge] Error blurring active element: $e");
      }
    }
  }

  /// Dispatch a resize event to the window.
  void _dispatchResizeEvent() {
    try {
      // Create and dispatch resize event
      final html.Event resizeEvent = html.Event("resize");
      html.window.dispatchEvent(resizeEvent);
      debugPrint("[WebViewportBridge] Dispatched resize event");

      // Also dispatch with delays
      Timer(const Duration(milliseconds: 100), () {
        html.window.dispatchEvent(html.Event("resize"));
      });

      Timer(const Duration(milliseconds: 250), () {
        html.window.dispatchEvent(html.Event("resize"));
      });
    } catch (e) {
      debugPrint("[WebViewportBridge] Error dispatching resize event: $e");
    }
  }

  /// Inject a blur enforcer script that runs continuously.
  void _injectBlurEnforcer() {
    try {
      js.context.callMethod("eval", [
        """
        (function() {
          if (window.__flutterBlurEnforcerInitialized) return;
          window.__flutterBlurEnforcerInitialized = true;
          
          var lastViewportHeight = window.visualViewport ? window.visualViewport.height : window.innerHeight;
          
          function checkViewport() {
            var currentHeight = window.visualViewport ? window.visualViewport.height : window.innerHeight;
            var diff = currentHeight - lastViewportHeight;
            
            // If height increased significantly (keyboard hidden)
            if (diff > 100) {
              console.log('[BlurEnforcer] Detected keyboard hide. Diff: ' + diff);
              
              // Blur active element
              if (document.activeElement && document.activeElement.blur) {
                document.activeElement.blur();
              }
              
              // Dispatch resize events
              setTimeout(function() { window.dispatchEvent(new Event('resize')); }, 50);
              setTimeout(function() { window.dispatchEvent(new Event('resize')); }, 150);
              setTimeout(function() { window.dispatchEvent(new Event('resize')); }, 300);
            }
            
            lastViewportHeight = currentHeight;
          }
          
          // Check on visualViewport resize
          if (window.visualViewport) {
            window.visualViewport.addEventListener('resize', checkViewport);
          }
          
          // Also check periodically
          setInterval(checkViewport, 500);
          
          console.log('[BlurEnforcer] Initialized');
        })();
        """,
      ]);
      debugPrint("[WebViewportBridge] Blur enforcer script injected");
    } catch (e) {
      debugPrint("[WebViewportBridge] Error injecting blur enforcer: $e");
    }
  }

  /// Dispose the bridge and clean up listeners.
  void dispose() {
    _resizeDebounceTimer?.cancel();
    _visualViewport?.removeEventListener("resize", _onVisualViewportResize);
    _initialized = false;
  }
}
