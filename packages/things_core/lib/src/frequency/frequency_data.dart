import "package:things_core/src/frequency/time_period.dart";
import "package:things_core/src/thing/thing_fs.dart";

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

  FrequencyData copyWith({
    int? repetitions,
    TimePeriod? repetitionsUnit,
    int? wait,
    TimePeriod? waitUnit,
    // Uses a sentinel value (const Object()) as the default parameter value. When the parameter isn't provided, the sentinel is used. When you explicitly want to set it to null, pass finishDate: null.
    Object? finishDate = const Object(),
  }) {
    return FrequencyData(
      repetitions: repetitions ?? this.repetitions,
      repetitionsUnit: repetitionsUnit ?? this.repetitionsUnit,
      wait: wait ?? this.wait,
      waitUnit: waitUnit ?? this.waitUnit,
      finishDate: finishDate == const Object() ? this.finishDate : finishDate as DateTime?,
    );
  }

  /// Returns true if the Thing is expected to be done more than once.
  /// This includes Things with a specific number of repetitions greater than 1,
  /// or Things scheduled with a periodic unit (Day, Week, etc.).
  ///
  /// Examples:
  /// - "5 times total" -> true
  /// - "Every day" -> true
  /// - "1 time total" -> false
  bool get isRecurrent => repetitionsUnit != TimePeriod.total || repetitions > 1;

  /// Returns true if the Thing repeats over calendar time intervals.
  /// This specifically identifies "Periodic" Things, excluding those with a fixed number of total repetitions.
  ///
  /// Examples:
  /// - "Every day" -> true
  /// - "5 times total" -> false
  /// - "Any time" -> false
  bool get isInfinite => repetitionsUnit != TimePeriod.total && repetitionsUnit != TimePeriod.anyTime;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FrequencyData &&
        other.repetitions == repetitions &&
        other.repetitionsUnit == repetitionsUnit &&
        other.wait == wait &&
        other.waitUnit == waitUnit &&
        other.finishDate == finishDate;
  }

  @override
  int get hashCode => repetitions.hashCode ^ repetitionsUnit.hashCode ^ wait.hashCode ^ waitUnit.hashCode ^ finishDate.hashCode;
}
