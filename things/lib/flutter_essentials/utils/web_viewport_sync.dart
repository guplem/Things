import "dart:async";
import "dart:ui" show FlutterView;

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/scheduler.dart";
import "package:flutter/services.dart";
import "package:things/flutter_essentials/widgets/viewport_debug_overlay.dart";

/// A service that handles viewport synchronization for Flutter Web.
///
/// This service addresses the issue where the viewport fails to resize correctly
/// when the virtual keyboard is dismissed via the device back button on mobile web.
///
/// It works by:
/// 1. Listening for custom events from JavaScript when viewport changes are detected
/// 2. Periodically checking for viewport metric discrepancies
/// 3. Forcing focus unfocus and metric recalculation when desync is detected
class WebViewportSyncService {
  WebViewportSyncService._internal();

  static final WebViewportSyncService _instance = WebViewportSyncService._internal();
  static WebViewportSyncService get instance => _instance;

  bool _initialized = false;
  Timer? _heartbeatTimer;
  double _lastKnownViewInsetBottom = 0.0;
  int _stuckFrameCount = 0;
  static const int _maxStuckFrames = 3;

  /// Initialize the service. Should be called once during app startup.
  /// Only activates on web platform.
  void initialize() {
    if (_initialized || !kIsWeb) return;
    _initialized = true;

    // Start the heartbeat check for viewport consistency
    _startHeartbeat();

    debugPrint("[WebViewportSyncService] Initialized for web platform");
    ViewportDebugOverlay.log("🚀 ViewportSync initialized", isSuccess: true);
  }

  /// Dispose the service and clean up resources.
  void dispose() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _initialized = false;
  }

  /// Start a periodic heartbeat that checks for viewport discrepancies.
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _checkViewportConsistency();
    });
  }

  /// Check if the viewport metrics are consistent.
  /// This helps detect when the keyboard has been dismissed but Flutter hasn't updated.
  void _checkViewportConsistency() {
    final WidgetsBinding binding = WidgetsBinding.instance;
    final FlutterView? view = binding.platformDispatcher.views.firstOrNull;
    if (view == null) return;
    final double currentViewInsetBottom = view.viewInsets.bottom / view.devicePixelRatio;

    // Detect if we're in a potentially stuck state:
    // - We had keyboard insets before
    // - Now we still have the same insets
    // - But focus might have been lost externally
    if (_lastKnownViewInsetBottom > 0 && currentViewInsetBottom == _lastKnownViewInsetBottom) {
      _stuckFrameCount++;

      if (_stuckFrameCount >= _maxStuckFrames) {
        // Check if any text field is actually focused
        final FocusNode? primaryFocus = FocusManager.instance.primaryFocus;
        final bool hasTextFieldFocus = primaryFocus != null && _isTextInputFocus(primaryFocus);

        ViewportDebugOverlay.log(
          "⏱️ Heartbeat: inset=${currentViewInsetBottom.toStringAsFixed(0)}, focus=$hasTextFieldFocus, stuck=$_stuckFrameCount",
        );

        if (!hasTextFieldFocus && currentViewInsetBottom > 0) {
          // We have keyboard insets but no text field is focused - this is a desync!
          debugPrint("[WebViewportSyncService] Detected viewport desync! Forcing sync...");
          ViewportDebugOverlay.log("🚨 DESYNC DETECTED! Inset=${currentViewInsetBottom.toStringAsFixed(0)} but no focus!", isError: true);
          forceViewportSync();
        }
        _stuckFrameCount = 0;
      }
    } else {
      _stuckFrameCount = 0;
    }

    _lastKnownViewInsetBottom = currentViewInsetBottom;
  }

  /// Determine if the focus node is associated with text input.
  bool _isTextInputFocus(FocusNode node) {
    // Check the debug label for common text input identifiers
    final String? debugLabel = node.debugLabel;
    if (debugLabel != null) {
      if (debugLabel.contains("EditableText") || debugLabel.contains("TextField") || debugLabel.contains("TextFormField")) {
        return true;
      }
    }
    // Check if the node can request focus and is for text editing
    return node.canRequestFocus && node.hasPrimaryFocus;
  }

  /// Force viewport synchronization.
  /// This should be called when a viewport desync is detected.
  void forceViewportSync() {
    if (!kIsWeb) return;

    debugPrint("[WebViewportSyncService] Forcing viewport sync...");
    ViewportDebugOverlay.log("🔄 FORCING viewport sync...", isSuccess: true);

    // Step 1: Unfocus any currently focused element
    final FocusNode? primaryFocus = FocusManager.instance.primaryFocus;
    if (primaryFocus != null) {
      primaryFocus.unfocus();
      debugPrint("[WebViewportSyncService] Unfocused primary focus node");
      ViewportDebugOverlay.log("  → Unfocused: ${primaryFocus.debugLabel ?? 'unknown'}");
    } else {
      ViewportDebugOverlay.log("  → No focus to unfocus");
    }

    // Step 2: Close any active text input connection
    // This ensures the IME is properly disconnected
    SystemChannels.textInput.invokeMethod<void>("TextInput.hide");
    SystemChannels.textInput.invokeMethod<void>("TextInput.clearClient");
    debugPrint("[WebViewportSyncService] Closed text input connection");
    ViewportDebugOverlay.log("  → TextInput.hide + clearClient called");

    // Step 3: Schedule frame callbacks to force layout recalculation
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      // Force a rebuild by scheduling another frame
      SchedulerBinding.instance.scheduleFrameCallback((_) {
        debugPrint("[WebViewportSyncService] Frame callbacks executed");
        ViewportDebugOverlay.log("  → Frame callbacks executed", isSuccess: true);
      });
    });

    // Step 4: Reset the stuck frame counter
    _stuckFrameCount = 0;
    _lastKnownViewInsetBottom = 0.0;
  }

  /// Manually trigger a sync check.
  /// Can be called from JavaScript bridge or lifecycle events.
  void triggerSyncCheck() {
    if (!kIsWeb) return;

    debugPrint("[WebViewportSyncService] Manual sync check triggered");
    ViewportDebugOverlay.log("🔍 Manual sync check triggered");

    // Delay slightly to allow browser viewport to settle
    Timer(const Duration(milliseconds: 100), () {
      final FocusNode? primaryFocus = FocusManager.instance.primaryFocus;
      final bool hasTextFocus = primaryFocus != null && _isTextInputFocus(primaryFocus);

      ViewportDebugOverlay.log("  → After 100ms: hasTextFocus=$hasTextFocus");

      if (!hasTextFocus) {
        forceViewportSync();
      }
    });

    // Additional delayed check for race conditions
    Timer(const Duration(milliseconds: 300), () {
      _checkViewportConsistency();
    });
  }
}
