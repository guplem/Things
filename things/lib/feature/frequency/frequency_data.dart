import "package:things/constants.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class FrequencyData {
  final int repetitionsPerUnit;
  final TimePeriod repetitionsUnit;
  final int waitPerUnit;
  final TimePeriod waitUnit;

  const FrequencyData({
    this.repetitionsPerUnit = 1,
    this.repetitionsUnit = TimePeriod.total,
    this.waitPerUnit = 1,
    this.waitUnit = TimePeriod.day,
  });

  factory FrequencyData.fromThing(ThingFS thing) {
    return FrequencyData(
      repetitionsPerUnit: thing.repetitions,
      repetitionsUnit: thing.repetitionsUnit,
      waitPerUnit: thing.wait,
      waitUnit: thing.waitUnit,
    );
  }

  FrequencyData copyWith({
    int? repetitionsPerUnit,
    TimePeriod? repetitionsUnit,
    int? waitPerUnit,
    TimePeriod? waitUnit,
  }) {
    return FrequencyData(
      repetitionsPerUnit: repetitionsPerUnit ?? this.repetitionsPerUnit,
      repetitionsUnit: repetitionsUnit ?? this.repetitionsUnit,
      waitPerUnit: waitPerUnit ?? this.waitPerUnit,
      waitUnit: waitUnit ?? this.waitUnit,
    );
  }

  //equality comparer
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FrequencyData && other.repetitionsPerUnit == repetitionsPerUnit && other.repetitionsUnit == repetitionsUnit && other.waitPerUnit == waitPerUnit && other.waitUnit == waitUnit;
  }

  @override
  int get hashCode => repetitionsPerUnit.hashCode ^ repetitionsUnit.hashCode ^ waitPerUnit.hashCode ^ waitUnit.hashCode;
}
