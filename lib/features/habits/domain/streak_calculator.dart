DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) {
  final date = dateOnly(value);
  return '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

int calculateStreak(Iterable<DateTime> checkInDates, {DateTime? today}) {
  final uniqueDates = checkInDates.map(dateKey).toSet();
  if (uniqueDates.isEmpty) return 0;

  final currentDay = dateOnly(today ?? DateTime.now());
  var cursor = currentDay;
  if (!uniqueDates.contains(dateKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }

  var streak = 0;
  while (uniqueDates.contains(dateKey(cursor))) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

double calculateCompletionRate({
  required Iterable<DateTime> checkInDates,
  required DateTime createdAt,
  DateTime? today,
}) {
  final end = dateOnly(today ?? DateTime.now());
  final start = dateOnly(createdAt);
  final days = end.difference(start).inDays + 1;
  if (days <= 0) return 0;
  final uniqueInRange = checkInDates
      .map(dateOnly)
      .where((date) => !date.isBefore(start) && !date.isAfter(end))
      .map(dateKey)
      .toSet();
  return uniqueInRange.length / days;
}
