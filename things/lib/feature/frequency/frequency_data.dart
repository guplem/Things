import "package:things/constants.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class FrequencyData {
  final int repetitions;
  final TimePeriod repetitionsUnit;
  final int wait;
  final TimePeriod waitUnit;

  const FrequencyData({
    this.repetitions = 1,
    this.repetitionsUnit = TimePeriod.total,
    this.wait = 1,
    this.waitUnit = TimePeriod.day,
  });

  factory FrequencyData.fromThing(ThingFS thing) {
    return FrequencyData(
      repetitions: thing.repetitions,
      repetitionsUnit: thing.repetitionsUnit,
      wait: thing.wait,
      waitUnit: thing.waitUnit,
    );
  }

  FrequencyData copyWith({
    int? repetitions,
    TimePeriod? repetitionsUnit,
    int? wait,
    TimePeriod? waitUnit,
  }) {
    return FrequencyData(
      repetitions: repetitions ?? this.repetitions,
      repetitionsUnit: repetitionsUnit ?? this.repetitionsUnit,
      wait: wait ?? this.wait,
      waitUnit: waitUnit ?? this.waitUnit,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FrequencyData && other.repetitions == repetitions && other.repetitionsUnit == repetitionsUnit && other.wait == wait && other.waitUnit == waitUnit;
  }

  @override
  int get hashCode => repetitions.hashCode ^ repetitionsUnit.hashCode ^ wait.hashCode ^ waitUnit.hashCode;
}
