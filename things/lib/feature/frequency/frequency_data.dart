import "package:things/constants.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class FrequencyData {
  final int repetitions;
  final TimePeriod repetitionsUnit;
  final int wait;
  final TimePeriod waitUnit;

  /// Can be the endDate or the deadline
  final DateTime? finishDate;

  // Logic moved to ThingFS
  // DateTime? get deadline => repetitionsUnit == TimePeriod.total ? finishDate : null;
  // DateTime? get endDate => repetitionsUnit != TimePeriod.total ? finishDate : null;

  const FrequencyData({
    this.repetitions = 1,
    this.repetitionsUnit = TimePeriod.total,
    this.wait = 1,
    this.waitUnit = TimePeriod.day,
    this.finishDate,
  });

  factory FrequencyData.fromThing(ThingFS thing) {
    return FrequencyData(
      repetitions: thing.repetitions,
      repetitionsUnit: thing.repetitionsUnit,
      wait: thing.wait,
      waitUnit: thing.waitUnit,
      finishDate: thing.finishDate,
    );
  }

// copywith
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

  FrequencyData copyWithFinishDate(DateTime? finishDate) {
    return FrequencyData(finishDate: finishDate, waitUnit: waitUnit, wait: wait, repetitions: repetitions, repetitionsUnit: repetitionsUnit);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FrequencyData && other.repetitions == repetitions && other.repetitionsUnit == repetitionsUnit && other.wait == wait && other.waitUnit == waitUnit && other.finishDate == finishDate;
  }

  @override
  int get hashCode => repetitions.hashCode ^ repetitionsUnit.hashCode ^ wait.hashCode ^ waitUnit.hashCode ^ finishDate.hashCode;
}
