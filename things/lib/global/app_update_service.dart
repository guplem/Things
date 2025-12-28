import "dart:async";
import "dart:convert";

import "package:flutter/foundation.dart";
import "package:http/http.dart" as http;

/// Service that periodically checks for app updates by comparing the current
/// running version against the latest deployed version from `/version.json`.
///
/// This service implements the background checking mechanism described in
/// the Faabul caching strategy to notify users when a new version is available
/// during their active session.
///
/// Usage:
/// ```dart
/// // Initialize (typically in main.dart after Firebase init)
/// AppUpdateService.instance.initialize();
///
/// // Listen for updates
/// ValueListenableBuilder<bool>(
///   valueListenable: AppUpdateService.instance.updateAvailableNotifier,
///   builder: (context, updateAvailable, _) => ...
/// )
/// ```
class AppUpdateService {
  AppUpdateService._();
  static final AppUpdateService instance = AppUpdateService._();

  /// Notifies listeners when a new version is available.
  final ValueNotifier<bool> updateAvailableNotifier = ValueNotifier<bool>(false);

  /// The version string stored when the app first loaded.
  /// This represents the version the user is currently running.
  String? _currentVersion;

  /// The latest version available from the server.
  String? _latestVersion;

  /// Timer for periodic version checks.
  Timer? _checkTimer;

  /// Whether the service has been initialized.
  bool _initialized = false;

  /// Check interval in minutes (default: 5 minutes).
  static const int _checkIntervalMinutes = 5;

  /// Gets the current running version.
  String? get currentVersion => _currentVersion;

  /// Gets the latest available version from server.
  String? get latestVersion => _latestVersion;

  /// Whether an update is available.
  bool get isUpdateAvailable => updateAvailableNotifier.value;

  /// Initialize the service by fetching and storing the current version,
  /// then starting periodic checks.
  ///
  /// Should be called once during app startup (e.g., in `main()` or `initState`
  /// of root widget).
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    // Only run on web platform
    if (!kIsWeb) {
      debugPrint("AppUpdateService: Skipping initialization (not on web)");
      return;
    }

    // Fetch and store the current version
    _currentVersion = await _fetchVersionFromServer();
    if (_currentVersion == null) {
      debugPrint("AppUpdateService: Could not fetch initial version");
      return;
    }

    debugPrint("AppUpdateService: Initialized with version $_currentVersion");

    // Start periodic checks
    _startPeriodicCheck();
  }

  /// Stops the periodic version checks.
  void dispose() {
    _checkTimer?.cancel();
    _checkTimer = null;
    _initialized = false;
  }

  /// Manually trigger a version check.
  Future<void> checkForUpdate() async {
    if (_currentVersion == null) return;

    final String? fetchedVersion = await _fetchVersionFromServer();
    if (fetchedVersion == null) return;

    _latestVersion = fetchedVersion;

    if (_isNewerVersion(fetchedVersion, _currentVersion!)) {
      debugPrint("AppUpdateService: Update available! Current: $_currentVersion, Latest: $fetchedVersion");
      updateAvailableNotifier.value = true;
    }
  }

  /// Starts the periodic timer to check for updates.
  void _startPeriodicCheck() {
    _checkTimer?.cancel();
    _checkTimer = Timer.periodic(
      const Duration(minutes: _checkIntervalMinutes),
      (_) => checkForUpdate(),
    );
  }

  /// Fetches the version.json from the root of the hosted site.
  ///
  /// A cache-busting query parameter is added to ensure we get the actual
  /// latest version and not a cached response.
  Future<String?> _fetchVersionFromServer() async {
    try {
      // Use relative URL to fetch from root (where index.html lives)
      final Uri uri = Uri.parse("/version.json?_cb=${DateTime.now().millisecondsSinceEpoch}");

      final http.Response response = await http.get(uri);

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body) as Map<String, dynamic>;
        return json["version"] as String?;
      } else {
        debugPrint("AppUpdateService: Failed to fetch version.json (status: ${response.statusCode})");
        return null;
      }
    } catch (e) {
      debugPrint("AppUpdateService: Error fetching version.json: $e");
      return null;
    }
  }

  /// Compares two version strings to determine if [newVersion] is newer than [currentVersion].
  ///
  /// Version format expected: "YYYY.MMDD.patch+build" (e.g., "2025.1228.0+504")
  /// Returns true if [newVersion] is newer than [currentVersion].
  bool _isNewerVersion(String newVersion, String currentVersion) {
    if (newVersion == currentVersion) return false;

    try {
      // Remove build number suffix for comparison
      final String newVersionBase = newVersion.split("+").first;
      final String currentVersionBase = currentVersion.split("+").first;

      // Split into parts
      final List<int> newParts = newVersionBase.split(".").map((String s) => int.tryParse(s) ?? 0).toList();
      final List<int> currentParts = currentVersionBase.split(".").map((String s) => int.tryParse(s) ?? 0).toList();

      // Compare each part
      for (int i = 0; i < newParts.length && i < currentParts.length; i++) {
        if (newParts[i] > currentParts[i]) return true;
        if (newParts[i] < currentParts[i]) return false;
      }

      // If base versions are equal, compare build numbers
      final int newBuild = int.tryParse(newVersion.split("+").last) ?? 0;
      final int currentBuild = int.tryParse(currentVersion.split("+").last) ?? 0;

      return newBuild > currentBuild;
    } catch (e) {
      // If parsing fails, do simple string comparison
      return newVersion != currentVersion;
    }
  }
}
