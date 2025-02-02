import "package:things/time_period_enum.dart";
import "package:dart_mappable/dart_mappable.dart";

part "my_class.mapper.dart";

/// Just a demo class used to copy paste to LLMs
@MappableClass()
class MyClass with MyClassMappable {
  @MappableField(key: "name")
  final String name;

  final TimePeriod timePeriod;

  MyClass(this.name, this.timePeriod);
}
