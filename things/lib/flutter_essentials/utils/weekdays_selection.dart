import "package:json_annotation/json_annotation.dart";

part "weekdays_selection.g.dart";

@JsonSerializable()
class WeekdaysSelection {
  bool monday;
  bool tuesday;
  bool wednesday;
  bool thursday;
  bool friday;
  bool saturday;
  bool sunday;

  WeekdaysSelection({
    this.monday = false,
    this.tuesday = false,
    this.wednesday = false,
    this.thursday = false,
    this.friday = false,
    this.saturday = false,
    this.sunday = false,
  });

  factory WeekdaysSelection.only(int i) => WeekdaysSelection(
        monday: i == 1,
        tuesday: i == 2,
        wednesday: i == 3,
        thursday: i == 4,
        friday: i == 5,
        saturday: i == 6,
        sunday: i == 7,
      );

  factory WeekdaysSelection.allDays() => WeekdaysSelection(
        monday: true,
        tuesday: true,
        wednesday: true,
        thursday: true,
        friday: true,
        saturday: true,
        sunday: true,
      );

  factory WeekdaysSelection.noDays() => WeekdaysSelection(
        monday: false,
        tuesday: false,
        wednesday: false,
        thursday: false,
        friday: false,
        saturday: false,
        sunday: false,
      );

  factory WeekdaysSelection.weekdays() => WeekdaysSelection(
        monday: true,
        tuesday: true,
        wednesday: true,
        thursday: true,
        friday: true,
        saturday: false,
        sunday: false,
      );

  factory WeekdaysSelection.weekends() => WeekdaysSelection(
        monday: false,
        tuesday: false,
        wednesday: false,
        thursday: false,
        friday: false,
        saturday: true,
        sunday: true,
      );

  factory WeekdaysSelection.fromJson(Map<String, dynamic> json) => _$WeekdaysSelectionFromJson(json);

  Map<String, dynamic> toJson() => _$WeekdaysSelectionToJson(this);

  bool isDayIncluded(int day) {
    switch (day) {
      case 1:
        return monday;
      case 2:
        return tuesday;
      case 3:
        return wednesday;
      case 4:
        return thursday;
      case 5:
        return friday;
      case 6:
        return saturday;
      case 7:
        return sunday;
      default:
        return false;
    }
  }

  bool isDayExcluded(int day) {
    return !isDayIncluded(day);
  }

  bool isDateIncluded(DateTime date) {
    return isDayIncluded(date.weekday);
  }

  bool isDateExcluded(DateTime date) {
    return !isDateIncluded(date);
  }

  WeekdaysSelection copyWith({
    bool? monday,
    bool? tuesday,
    bool? wednesday,
    bool? thursday,
    bool? friday,
    bool? saturday,
    bool? sunday,
  }) {
    return WeekdaysSelection(
      monday: monday ?? this.monday,
      tuesday: tuesday ?? this.tuesday,
      wednesday: wednesday ?? this.wednesday,
      thursday: thursday ?? this.thursday,
      friday: friday ?? this.friday,
      saturday: saturday ?? this.saturday,
      sunday: sunday ?? this.sunday,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is WeekdaysSelection &&
        other.monday == monday &&
        other.tuesday == tuesday &&
        other.wednesday == wednesday &&
        other.thursday == thursday &&
        other.friday == friday &&
        other.saturday == saturday &&
        other.sunday == sunday;
  }

  @override
  int get hashCode {
    return monday.hashCode ^ tuesday.hashCode ^ wednesday.hashCode ^ thursday.hashCode ^ friday.hashCode ^ saturday.hashCode ^ sunday.hashCode;
  }

  @override
  String toString() {
    return "WeekdaysSelection(monday: $monday, tuesday: $tuesday, wednesday: $wednesday, thursday: $thursday, friday: $friday, saturday: $saturday, sunday: $sunday)";
  }

  void switchDay(int tapped) {
    switch (tapped) {
      case 1:
        monday = !monday;
        break;
      case 2:
        tuesday = !tuesday;
        break;
      case 3:
        wednesday = !wednesday;
        break;
      case 4:
        thursday = !thursday;
        break;
      case 5:
        friday = !friday;
        break;
      case 6:
        saturday = !saturday;
        break;
      case 7:
        sunday = !sunday;
        break;
    }
  }
}
