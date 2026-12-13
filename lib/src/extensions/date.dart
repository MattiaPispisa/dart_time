import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';

/// [DateTimeHelper] contains the helper methods for [DateTime].
extension DateTimeHelper on DateTime {
  /// create a new [DateTime] instance with named parameters.
  ///
  /// Example:
  /// ```dart
  /// // Create a complete date-time
  /// final dateTime = DateTimeHelper.named(
  ///   year: 2023,
  ///   month: 6,
  ///   day: 15,
  ///   hour: 14,
  ///   minute: 30,
  ///   second: 45,
  /// ); // 2023-06-15 14:30:45.000
  ///
  /// // Create with only year (others default to 1/0)
  /// final newYear = DateTimeHelper.named(year: 2023);
  /// // 2023-01-01 00:00:00.000
  /// ```
  static DateTime named({
    required int year,
    int? month,
    int? day,
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
  }) {
    return DateTime(
      year,
      month ?? 1,
      day ?? 1,
      hour ?? 0,
      minute ?? 0,
      second ?? 0,
      millisecond ?? 0,
      microsecond ?? 0,
    );
  }

  /// copy with new [time]
  ///
  /// Example:
  /// ```dart
  /// final original = DateTime(2023, 6, 15, 14, 30, 45);
  /// final newTime = ClockTime(10, minute: 20, second: 30);
  ///
  /// final updated = original.copyTime(newTime);
  /// // 2023-06-15 10:20:30.000 (date preserved, time changed)
  /// ```
  DateTime copyTime(ClockTime time) {
    return copyWith(
      hour: time.hour,
      minute: time.minute,
      second: time.second,
      millisecond: time.millisecond,
      microsecond: time.microsecond,
    );
  }

