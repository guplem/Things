Map<DateTime, int>? getCompletionTimesPerDay(List<DateTime>? dates) {
  if (dates == null) return null;
  Map<DateTime, int>? items = {};
  for (DateTime date in dates) {
    DateTime dateWithoutTime = DateTime(date.year, date.month, date.day);
    items.update(dateWithoutTime, (value) => value + 1, ifAbsent: () => 1);
  }
  return items.isNotEmpty ? items : null;
}