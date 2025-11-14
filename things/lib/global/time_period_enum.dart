import "package:dart_mappable/dart_mappable.dart";

part "time_period_enum.mapper.dart";

@MappableEnum()
enum TimePeriod {
  @MappableValue(0)
  minute,
  @MappableValue(1)
  hour,
  @MappableValue(2)
  day,
  @MappableValue(3)
  week,
  @MappableValue(4)
  month,
  @MappableValue(5)
  year,
  @MappableValue(-1)
  total,
  @MappableValue(-2)
  anyTime,
}
