import "package:things/flutter_essentials/library.dart";

/// A utility class for measuring elapsed time between events during development.
///
/// Use this class to profile code segments and identify performance bottlenecks.
/// Events are accumulated and printed as a summary when [stop] is called.
///
/// Example:
/// ```dart
/// final timer = DebugTimer(name: "MyOperation");
/// timer.start();
/// // ... perform step 1 ...
/// timer.addEvent("Step 1 completed");
/// // ... perform step 2 ...
/// timer.addEvent("Step 2 completed");
/// timer.stop(); // Prints all events with their durations
/// ```
class DebugTimer {
  final String _name;
  final bool _printInRelease;
  final Stopwatch _stopwatch = Stopwatch();
  final List<MapEntry<Duration, String>> _events = [];
  Duration _lastEventDuration = Duration.zero;

  /// Creates a new [DebugTimer] with the given [name].
  ///
  /// Set [printInRelease] to true if you want to see output in release mode.
  DebugTimer({required String name, bool printInRelease = false}) : _name = name, _printInRelease = printInRelease;

  /// Starts the timer.
  void start() => _stopwatch.start();

  /// Records an event with the given description.
  ///
  /// The duration since the last event (or since start) is recorded.
  void addEvent(String event) {
    _events.add(MapEntry(_stopwatch.elapsed - _lastEventDuration, event));
    _lastEventDuration = _stopwatch.elapsed;
  }

  /// Stops the timer and prints all recorded events with their durations.
  void stop() {
    _stopwatch.stop();

    if (_events.isEmpty) {
      Debug.logDev("DebugTimer '$_name': No events recorded. Total: ${_stopwatch.elapsed}", printInRelease: _printInRelease, maxStackTraceRows: 2);
      return;
    }

    Debug.logDev(
      "DebugTimer events of $_name:\n${_events.map((MapEntry<Duration, String> entry) {
        return "${entry.key}: ${entry.value}";
      }).join("\n")}\nTOTAL: ${_events.map((MapEntry<Duration, String> event) => event.key).reduce((Duration value, Duration duration) => value + duration)}",
      printInRelease: _printInRelease,
      maxStackTraceRows: 2,
    );
  }
}
