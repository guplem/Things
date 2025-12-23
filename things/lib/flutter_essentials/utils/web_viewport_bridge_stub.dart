/// Stub implementation of WebViewportBridge for non-web platforms.
///
/// This file is used when compiling for native platforms (iOS, Android, etc.)
/// to avoid importing dart:html which is not available on those platforms.
class WebViewportBridge {
  WebViewportBridge._internal();

  static final WebViewportBridge _instance = WebViewportBridge._internal();
  static WebViewportBridge get instance => _instance;

  /// No-op on non-web platforms.
  void initialize() {}

  /// No-op on non-web platforms.
  void dispose() {}
}
