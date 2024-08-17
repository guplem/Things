import "package:dart_mappable/dart_mappable.dart";

extension DurationExtensions on Duration {
  String get asStringFormatted {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(inSeconds.remainder(60));
    return "${twoDigits(inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}

class DurationMapper extends SimpleMapper<Duration> {
  const DurationMapper();

  @override
  Duration decode(dynamic value) {
    if (value == null) return Duration.zero;
    return Duration(microseconds: (value as num).toInt());
  }

  @override
  dynamic encode(Duration self) {
    return self.inMicroseconds;
  }
}
