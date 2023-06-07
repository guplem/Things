class TimeFrame {
  final DateTime start;
  final DateTime end;

  const TimeFrame({required this.start, required this.end});

  factory TimeFrame.fromJson(Map<String, dynamic> json) => TimeFrame(
    start: DateTime.parse(json["start"]),
    end: DateTime.parse(json["end"]),
  );

  Map<String, dynamic> toJson() => {
    "start": start,
    "end": end,
  };

  bool isInRange(DateTime date) {
    return date.isAfter(start) && date.isBefore(end);
  }

  bool isBeforeStart(DateTime date) {
    return date.isBefore(start);
  }

  bool isAfterStart(DateTime date) {
    return date.isAfter(start);
  }

  bool isBeforeEnd(DateTime date) {
    return date.isBefore(end);
  }

  bool isAfterEnd(DateTime date) {
    return date.isAfter(end);
  }

  TimeFrame copyWith({required DateTime? start, required DateTime? end}) {
    return TimeFrame(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  String toString() {
    return "TimeFrame{start: $start, end: $end}";
  }

  @override
  bool operator ==(Object other) => identical(this, other) || other is TimeFrame && runtimeType == other.runtimeType && start == other.start && end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;

}
