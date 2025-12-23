import "dart:async";
import "dart:collection";

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";

/// A debug overlay that shows viewport sync messages on screen.
/// Only active on web platform and when enabled.
///
/// Usage:
/// 1. Wrap your app with ViewportDebugOverlay
/// 2. Call ViewportDebugOverlay.log("message") to show messages
class ViewportDebugOverlay extends StatefulWidget {
  final Widget child;

  /// Whether the debug overlay is enabled.
  /// Set to false to disable all debug messages.
  static bool enabled = kIsWeb;

  const ViewportDebugOverlay({required this.child, super.key});

  /// Log a debug message that will be shown on screen.
  static void log(String message, {bool isError = false, bool isSuccess = false}) {
    if (!enabled) return;
    _overlayKey.currentState?.addMessage(message, isError: isError, isSuccess: isSuccess);
  }

  /// Clear all messages from the overlay.
  static void clear() {
    _overlayKey.currentState?.clearMessages();
  }

  static final GlobalKey<_ViewportDebugOverlayState> _overlayKey = GlobalKey<_ViewportDebugOverlayState>();

  @override
  State<ViewportDebugOverlay> createState() => _ViewportDebugOverlayState();
}

class _DebugMessage {
  final String message;
  final DateTime timestamp;
  final bool isError;
  final bool isSuccess;

  _DebugMessage(this.message, {this.isError = false, this.isSuccess = false}) : timestamp = DateTime.now();

  String get formattedTime {
    final String h = timestamp.hour.toString().padLeft(2, "0");
    final String m = timestamp.minute.toString().padLeft(2, "0");
    final String s = timestamp.second.toString().padLeft(2, "0");
    final String ms = timestamp.millisecond.toString().padLeft(3, "0");
    return "$h:$m:$s.$ms";
  }
}

class _ViewportDebugOverlayState extends State<ViewportDebugOverlay> {
  final Queue<_DebugMessage> _messages = Queue<_DebugMessage>();
  static const int _maxMessages = 15;
  bool _isExpanded = false;
  Timer? _autoCollapseTimer;

  void addMessage(String message, {bool isError = false, bool isSuccess = false}) {
    setState(() {
      _messages.addFirst(_DebugMessage(message, isError: isError, isSuccess: isSuccess));
      while (_messages.length > _maxMessages) {
        _messages.removeLast();
      }
      _isExpanded = true;
    });

    // Auto-collapse after 5 seconds of no new messages
    _autoCollapseTimer?.cancel();
    _autoCollapseTimer = Timer(const Duration(seconds: 8), () {
      if (mounted) {
        setState(() {
          _isExpanded = false;
        });
      }
    });

    // Also print to console
    debugPrint("[ViewportDebug] $message");
  }

  void clearMessages() {
    setState(() {
      _messages.clear();
    });
  }

  @override
  void dispose() {
    _autoCollapseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          // Assign the global key to access this state
          KeyedSubtree(key: ViewportDebugOverlay._overlayKey, child: widget.child),
          // Debug overlay
          if (ViewportDebugOverlay.enabled)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  onLongPress: () {
                    clearMessages();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber, width: 1),
                    ),
                    constraints: BoxConstraints(maxHeight: _isExpanded ? 300 : 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bug_report, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              "Viewport Debug (${_messages.length} msgs) - tap to ${_isExpanded ? 'collapse' : 'expand'}",
                              style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                            const Spacer(),
                            Text(_isExpanded ? "▲" : "▼", style: const TextStyle(color: Colors.amber, fontSize: 12)),
                          ],
                        ),
                        if (_isExpanded && _messages.isNotEmpty) ...[
                          const Divider(color: Colors.amber, height: 8),
                          Expanded(
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: _messages.length,
                              itemBuilder: (BuildContext context, int index) {
                                final _DebugMessage msg = _messages.elementAt(index);
                                Color textColor = Colors.white;
                                if (msg.isError) {
                                  textColor = Colors.redAccent;
                                } else if (msg.isSuccess) {
                                  textColor = Colors.greenAccent;
                                }
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 1),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        msg.formattedTime,
                                        style: TextStyle(color: Colors.grey.shade500, fontSize: 9, fontFamily: "monospace"),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          msg.message,
                                          style: TextStyle(color: textColor, fontSize: 10),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
