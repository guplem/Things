import "package:things/time_period_enum.dart";
import "package:dart_mappable/dart_mappable.dart";

part "my_class.mapper.dart";

@MappableClass()
class MyClass with MyClassMappable {

  @MappableField(key: "name")
  late final String name;

  late final TimePeriod timePeriod;

  MyClass(this.name, this.timePeriod);
}