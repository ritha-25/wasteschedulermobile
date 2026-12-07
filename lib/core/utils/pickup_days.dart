const pickupWeekdays = {
  'Agruni Ltd': [DateTime.tuesday, DateTime.friday],
  'COPED Rwanda': [DateTime.monday, DateTime.thursday],
  'Baheza': [DateTime.wednesday, DateTime.saturday],
};

const pickupStartHour = 7;
const pickupEndHour = 11;

const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

List<int> weekdaysFor(String? concessionaire) {
  return pickupWeekdays[concessionaire] ?? const [DateTime.tuesday, DateTime.friday];
}

DateTime nextPickup(List<int> weekdays, DateTime now) {
  for (var i = 0; i < 8; i++) {
    final day = DateTime(now.year, now.month, now.day + i, pickupStartHour);
    if (weekdays.contains(day.weekday) && day.isAfter(now)) return day;
  }
  return DateTime(now.year, now.month, now.day + 1, pickupStartHour);
}

String timeWindow() => '$pickupStartHour:00 AM – $pickupEndHour:00 AM';

DateTime lastSaturday(int year, int month) {
  var day = DateTime(year, month + 1, 0);
  while (day.weekday != DateTime.saturday) {
    day = day.subtract(const Duration(days: 1));
  }
  return day;
}

DateTime? upcomingUmuganda(DateTime now, {int daysAhead = 2}) {
  final today = DateTime(now.year, now.month, now.day);
  for (final month in [now.month, now.month + 1]) {
    final day = lastSaturday(now.year, month);
    final diff = day.difference(today).inDays;
    if (diff >= 0 && diff <= daysAhead) return day;
  }
  return null;
}

bool sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String shortDate(DateTime d) {
  return '${weekdayNames[d.weekday - 1].substring(0, 3)}, ${monthNames[d.month - 1].substring(0, 3)} ${d.day}';
}

String money(int value) {
  final s = value.toString();
  return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
}
