/// Days with a daylight saving change, as (year, month, day).
///
/// Each zone has a day of 23 hours (clocks go forward) and one of
/// 25 hours (clocks go back). Every test built on these days must hold in
/// any time zone, and fails with the bug in the zones where that day has
/// a daylight saving change.
const kDaylightSavingDays = [
  // Europe (Europe/Rome, the time zone of the CI)
  (2024, 3, 31),
  (2024, 10, 27),
  // United States (America/New_York)
  (2024, 3, 10),
  (2024, 11, 3),
  // New Zealand (Pacific/Auckland), southern hemisphere
  (2024, 4, 7),
  (2024, 9, 29),
  // Brazil (America/Sao_Paulo), 2018: the change was at midnight,
  // so 2018-11-04 has no 00:00 and starts at 01:00
  (2018, 11, 4),
  (2019, 2, 17),
];

/// local date [days] calendar days after the daylight saving [day],
/// at [hour]:[minute]
DateTime dstDate(
  (int, int, int) day, {
  int days = 0,
  int hour = 0,
  int minute = 0,
}) {
  final (year, month, dayOfMonth) = day;
  return DateTime(year, month, dayOfMonth + days, hour, minute);
}

/// readable name of the daylight saving [day]
String dstName((int, int, int) day) {
  final (year, month, dayOfMonth) = day;
  return '$year-${month.toString().padLeft(2, '0')}-'
      '${dayOfMonth.toString().padLeft(2, '0')}';
}
