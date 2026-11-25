import "package:dart_mappable/dart_mappable.dart";

/// Stores a [Duration] as an integer number of microseconds.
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
