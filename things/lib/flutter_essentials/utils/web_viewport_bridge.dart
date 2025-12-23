/// Conditional export for WebViewportBridge.
///
/// This file exports the appropriate implementation based on the platform:
/// - web_viewport_bridge_web.dart for web platforms (uses dart:html)
/// - web_viewport_bridge_stub.dart for native platforms (no-op)
library;

export "web_viewport_bridge_stub.dart" if (dart.library.html) "web_viewport_bridge_web.dart";
