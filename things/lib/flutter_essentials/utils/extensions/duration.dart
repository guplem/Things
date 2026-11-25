// The stored form of a Duration is defined in the pure-Dart core package (see adr/0011).
export "package:things_core/things_core.dart" show DurationMapper;

extension DurationExtensions on Duration {
  String get asStringFormatted {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(inSeconds.remainder(60));
    return "${twoDigits(inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}