  /// get the start of the year
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15, 14, 30, 45);
  /// final startYear = date.startOfYear;
  /// // 2023-01-01 00:00:00.000
  /// ```
  DateTime get startOfYear => copyWith(
        month: 1,
        day: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// get the start of the month
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15, 14, 30, 45);
  /// final startMonth = date.startOfMonth;
  /// // 2023-06-01 00:00:00.000
  /// ```
  DateTime get startOfMonth => copyWith(
        day: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// get the start of the day
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15, 14, 30, 45);
  /// final startDay = date.startOfDay;
  /// // 2023-06-15 00:00:00.000
  /// ```
  DateTime get startOfDay => copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// get the start of the hour
  DateTime get startOfHour => copyWith(
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// get the start of the minute
  DateTime get startOfMinute => copyWith(
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// get the start of the second
  DateTime get startOfSecond => copyWith(
        millisecond: 0,
        microsecond: 0,
      );

  /// get the end of the year
  DateTime get endOfYear => copyWith(
        month: DateTime.december,
        day: 31,
        hour: Duration.hoursPerDay - 1,
        minute: Duration.minutesPerHour - 1,
        second: Duration.secondsPerMinute - 1,
        millisecond: Duration.millisecondsPerSecond - 1,
        microsecond: Duration.microsecondsPerMillisecond - 1,
      );

  /// get the end of the month
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15);
  /// final endMonth = date.endOfMonth;
  /// // 2023-06-30 23:59:59.999999
  ///
  /// // Works correctly for different month lengths
  /// final feb = DateTime(2023, 2, 15).endOfMonth;
  /// // 2023-02-28 23:59:59.999999 (non-leap year)
  ///
  /// final febLeap = DateTime(2024, 2, 15).endOfMonth;
  /// // 2024-02-29 23:59:59.999999 (leap year)
  /// ```
  DateTime get endOfMonth {
    return copyWith(
      day: daysInMonth,
      hour: Duration.hoursPerDay - 1,
      minute: Duration.minutesPerHour - 1,
      second: Duration.secondsPerMinute - 1,
      millisecond: Duration.millisecondsPerSecond - 1,
      microsecond: Duration.microsecondsPerMillisecond - 1,
    );
  }

  /// get the end of the day
  DateTime get endOfDay => copyWith(
        hour: Duration.hoursPerDay - 1,
        minute: Duration.minutesPerHour - 1,
        second: Duration.secondsPerMinute - 1,
        millisecond: Duration.millisecondsPerSecond - 1,
        microsecond: Duration.microsecondsPerMillisecond - 1,
      );

  /// get the end of the hour
  DateTime get endOfHour => copyWith(
        minute: Duration.minutesPerHour - 1,
        second: Duration.secondsPerMinute - 1,
        millisecond: Duration.millisecondsPerSecond - 1,
        microsecond: Duration.microsecondsPerMillisecond - 1,
      );

  /// get the end of the minute
  DateTime get endOfMinute => copyWith(
        second: Duration.secondsPerMinute - 1,
        millisecond: Duration.millisecondsPerSecond - 1,
        microsecond: Duration.microsecondsPerMillisecond - 1,
      );

  /// get the end of the second
  DateTime get endOfSecond => copyWith(
        millisecond: Duration.millisecondsPerSecond - 1,
        microsecond: Duration.microsecondsPerMillisecond - 1,
      );

  /// get the same time on the next calendar day
  ///
  /// {@template dart_time.date_time.calendar_day}
  /// Moves by a calendar day, not by 24 hours: across a daylight saving
  /// change a day lasts 23 or 25 hours, and the time of day is kept. Same as
  /// `addDays(n, wallClock: true)` with `n` equal to 1 or -1.
  /// {@endtemplate}
  /// For exactly 24 hours use `add(const Duration(days: 1))`.
  ///
  /// Example:
  /// ```dart
  /// // daylight saving change on March 31, 2024 in Europe
  /// DateTime(2024, 3, 30, 12).nextDay; // 2024-03-31 12:00
  /// ```
  DateTime get nextDay => addDays(1, wallClock: true);

  /// get the same time on the previous calendar day
  ///
  /// {@macro dart_time.date_time.calendar_day}
  /// For exactly 24 hours use `subtract(const Duration(days: 1))`.
  ///
  /// Example:
  /// ```dart
  /// // daylight saving change on March 31, 2024 in Europe
  /// DateTime(2024, 4, 1, 12).previousDay; // 2024-03-31 12:00
  /// ```
  DateTime get previousDay => addDays(-1, wallClock: true);

  /// check if [other] is the same as `this`
  ///
  /// {@template dart_time.date_time.granularity}
  /// [granularity] is the granularity of the comparison,
  /// default is [TimeGranularity.microseconds]
  /// {@endtemplate}
  ///
  /// When one date is UTC and the other is local, [other] is first
  /// converted to the time zone of `this`, so both dates are truncated
  /// in the same zone. The same applies to [isSameOrAfter], [isGranularAfter],
  /// [isGranularBefore], [isSameOrBefore] and the `isSame*` shortcuts.
  bool isGranularSame(
    DateTime other, [
    TimeGranularity granularity = TimeGranularity.microseconds,
  ]) {
    return granularity
        ._apply(this)
        .isAtSameMomentAs(granularity._apply(_toSameZone(other)));
  }

  /// check if `this` is the same year as [other]
  ///
  /// (shortcut for [isGranularSame] with [TimeGranularity.year])
  bool isSameYear(DateTime other) =>
      isGranularSame(other, TimeGranularity.year);

  /// check if `this` is the same month as [other]
  ///
  /// (shortcut for [isGranularSame] with [TimeGranularity.month])
  bool isSameMonth(DateTime other) =>
      isGranularSame(other, TimeGranularity.month);

  /// check if `this` is the same day as [other]
  ///
  /// (shortcut for [isGranularSame] with [TimeGranularity.day])
  bool isSameDay(DateTime other) => isGranularSame(other, TimeGranularity.day);

  /// check if `this` is the same hour as [other]
  ///
  /// (shortcut for [isGranularSame] with [TimeGranularity.hour])
  bool isSameHour(DateTime other) =>
      isGranularSame(other, TimeGranularity.hour);

  /// check if `this` is the same minute as [other]
  ///
  /// (shortcut for [isGranularSame] with [TimeGranularity.minute])
  bool isSameMinute(DateTime other) =>
      isGranularSame(other, TimeGranularity.minute);

  /// check if `this` is in the same week as [other]
  ///
  /// [firstDayOfWeek] determines which day starts the week.
  /// Default is [DateTime.monday] (ISO 8601 standard).
  ///
  /// Example:
  /// ```dart
  /// final monday = DateTime(2023, 6, 5); // Monday
  /// final friday = DateTime(2023, 6, 9); // Friday same week
  /// final nextMonday = DateTime(2023, 6, 12); // Monday next week
  ///
  /// monday.isSameWeek(friday); // true
  /// monday.isSameWeek(nextMonday); // false
  /// ```
  bool isSameWeek(DateTime other, [int firstDayOfWeek = DateTime.monday]) {
    final thisWeekStart = _getWeekStart(firstDayOfWeek);
    final otherWeekStart = _toSameZone(other)._getWeekStart(firstDayOfWeek);
    return thisWeekStart.isSameDay(otherWeekStart);
  }

  /// get the start (midnight) of the first day of the week that contains
  /// `this`
  ///
  /// [firstDayOfWeek] determines which day starts the week, from
  /// [DateTime.monday] to [DateTime.sunday].
  /// Default is [DateTime.monday] (ISO 8601 standard).
  ///
  /// Moves by calendar days, so it is not affected by daylight saving
  /// changes. A UTC date returns a UTC date.
  ///
  /// Throws an [ArgumentError] if [firstDayOfWeek] is not between
  /// [DateTime.monday] and [DateTime.sunday].
  ///
  /// Example:
  /// ```dart
  /// final thursday = DateTime(2023, 6, 15, 14, 30);
  ///
  /// thursday.startOfWeek();
  /// // 2023-06-12 00:00:00.000 (Monday)
  ///
  /// thursday.startOfWeek(DateTime.sunday);
  /// // 2023-06-11 00:00:00.000 (Sunday)
  /// ```
  DateTime startOfWeek([int firstDayOfWeek = DateTime.monday]) {
    if (firstDayOfWeek < DateTime.monday || firstDayOfWeek > DateTime.sunday) {
      throw _DateTimeHelperError.firstDayOfWeekOutOfRangeError(firstDayOfWeek);
    }
    return _getWeekStart(firstDayOfWeek);
  }

  /// get the end (23:59:59.999999) of the last day of the week that
  /// contains `this`
  ///
  /// [firstDayOfWeek] determines which day starts the week, from
  /// [DateTime.monday] to [DateTime.sunday].
  /// Default is [DateTime.monday] (ISO 8601 standard).
  ///
  /// Moves by calendar days, so it is not affected by daylight saving
  /// changes. A UTC date returns a UTC date.
  ///
  /// Throws an [ArgumentError] if [firstDayOfWeek] is not between
  /// [DateTime.monday] and [DateTime.sunday].
  ///
  /// Example:
  /// ```dart
  /// final thursday = DateTime(2023, 6, 15, 14, 30);
  ///
  /// thursday.endOfWeek();
  /// // 2023-06-18 23:59:59.999999 (Sunday)
  ///
  /// thursday.endOfWeek(DateTime.sunday);
  /// // 2023-06-17 23:59:59.999999 (Saturday)
  /// ```
  DateTime endOfWeek([int firstDayOfWeek = DateTime.monday]) =>
      startOfWeek(firstDayOfWeek)
          .addDays(DateTime.daysPerWeek - 1, wallClock: true)
          .endOfDay;

  /// round `this` to a multiple of [step], counted from the midnight of
  /// the same day
  ///
  /// The grid follows the wall clock: it is anchored at `00:00` of the
  /// date and the time of day is read from [hour], [minute], [second],
  /// [millisecond] and [microsecond], not from the time elapsed since
  /// midnight. On a daylight saving day, `04:07` rounded down to 2 hours
  /// is `04:00`.
  ///
  /// [mode] chooses the direction, see [TimeRoundingMode]. Default is
  /// [TimeRoundingMode.nearest], where a time exactly halfway between two
  /// points of the grid is rounded up.
  ///
  /// A result past `24:00` moves to the next day at `00:00`. A UTC date
  /// returns a UTC date.
  ///
  /// A result that falls in the gap of a daylight saving change is
  /// normalized by [DateTime]. In the hour repeated when clocks go back
  /// (for example 2023-10-29 02:00–03:00 in Europe/Rome), [DateTime]
  /// picks one of the two occurrences: [TimeRoundingMode.floor] and
  /// [TimeRoundingMode.ceil] guarantee the wall clock fields of the
  /// result, not that it is before or after `this` as an instant.
  ///
  /// Throws an [ArgumentError] if [step] is not positive or does not
  /// divide a day exactly (for example 7 minutes or 25 hours).
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15, 10, 52);
  /// const step = Duration(minutes: 15);
  ///
  /// date.roundTo(step, mode: TimeRoundingMode.floor);
  /// // 2023-06-15 10:45:00.000
  ///
  /// date.roundTo(step, mode: TimeRoundingMode.ceil);
  /// // 2023-06-15 11:00:00.000
  ///
  /// date.roundTo(step);
  /// // 2023-06-15 10:45:00.000
  ///
  /// DateTime(2023, 6, 15, 23, 50).roundTo(
  ///   step,
  ///   mode: TimeRoundingMode.ceil,
  /// );
  /// // 2023-06-16 00:00:00.000
  /// ```
  DateTime roundTo(
    Duration step, {
    TimeRoundingMode mode = TimeRoundingMode.nearest,
  }) {
    final stepMicroseconds = step.inMicroseconds;
    if (stepMicroseconds <= 0 ||
        Duration.microsecondsPerDay % stepMicroseconds != 0) {
      throw _DateTimeHelperError.invalidRoundingStepError(step);
    }

    final time = hour * Duration.microsecondsPerHour +
        minute * Duration.microsecondsPerMinute +
        second * Duration.microsecondsPerSecond +
        millisecond * Duration.microsecondsPerMillisecond +
        microsecond;
    final remainder = time % stepMicroseconds;
    final floor = time - remainder;
    final rounded = switch (mode) {
      TimeRoundingMode.floor => floor,
      TimeRoundingMode.ceil =>
        remainder == 0 ? floor : floor + stepMicroseconds,
      TimeRoundingMode.nearest =>
        remainder * 2 >= stepMicroseconds ? floor + stepMicroseconds : floor,
    };

    return copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: rounded,
    );
  }

  /// check if `this` is in the future.
  ///
  /// {@macro dart_time.impure_now}
  bool get isFuture => isAfter(clock.now());

  /// check if `this` is in the past
  ///
  /// {@macro dart_time.impure_now}
  bool get isPast => isBefore(clock.now());

  /// check if `this` is a Monday
  bool get isMonday => weekday == DateTime.monday;

  /// check if `this` is a Tuesday
  bool get isTuesday => weekday == DateTime.tuesday;

  /// check if `this` is a Wednesday
  bool get isWednesday => weekday == DateTime.wednesday;

  /// check if `this` is a Thursday
  bool get isThursday => weekday == DateTime.thursday;

  /// check if `this` is a Friday
  bool get isFriday => weekday == DateTime.friday;

  /// check if `this` is a Saturday
  bool get isSaturday => weekday == DateTime.saturday;

  /// check if `this` is a Sunday
  bool get isSunday => weekday == DateTime.sunday;

  /// check if `this` is a weekend (Saturday or Sunday)
  bool get isWeekend => isSaturday || isSunday;

  /// check if `this` is a weekday (Monday to Friday)
  bool get isWeekday => !isWeekend;

  /// Get the week number of the year according to ISO 8601 standard.
  ///
  /// Returns a value between 1 and 53. Week 1 is the first week that contains
  /// at least 4 days of the new year.
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15);
  /// print(date.isoWeekOfYear); // 24
  /// ```
  int get isoWeekOfYear {
    final date = DateTime.utc(year, month, day);
    // The ISO week belongs to the year of its Thursday.
    final thursday = date.add(Duration(days: DateTime.thursday - date.weekday));
    return thursday.difference(DateTime.utc(thursday.year)).inDays ~/ 7 + 1;
  }

  /// check if the year of `this` DateTime is a leap year
  ///
  /// A leap year occurs every 4 years, except for years divisible by 100,
  /// unless they are also divisible by 400.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 1, 1).isLeapYear; // true (divisible by 4)
  /// DateTime(1900, 1, 1).isLeapYear; // false (divisible by 100, not 400)
  /// DateTime(2000, 1, 1).isLeapYear; // true (divisible by 400)
  /// ```
  bool get isLeapYear =>
      (year % 4 == 0) && ((year % 100 != 0) || (year % 400 == 0));

  /// Get the quarter (1-4) of this date
  ///
  /// Returns:
  /// - 1 for January-March
  /// - 2 for April-June
  /// - 3 for July-September
  /// - 4 for October-December
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 3, 15).quarter; // 1
  /// DateTime(2023, 7, 1).quarter;  // 3
  /// ```
  int get quarter => ((month - 1) ~/ 3) + 1;

  /// Get the start of the quarter for this date
  ///
  /// Returns the first day of the quarter at 00:00:00.000
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 7, 15).startOfQuarter; // 2023-07-01 00:00:00.000
  /// DateTime(2023, 11, 20).startOfQuarter; // 2023-10-01 00:00:00.000
  /// ```
  DateTime get startOfQuarter => copyWith(
        month: ((quarter - 1) * 3) + 1,
        day: 1,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );

  /// Get the end of the quarter for this date
  ///
  /// Returns the last day of the quarter at 23:59:59.999999
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 7, 15).endOfQuarter; // 2023-09-30 23:59:59.999999
  /// DateTime(2023, 11, 20).endOfQuarter; // 2023-12-31 23:59:59.999999
  /// ```
  DateTime get endOfQuarter {
    final nextQuarterStart = startOfQuarter.addMonths(3);
    return nextQuarterStart.subtract(const Duration(microseconds: 1));
  }

  /// check if `this` is in the same quarter as [other]
  ///
  /// Two dates are in the same quarter if they have the same quarter
  /// number and the same year.
  ///
  /// Example:
  /// ```dart
  /// final jan = DateTime(2023, 1, 15);
  /// final mar = DateTime(2023, 3, 20);
  /// final jul = DateTime(2023, 7, 10);
  ///
  /// jan.isSameQuarter(mar); // true (both Q1 2023)
  /// jan.isSameQuarter(jul); // false (Q1 vs Q3)
  /// ```
  bool isSameQuarter(DateTime other) =>
      quarter == other.quarter && year == other.year;

  /// Get the number of days in this year
  ///
  /// Returns 366 for leap years, 365 for regular years.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2020, 6, 15).daysInYear; // 366 (leap year)
  /// DateTime(2021, 6, 15).daysInYear; // 365 (regular year)
  /// ```
  int get daysInYear => isLeapYear ? 366 : 365;

  /// Get the number of days in this month
  ///
  /// Returns the correct number of days for each month,
  /// accounting for leap years.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 2, 15).daysInMonth; // 28 (non-leap year)
  /// DateTime(2020, 2, 15).daysInMonth; // 29 (leap year)
  /// DateTime(2023, 4, 15).daysInMonth; // 30 (April)
  /// DateTime(2023, 1, 15).daysInMonth; // 31 (January)
  /// ```
  int get daysInMonth {
    // day 0 of the next month is the last day of this month.
    // UTC has no daylight saving changes that could move the day.
    return DateTime.utc(year, month + 1, 0).day;
  }

  /// check if [other] is the same or after `this`
  ///
  /// {@macro dart_time.date_time.granularity}
  ///
  /// Example:
  /// ```dart
  /// final date1 = DateTime(2023, 6, 15, 14, 30);
  /// final date2 = DateTime(2023, 6, 15, 10, 15);
  /// final date3 = DateTime(2023, 6, 16, 8, 0);
  ///
  /// // Same day, later time
  /// date1.isSameOrAfter(date2, TimeGranularity.day);  // true (same day)
  /// date1.isSameOrAfter(date2, TimeGranularity.hour); // true (later hour)
  ///
  /// // Different day
  /// date3.isSameOrAfter(date1, TimeGranularity.day);  // true (next day)
  /// date1.isSameOrAfter(date3, TimeGranularity.day);  // false (previous day)
  /// ```
  bool isSameOrAfter(
    DateTime other, [
    TimeGranularity granularity = TimeGranularity.microseconds,
  ]) {
    final self = granularity._apply(this);
    final otherApplied = granularity._apply(_toSameZone(other));
    return self.isAtSameMomentAs(otherApplied) || self.isAfter(otherApplied);
  }

  /// check if `this` is after [other]
  ///
  /// {@macro dart_time.date_time.granularity}
  ///
  /// Example:
  /// ```dart
  /// final morning = DateTime(2023, 6, 15, 10, 30);
  /// final afternoon = DateTime(2023, 6, 15, 14, 45);
  /// final nextDay = DateTime(2023, 6, 16, 9, 0);
  ///
  /// // Hour-level comparison
  /// afternoon.isGranularAfter(morning, TimeGranularity.hour);  // true
  /// morning.isGranularAfter(afternoon, TimeGranularity.hour);  // false
  ///
  /// // Day-level comparison (same day = not after)
  /// afternoon.isGranularAfter(morning, TimeGranularity.day);   // false
  /// nextDay.isGranularAfter(morning, TimeGranularity.day);     // true
  /// ```
  bool isGranularAfter(
    DateTime other, [
    TimeGranularity granularity = TimeGranularity.microseconds,
  ]) =>
      granularity._apply(this).isAfter(granularity._apply(_toSameZone(other)));

  /// check if `this` is before [other]
  ///
  /// {@macro dart_time.date_time.granularity}
  ///
  /// Example:
  /// ```dart
  /// final morning = DateTime(2023, 6, 15, 10, 30);
  /// final afternoon = DateTime(2023, 6, 15, 14, 45);
  /// final yesterday = DateTime(2023, 6, 14, 16, 0);
  ///
  /// // Hour-level comparison
  /// morning.isGranularBefore(afternoon, TimeGranularity.hour);  // true
  /// afternoon.isGranularBefore(morning, TimeGranularity.hour);  // false
  ///
  /// // Day-level comparison (same day = not before)
  /// morning.isGranularBefore(afternoon, TimeGranularity.day);   // false
  /// yesterday.isGranularBefore(morning, TimeGranularity.day);   // true
  /// ```
  bool isGranularBefore(
    DateTime other, [
    TimeGranularity granularity = TimeGranularity.microseconds,
  ]) =>
      granularity._apply(this).isBefore(granularity._apply(_toSameZone(other)));

  /// check if [other] is the same or before `this`
  ///
  /// {@macro dart_time.date_time.granularity}
  ///
  /// Example:
  /// ```dart
  /// final date1 = DateTime(2023, 6, 15, 14, 30);
  /// final date2 = DateTime(2023, 6, 15, 10, 15);
  /// final date3 = DateTime(2023, 6, 14, 20, 0);
  ///
  /// // Same day, earlier time
  /// date1.isSameOrBefore(date2, TimeGranularity.day);  // true (same day)
  /// date2.isSameOrBefore(date1, TimeGranularity.hour); // true (earlier hour)
  ///
  /// // Different day
  /// date1.isSameOrBefore(date3, TimeGranularity.day);  // true (previous day)
  /// date3.isSameOrBefore(date1, TimeGranularity.day);  // false (next day)
  /// ```
  bool isSameOrBefore(
    DateTime other, [
    TimeGranularity granularity = TimeGranularity.microseconds,
  ]) {
    final self = granularity._apply(this);
    final otherApplied = granularity._apply(_toSameZone(other));
    return self.isAtSameMomentAs(otherApplied) || self.isBefore(otherApplied);
  }

  /// check if `this` is before [other]
  bool operator <(DateTime other) => isBefore(other);

  /// check if `this` is the same or before [other]
  bool operator <=(DateTime other) => isSameOrBefore(other);

  /// check if `this` is after [other]
  bool operator >(DateTime other) => isAfter(other);

  /// check if `this` is the same or after [other]
  bool operator >=(DateTime other) => isSameOrAfter(other);

  /// subtract [other] from `this`
  DateTime operator -(Duration other) => subtract(other);

  /// add [other] to `this`
  DateTime operator +(Duration other) => add(other);

  /// Returns `this` moved forward by [duration], with calendar arithmetic.
  /// The same as `duration.addTo(this)`.
  ///
  /// {@macro dart_time.iso_duration.add_to}
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 1, 31).addIsoDuration(ISODuration.parse('P1M'));
  /// // 2023-02-28 (clamped)
  ///
  /// // Europe/Rome, the day of the change to summer time (23 hours)
  /// final date = DateTime(2023, 3, 25, 14, 30);
  /// date.addIsoDuration(ISODuration.parse('P1D'));  // 2023-03-26 14:30
  /// date.addIsoDuration(ISODuration.parse('PT24H')); // 2023-03-26 15:30
  /// ```
  DateTime addIsoDuration(ISODuration duration) => duration.addTo(this);

  /// Returns `this` moved back by [duration], with calendar arithmetic.
  /// The same as `duration.subtractFrom(this)`.
  ///
  /// {@macro dart_time.iso_duration.add_to}
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 3, 31).subIsoDuration(ISODuration.parse('P1M'));
  /// // 2023-02-28 (clamped)
  /// ```
  DateTime subIsoDuration(ISODuration duration) => duration.subtractFrom(this);

  /// add [amount] years to `this`
  ///
  /// Same as [addMonths] with `amount * 12` months: if the day does not
  /// exist in the target year (February 29), it is clamped to the last day
  /// of the month. The time of day is kept, and a UTC date stays in UTC.
  ///
  /// Example:
  /// ```dart
  /// DateTime(2023, 6, 15).addYears(2); // 2025-06-15
  ///
  /// // clamped to the last day of February
  /// DateTime(2024, 2, 29).addYears(1); // 2025-02-28
  /// DateTime(2024, 2, 29).addYears(4); // 2028-02-29
  /// ```
  DateTime addYears(int amount) => addMonths(amount * 12);

  /// add [amount] months to `this`
  ///
  /// If the day does not exist in the target month, it is clamped to the
  /// last day of that month, as in Java, ECMAScript Temporal and date-fns.
  /// The time of day is kept, and a UTC date stays in UTC.
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 15);
  ///
  /// final future = date.addMonths(2);
  /// // 2023-08-15
  ///
  /// final past = date.addMonths(-3);
  /// // 2023-03-15
  ///
  /// // clamped to the last day of the month
  /// DateTime(2023, 1, 31).addMonths(1); // 2023-02-28
  /// DateTime(2024, 1, 31).addMonths(1); // 2024-02-29
  /// DateTime(2023, 5, 31).addMonths(1); // 2023-06-30
  /// ```
  DateTime addMonths(int amount) {
    final monthIndex = year * 12 + (month - 1) + amount;
    // `%` is never negative in Dart, so this also works before year 0
    final targetMonth = monthIndex % 12 + 1;
    final targetYear = (monthIndex - (targetMonth - 1)) ~/ 12;
    // day 0 of the next month is the last day of the target month
    final daysInTargetMonth = DateTime.utc(targetYear, targetMonth + 1, 0).day;
    return copyWith(
      year: targetYear,
      month: targetMonth,
      day: day < daysInTargetMonth ? day : daysInTargetMonth,
    );
  }

  /// Add [amount] days to `this` DateTime.
  ///
  /// {@template dart_time.date_time.wall_clock}
  /// [wallClock] chooses how the time moves across a daylight saving change.
  /// Default is `false`.
  ///
  /// - `wallClock: false` (default): adds exact elapsed time, like
  ///   `add(Duration(...))`. Across a daylight saving change the time shown
  ///   by the clock can shift.
  /// - `wallClock: true`: moves the calendar or clock field with `copyWith`
  ///   and keeps the time shown by the clock. For days, it is the same clock
  ///   time N days later. For hours, minutes and smaller units, the amount
  ///   is added to the clock field (`hour`, `minute`, ...) as if there were
  ///   no daylight saving change: the hands of the clock move, so the hours
  ///   added are not necessarily real hours.
  ///
  /// Use `false` for real durations (timeouts, deadlines in N hours) and
  /// `true` for calendar recurrences (same time tomorrow). [nextDay] and
  /// [previousDay] already move by a calendar day.
  ///
  /// Examples in `Europe/Rome`:
  /// ```dart
  /// // 2023-03-26: at 02:00 clocks jump to 03:00 (a 23 hour day)
  /// DateTime(2023, 3, 25, 14, 30).addDays(1); // 2023-03-26 15:30
  /// DateTime(2023, 3, 25, 14, 30).addDays(1, wallClock: true);
  /// // 2023-03-26 14:30
  /// DateTime(2023, 3, 26, 1, 30).addHours(2); // 2023-03-26 04:30
  /// DateTime(2023, 3, 26, 1, 30).addHours(2, wallClock: true);
  /// // 2023-03-26 03:30 (1 real hour)
  /// DateTime(2023, 3, 26, 1, 30).addHours(1, wallClock: true);
  /// // 2023-03-26 03:30 (02:30 does not exist)
  ///
  /// // 2023-10-29: at 03:00 clocks go back to 02:00 (a 25 hour day)
  /// DateTime(2023, 10, 28, 14, 30).addDays(1); // 2023-10-29 13:30
  /// DateTime(2023, 10, 28, 14, 30).addDays(1, wallClock: true);
  /// // 2023-10-29 14:30
  /// ```
  ///
  /// Caveats:
  /// - with `wallClock: true`, a time that does not exist (in the gap of a
  ///   daylight saving change) is moved forward by `DateTime`
  ///   (02:30 becomes 03:30), and a time that occurs twice (on 2023-10-29,
  ///   02:00 to 03:00) resolves to one of the two occurrences;
  /// - for UTC dates the two modes give the same result, because UTC has no
  ///   daylight saving changes;
  /// - the examples depend on the local time zone.
  /// {@endtemplate}
  DateTime addDays(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock ? copyWith(day: day + amount) : add(Duration(days: amount));

  /// add [amount] hours to `this` DateTime.
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime addHours(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock ? copyWith(hour: hour + amount) : add(Duration(hours: amount));

  /// add [amount] minutes to `this` DateTime.
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime addMinutes(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock
          ? copyWith(minute: minute + amount)
          : add(Duration(minutes: amount));

  /// add [amount] seconds to `this` DateTime.
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime addSeconds(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock
          ? copyWith(second: second + amount)
          : add(Duration(seconds: amount));

  /// add [amount] milliseconds to `this` DateTime.
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime addMilliseconds(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock
          ? copyWith(millisecond: millisecond + amount)
          : add(Duration(milliseconds: amount));

  /// add [amount] microseconds to `this` DateTime.
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime addMicroseconds(
    int amount, {
    bool wallClock = false,
  }) =>
      wallClock
          ? copyWith(microsecond: microsecond + amount)
          : add(Duration(microseconds: amount));

  /// subtract [amount] years from `this` DateTime.
  /// (Same as [addYears] with negative amount, so February 29 is clamped
  /// to February 28 in a non-leap year)
  DateTime subYears(int amount) => addYears(-amount);

  /// subtract [amount] months from `this` DateTime.
  /// (Same as [addMonths] with negative amount, so the day is clamped to
  /// the last day of the target month:
  /// `DateTime(2023, 3, 31).subMonths(1)` is `2023-02-28`)
  DateTime subMonths(int amount) => addMonths(-amount);

  /// subtract [amount] hours from `this` DateTime.
  /// (Same as [addHours] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subHours(
    int amount, {
    bool wallClock = false,
  }) =>
      addHours(-amount, wallClock: wallClock);

  /// subtract [amount] days from `this` DateTime.
  /// (Same as [addDays] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subDays(
    int amount, {
    bool wallClock = false,
  }) =>
      addDays(-amount, wallClock: wallClock);

  /// subtract [amount] minutes from `this` DateTime.
  /// (Same as [addMinutes] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subMinutes(
    int amount, {
    bool wallClock = false,
  }) =>
      addMinutes(-amount, wallClock: wallClock);

  /// subtract [amount] seconds from `this` DateTime.
  /// (Same as [addSeconds] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subSeconds(
    int amount, {
    bool wallClock = false,
  }) =>
      addSeconds(-amount, wallClock: wallClock);

  /// subtract [amount] milliseconds from `this` DateTime.
  /// (Same as [addMilliseconds] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subMilliseconds(
    int amount, {
    bool wallClock = false,
  }) =>
      addMilliseconds(-amount, wallClock: wallClock);

  /// subtract [amount] microseconds from `this` DateTime.
  /// (Same as [addMicroseconds] with negative amount)
  ///
  /// {@macro dart_time.date_time.wall_clock}
  DateTime subMicroseconds(
    int amount, {
    bool wallClock = false,
  }) =>
      addMicroseconds(-amount, wallClock: wallClock);

  /// get the [ClockTime] of `this` DateTime.
  ClockTime get clockTime => ClockTime(
        hour,
        minute: minute,
        second: second,
        millisecond: millisecond,
        microsecond: microsecond,
      );

  /// [other] converted to the time zone (UTC or local) of `this`
  DateTime _toSameZone(DateTime other) =>
      isUtc ? other.toUtc() : other.toLocal();

  /// Get the start of the week for this date
  DateTime _getWeekStart(int firstDayOfWeek) {
    final daysSinceWeekStart = (weekday - firstDayOfWeek) % 7;
    // calendar days, not 24 hours: a day may last 23 or 25 hours
    return addDays(-daysSinceWeekStart, wallClock: true).startOfDay;
  }
}

extension _GranularityExt on TimeGranularity {
  /// apply the granularity to [time]
  /// setting fields lower than the granularity to 0
  DateTime _apply(DateTime time) {
    return map<DateTime>(
      year: () => time.copyWith(
        month: 0,
        day: 0,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
      month: () => time.copyWith(
        day: 0,
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
      day: () => time.copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
      hour: () => time.copyWith(
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
      minute: () => time.copyWith(
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
      second: () => time.copyWith(
        millisecond: 0,
        microsecond: 0,
      ),
      milliseconds: () => time.copyWith(
        microsecond: 0,
      ),
      microseconds: () => time,
    );
  }
}

abstract class _DateTimeHelperError {
  static ArgumentError firstDayOfWeekOutOfRangeError(int firstDayOfWeek) =>
      ArgumentError.value(
        firstDayOfWeek,
        'firstDayOfWeek',
        'First day of week must be between ${DateTime.monday}'
            ' and ${DateTime.sunday}',
      );

  static ArgumentError invalidRoundingStepError(Duration step) =>
      ArgumentError.value(
        step,
        'step',
        'Step must be positive and divide a day exactly',
      );
}
