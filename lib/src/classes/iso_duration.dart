import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

/// ISO 8601 duration `PnYnMnWnDTnHnMnS`.
///
/// - an optional leading sign (`+` or `-`), from the ISO 8601-2 extension
/// - every component is an unsigned integer of one or more digits
/// - the components are optional, but at least one must be present
/// - `T` must be followed by at least one time component
/// - weeks may be combined with the other components (ISO 8601-2)
/// - hours, minutes and seconds may have a decimal fraction of 1 to 9 digits
///   after `.` or `,`. Only the last component may have it, which
///   [ISODuration.tryParse] checks (as in ECMAScript Temporal)
///
/// Groups: 1 sign, 2 years, 3 months, 4 weeks, 5 days,
/// 6 hours, 7 hours fraction, 8 minutes, 9 minutes fraction,
/// 10 seconds, 11 seconds fraction.
final _kRegExpIsoDuration = RegExp(
  r'^([+-])?P(?!$)'
  '(?:([0-9]+)Y)?(?:([0-9]+)M)?(?:([0-9]+)W)?(?:([0-9]+)D)?'
  '(?:T(?=[0-9])'
  '(?:([0-9]+)(?:[.,]([0-9]{1,9}))?H)?'
  '(?:([0-9]+)(?:[.,]([0-9]{1,9}))?M)?'
  '(?:([0-9]+)(?:[.,]([0-9]{1,9}))?S)?'
  r')?$',
);

/// [ISODuration] is the [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601) duration.
///
/// Supports both positive and negative durations according
/// to ISO 8601 standard.
///
/// Negative durations are prefixed with a minus sign (-).
@immutable
class ISODuration {
  /// Creates a new [ISODuration] instance.
  ///
  /// All components can be negative. If any component is negative,
  /// the entire duration is considered negative.
  factory ISODuration({
    int? years,
    int? months,
    int? weeks,
    int? days,
    int? minutes,
    int? hours,
    int? seconds,
    int? milliseconds,
    int? microseconds,
  }) {
    return ISODuration._(
      years: years ?? 0,
      months: months ?? 0,
      weeks: weeks ?? 0,
      days: days ?? 0,
      minutes: minutes ?? 0,
      hours: hours ?? 0,
      seconds: seconds ?? 0,
      milliseconds: milliseconds ?? 0,
      microseconds: microseconds ?? 0,
    );
  }

  /// parse [isoString] following [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601)
  ///
  /// {@template dart_time.iso_duration.invalid_format}
  /// if [isoString] does not follow correct format,
  /// an [ArgumentError] is thrown.
  /// {@endtemplate}
  ///
  /// {@template dart_time.iso_duration.format}
  /// Supports negative durations prefixed with '-' (e.g., '-P1Y2M3D').
  ///
  /// The last component may have a decimal fraction of 1 to 9 digits,
  /// after `.` or `,`, if it is hours, minutes or seconds.
  /// The fraction is spread over the smaller components, down to
  /// [microseconds]; digits below the microsecond are dropped,
  /// as [DateTime.parse] does:
  /// ```dart
  /// ISODuration.parse('PT0.5S');  // milliseconds: 500
  /// ISODuration.parse('PT1,25M'); // minutes: 1, seconds: 15
  /// ISODuration.parse('PT1.5H');  // hours: 1, minutes: 30
  /// ```
  ///
  /// Not supported, and rejected:
  /// - an empty duration (`P`, `PT`) or a designator without digits (`PY`)
  /// - a fraction on years, months, weeks or days (`P1.5D`), whose length
  ///   is not fixed, or on a component that is not the last (`PT1.5H30M`)
  /// - signs on single components (`P-5D`)
  /// - components too large for an [int]
  /// {@endtemplate}
  factory ISODuration.parse(String isoString) {
    final duration = tryParse(isoString);
    if (duration == null) {
      throw _ISODurationError.invalidIsoStringError(isoString);
    }
    return duration;
  }

  /// parse [json] to [ISODuration]
  ///
  /// Example:
  /// ```dart
  /// final json = {
  ///   'years': 1,
  ///   'months': 6,
  ///   'days': 15,
  ///   'hours': 4,
  ///   'minutes': 30,
  ///   'seconds': 0,
  ///   'weeks': 0,
  /// };
  /// final duration = ISODuration.fromJson(json);
  /// // ISODuration(years: 1, months: 6, days: 15, hours: 4, minutes: 30)
  /// ```
  ///
  /// `milliseconds` and `microseconds` are optional, and default to `0`.
  factory ISODuration.fromJson(Map<String, dynamic> json) {
    return ISODuration(
      years: json['years'] as int,
      months: json['months'] as int,
      weeks: json['weeks'] as int,
      days: json['days'] as int,
      hours: json['hours'] as int,
      minutes: json['minutes'] as int,
      seconds: json['seconds'] as int,
      milliseconds: json['milliseconds'] as int?,
      microseconds: json['microseconds'] as int?,
    );
  }

  /// Returns the calendar duration that moves [start] to [end], as the
  /// ECMAScript Temporal `until` with `largestUnit: 'year'`.
  ///
  /// [end] is first converted to the time zone of [start]. Then, walking
  /// from [start] towards [end]:
  /// 1. the largest number of whole months (with the clamp to the end of
  ///    the month of [DateTimeHelper.addMonths]) that does not go past
  ///    [end], written as years and months;
  /// 2. the largest number of calendar days (`addDays(n, wallClock: true)`,
  ///    which keep the clock time) that does not go past [end];
  /// 3. the rest, as exact elapsed time, written as hours, minutes,
  ///    seconds, milliseconds and microseconds.
  ///
  /// [weeks] is always `0`. All the components have the same sign:
  /// negative if [end] is before [start]. If [start] and [end] are the same
  /// moment, the duration is zero.
  ///
  /// The result goes back to [end] with [addTo]:
  /// `start.addIsoDuration(ISODuration.between(start, end))` is at the same
  /// moment as [end], always, because [addTo] applies the same steps.
  /// If a point reached by the months and days steps falls in the gap or
  /// in the repeated hour of a daylight saving change, [DateTime]
  /// normalizes it: the result still goes back to [end], but its months
  /// and days may not be the largest possible.
  ///
  /// Example:
  /// ```dart
  /// ISODuration.between(DateTime(2023, 1, 31), DateTime(2023, 2, 28));
  /// // P1M (clamped)
  /// ISODuration.between(DateTime(2023, 1, 31), DateTime(2023, 3, 1));
  /// // P1M1D
  /// ISODuration.between(
  ///   DateTime(2020, 3, 15, 10),
  ///   DateTime(2023, 5, 20, 12, 30),
  /// ); // P3Y2M5DT2H30M
  /// ISODuration.between(DateTime(2023, 3, 31), DateTime(2023, 2, 28));
  /// // -P1M
  ///
  /// // Europe/Rome, the day of the change to summer time (23 hours)
  /// ISODuration.between(
  ///   DateTime(2023, 3, 25, 14, 30),
  ///   DateTime(2023, 3, 26, 14, 30),
  /// ); // P1D
  /// ```
  factory ISODuration.between(DateTime start, DateTime end) {
    final target = start.isUtc ? end.toUtc() : end.toLocal();
    if (target.isAtSameMomentAs(start)) {
      return ISODuration();
    }
    final sign = target.isAfter(start) ? 1 : -1;
    // true if [date] goes past [target] in the direction of [sign]
    bool isPast(DateTime date) => date.compareTo(target) * sign > 0;

    // months. The estimate lands in the month of [target], so one more
    // month is always past it: only a step back may be needed
    var months = (target.year - start.year) * 12 + (target.month - start.month);
    while (isPast(start.addMonths(months))) {
      months -= sign;
    }
    final mid = start.addMonths(months);

    // calendar days. The estimate lands on the day of [target], so one more
    // day is always past it: only a step back may be needed
    var days = DateTime.utc(target.year, target.month, target.day)
        .difference(DateTime.utc(mid.year, mid.month, mid.day))
        .inDays;
    while (isPast(mid.addDays(days, wallClock: true))) {
      days -= sign;
    }
    final mid2 = mid.addDays(days, wallClock: true);

    // exact time, split on absolute values: on the web `-0` would print
    // as `-0.0`, so the sign is applied with `0 - x`
    final rest = target.difference(mid2).inMicroseconds.abs();
    final absMonths = months.abs();
    int signed(int value) => sign > 0 ? value : 0 - value;
    return ISODuration(
      years: signed(absMonths ~/ 12),
      months: signed(absMonths % 12),
      days: signed(days.abs()),
      hours: signed(rest ~/ Duration.microsecondsPerHour),
      minutes: signed(
        rest % Duration.microsecondsPerHour ~/ Duration.microsecondsPerMinute,
      ),
      seconds: signed(
        rest % Duration.microsecondsPerMinute ~/ Duration.microsecondsPerSecond,
      ),
      milliseconds: signed(
        rest %
            Duration.microsecondsPerSecond ~/
            Duration.microsecondsPerMillisecond,
      ),
      microseconds: signed(rest % Duration.microsecondsPerMillisecond),
    );
  }

  const ISODuration._({
    required this.years,
    required this.months,
    required this.weeks,
    required this.days,
    required this.minutes,
    required this.hours,
    required this.seconds,
    required this.milliseconds,
    required this.microseconds,
  });

  /// try to parse [isoString] following [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601)
  ///
  /// returns null if [isoString] does not follow correct format.
  ///
  /// {@macro dart_time.iso_duration.format}
  static ISODuration? tryParse(String isoString) {
    final match = _kRegExpIsoDuration.firstMatch(isoString);
    if (match == null) {
      return null;
    }

    final hoursFraction = match.group(7);
    final minutesFraction = match.group(9);
    final secondsFraction = match.group(11);

    // only the last component may have a fraction
    if (hoursFraction != null &&
            (match.group(8) != null || match.group(10) != null) ||
        minutesFraction != null && match.group(10) != null) {
      return null;
    }

    final values = <int>[];
    // years, months, weeks, days, hours, minutes, seconds
    for (final group in const [2, 3, 4, 5, 6, 8, 10]) {
      final digits = match.group(group);
      final value = digits == null ? 0 : int.tryParse(digits);
      // too large for an int
      if (value == null) {
        return null;
      }
      values.add(value);
    }
    var [years, months, weeks, days, hours, minutes, seconds] = values;

    // spread the fraction of the last component over the smaller ones
    final fractionMicroseconds =
        switch ((hoursFraction, minutesFraction, secondsFraction)) {
      (final String fraction, _, _) =>
        _fractionToMicroseconds(fraction, Duration.secondsPerHour),
      (_, final String fraction, _) =>
        _fractionToMicroseconds(fraction, Duration.secondsPerMinute),
      (_, _, final String fraction) => _fractionToMicroseconds(fraction, 1),
      _ => 0,
    };
    minutes += fractionMicroseconds ~/ Duration.microsecondsPerMinute;
    seconds += fractionMicroseconds %
        Duration.microsecondsPerMinute ~/
        Duration.microsecondsPerSecond;
    final milliseconds = fractionMicroseconds %
        Duration.microsecondsPerSecond ~/
        Duration.microsecondsPerMillisecond;
    final microseconds =
        fractionMicroseconds % Duration.microsecondsPerMillisecond;

    final sign = match.group(1) == '-' ? -1 : 1;
    return ISODuration(
      years: sign * years,
      months: sign * months,
      weeks: sign * weeks,
      days: sign * days,
      hours: sign * hours,
      minutes: sign * minutes,
      seconds: sign * seconds,
      milliseconds: sign * milliseconds,
      microseconds: sign * microseconds,
    );
  }

  /// years
  final int years;

  /// months
  final int months;

  /// weeks
  final int weeks;

  /// days
  final int days;

  /// minutes
  final int minutes;

  /// hours
  final int hours;

  /// seconds
  final int seconds;

  /// milliseconds
  final int milliseconds;

  /// microseconds
  final int microseconds;

  /// Returns true if this duration is negative.
  /// A duration is considered negative if any of its components is negative.
  bool get isNegative =>
      years < 0 ||
      months < 0 ||
      weeks < 0 ||
      days < 0 ||
      hours < 0 ||
      minutes < 0 ||
      seconds < 0 ||
      milliseconds < 0 ||
      microseconds < 0;

  /// Returns true if this duration is positive.
  /// A duration is considered positive if any of its components is positive.
  bool get isPositive =>
      years > 0 ||
      months > 0 ||
      weeks > 0 ||
      days > 0 ||
      hours > 0 ||
      minutes > 0 ||
      seconds > 0 ||
      milliseconds > 0 ||
      microseconds > 0;

  /// Returns true if this duration is zero (all components are zero).
  bool get isZero =>
      years == 0 &&
      months == 0 &&
      weeks == 0 &&
      days == 0 &&
      hours == 0 &&
      minutes == 0 &&
      seconds == 0 &&
      milliseconds == 0 &&
      microseconds == 0;

  @override
  bool operator ==(Object other) =>
      other is ISODuration &&
      years == other.years &&
      months == other.months &&
      weeks == other.weeks &&
      days == other.days &&
      hours == other.hours &&
      minutes == other.minutes &&
      seconds == other.seconds &&
      milliseconds == other.milliseconds &&
      microseconds == other.microseconds;

  @override
  int get hashCode => Object.hashAll([
        years,
        months,
        weeks,
        days,
        hours,
        minutes,
        seconds,
        milliseconds,
        microseconds,
      ]);

  @override
  String toString() {
    return 'years: $years, months: $months, weeks: $weeks,'
        ' days: $days, hours: $hours, minutes: $minutes, seconds: $seconds,'
        ' milliseconds: $milliseconds, microseconds: $microseconds';
  }

  /// convert [ISODuration] to ISO 8601 string format
  ///
  /// {@template dart_time.iso_duration.to_iso}
  /// returns a string following [ISO 8601](https://en.wikipedia.org/wiki/ISO_8601)
  /// Negative durations are prefixed with '-'.
  ///
  /// Milliseconds and microseconds are written as a decimal fraction
  /// of the seconds, without trailing zeros (`PT1.5S`).
  /// {@endtemplate}
  String toIso() {
    final buffer = StringBuffer();

    // Add negative sign if needed
    if (isNegative) {
      buffer.write('-');
    }

    buffer.write('P');

    // Use absolute values for output since sign is handled at the beginning
    final absYears = years.abs();
    final absMonths = months.abs();
    final absWeeks = weeks.abs();
    final absDays = days.abs();
    final absHours = hours.abs();
    final absMinutes = minutes.abs();
    // seconds with their fraction, in microseconds
    final absSecondsMicroseconds = (seconds * Duration.microsecondsPerSecond +
            milliseconds * Duration.microsecondsPerMillisecond +
            microseconds)
        .abs();

    if (absYears > 0) {
      buffer.write('${absYears}Y');
    }

    if (absMonths > 0) {
      buffer.write('${absMonths}M');
    }

    if (absWeeks > 0) {
      buffer.write('${absWeeks}W');
    }

    if (absDays > 0) {
      buffer.write('${absDays}D');
    }

    if (absHours > 0 || absMinutes > 0 || absSecondsMicroseconds > 0) {
      buffer.write('T');

      if (absHours > 0) {
        buffer.write('${absHours}H');
      }

      if (absMinutes > 0) {
        buffer.write('${absMinutes}M');
      }

      if (absSecondsMicroseconds > 0) {
        buffer
          ..write(absSecondsMicroseconds ~/ Duration.microsecondsPerSecond)
          ..write(
            _fractionToString(
              absSecondsMicroseconds % Duration.microsecondsPerSecond,
            ),
          )
          ..write('S');
      }
    }

    // if no components were added, return P0D (or -P0D for negative)
    if (buffer.toString() == 'P' || buffer.toString() == '-P') {
      buffer.write('0D');
    }

    return buffer.toString();
  }

  /// convert [ISODuration] to [Duration]
  ///
  /// Note: years and months are ignored, as they cannot be converted to a
  /// fixed duration without a specific date, and every day (and week) counts
  /// as exactly 24 hours, even across a daylight saving change.
  /// For calendar arithmetic on a date use [addTo] or
  /// `DateTime.addIsoDuration`, which add months and days on the calendar.
  ///
  /// Example:
  /// ```dart
  /// final isoDuration = ISODuration(days: 3, hours: 4, minutes: 30);
  /// final duration = isoDuration.toDuration();
  /// // Duration(days: 3, hours: 4, minutes: 30)
  ///
  /// final withWeeks = ISODuration(weeks: 2, days: 1);
  /// final duration2 = withWeeks.toDuration();
  /// // Duration(days: 15)  // 2 weeks + 1 day = 15 days
  /// ```
  Duration toDuration() {
    return Duration(
      days: days + (weeks * 7),
      hours: hours,
      minutes: minutes,
      seconds: seconds,
      milliseconds: milliseconds,
      microseconds: microseconds,
    );
  }

  /// Returns [date] moved forward by this duration, with calendar arithmetic
  /// (as in ECMAScript Temporal).
  ///
  /// {@template dart_time.iso_duration.add_to}
  /// The components are applied in three steps, each with its own sign:
  /// 1. years and months together, as `years * 12 + months` months with
  ///    [DateTimeHelper.addMonths]: if the day does not exist in the target
  ///    month, it is clamped once to the last day of that month;
  /// 2. weeks and days together, as `weeks * 7 + days` calendar days:
  ///    the time shown by the clock is kept, even across a daylight saving
  ///    change (`addDays(n, wallClock: true)`);
  /// 3. hours, minutes, seconds, milliseconds and microseconds as exact
  ///    elapsed time (`add(Duration(...))`).
  ///
  /// So `P1D` and `PT24H` differ on a daylight saving day. If a calendar
  /// step lands on a wall-clock time that does not exist (in the gap of a
  /// daylight saving change), [DateTime] normalizes it, usually by moving
  /// it forward by the size of the gap. A UTC date stays in UTC.
  /// {@endtemplate}
  ///
  /// Example:
  /// ```dart
  /// ISODuration.parse('P1M').addTo(DateTime(2023, 1, 31));
  /// // 2023-02-28 (clamped)
  /// ISODuration.parse('P1Y1M').addTo(DateTime(2024, 2, 29));
  /// // 2025-03-29 (13 months, a single clamp)
  /// ISODuration.parse('P1M1D').addTo(DateTime(2023, 1, 31));
  /// // 2023-03-01
  ///
  /// // Europe/Rome, the day of the change to summer time (23 hours)
  /// final date = DateTime(2023, 3, 25, 14, 30);
  /// ISODuration.parse('P1D').addTo(date);  // 2023-03-26 14:30
  /// ISODuration.parse('PT24H').addTo(date); // 2023-03-26 15:30
  /// ```
  DateTime addTo(DateTime date) {
    var result = date;
    final totalMonths = years * 12 + months;
    if (totalMonths != 0) {
      result = result.addMonths(totalMonths);
    }
    final totalDays = weeks * 7 + days;
    if (totalDays != 0) {
      result = result.addDays(totalDays, wallClock: true);
    }
    return result.add(
      Duration(
        hours: hours,
        minutes: minutes,
        seconds: seconds,
        milliseconds: milliseconds,
        microseconds: microseconds,
      ),
    );
  }

  /// Returns [date] moved back by this duration: the same as
  /// `negate().addTo(date)`.
  ///
  /// {@macro dart_time.iso_duration.add_to}
  ///
  /// Example:
  /// ```dart
  /// ISODuration.parse('P1M').subtractFrom(DateTime(2023, 3, 31));
  /// // 2023-02-28 (clamped)
  /// ISODuration.parse('-P1D').subtractFrom(DateTime(2023, 3, 31));
  /// // 2023-04-01
  /// ```
  DateTime subtractFrom(DateTime date) => negate().addTo(date);

  /// Returns a new [ISODuration] with every component negated:
  /// a positive duration becomes negative, and vice versa.
  /// A zero duration stays zero.
  ///
  /// Example:
  /// ```dart
  /// ISODuration.parse('P1M2D').negate().toIso(); // '-P1M2D'
  /// ISODuration.parse('-PT1.5S').negate(); // ISODuration.parse('PT1.5S')
  /// ```
  ISODuration negate() {
    // `0 - x` instead of `-x`: on the web `-0` would print as `-0.0`
    return ISODuration(
      years: 0 - years,
      months: 0 - months,
      weeks: 0 - weeks,
      days: 0 - days,
      hours: 0 - hours,
      minutes: 0 - minutes,
      seconds: 0 - seconds,
      milliseconds: 0 - milliseconds,
      microseconds: 0 - microseconds,
    );
  }

  /// The same as [negate].
  ///
  /// Example:
  /// ```dart
  /// -ISODuration.parse('-PT1.5S'); // ISODuration.parse('PT1.5S')
  /// -ISODuration.parse('P1M2D');   // ISODuration.parse('-P1M2D')
  /// ```
  ISODuration operator -() => negate();

  /// Returns a new [ISODuration] with every component multiplied by
  /// [factor]. All the components keep the same sign: a [factor] of `0`
  /// gives a zero duration, and a negative [factor] gives the negated
  /// multiple.
  ///
  /// Example:
  /// ```dart
  /// (ISODuration.parse('P1M2D') * 3).toIso(); // 'P3M6D'
  /// (ISODuration.parse('PT0.25S') * -2).toIso(); // '-PT0.5S'
  /// (ISODuration.parse('P1Y') * 0).isZero; // true
  /// ```
  ISODuration operator *(int factor) {
    // on the web `0 * -2` is `-0`, which would print as `-0.0`
    int times(int value) {
      final result = value * factor;
      return result == 0 ? 0 : result;
    }

    return ISODuration(
      years: times(years),
      months: times(months),
      weeks: times(weeks),
      days: times(days),
      hours: times(hours),
      minutes: times(minutes),
      seconds: times(seconds),
      milliseconds: times(milliseconds),
      microseconds: times(microseconds),
    );
  }

  /// copy with new values
  ///
  /// Example:
  /// ```dart
  /// final original = ISODuration(years: 1, months: 2, days: 3);
  ///
  /// final modified = original.copyWith(years: 2, days: 5);
  /// // ISODuration(years: 2, months: 2, days: 5)
  ///
  /// final onlyMonths = original.copyWith(years: 0, days: 0);
  /// // ISODuration(years: 0, months: 2, days: 0)
  /// ```
  ISODuration copyWith({
    int? years,
    int? months,
    int? weeks,
    int? days,
    int? minutes,
    int? hours,
    int? seconds,
    int? milliseconds,
    int? microseconds,
  }) {
    return ISODuration(
      years: years ?? this.years,
      months: months ?? this.months,
      weeks: weeks ?? this.weeks,
      days: days ?? this.days,
      minutes: minutes ?? this.minutes,
      hours: hours ?? this.hours,
      seconds: seconds ?? this.seconds,
      milliseconds: milliseconds ?? this.milliseconds,
      microseconds: microseconds ?? this.microseconds,
    );
  }

  /// convert [ISODuration] to JSON
  Map<String, dynamic> toJson() => {
        'years': years,
        'months': months,
        'weeks': weeks,
        'days': days,
        'minutes': minutes,
        'hours': hours,
        'seconds': seconds,
        'milliseconds': milliseconds,
        'microseconds': microseconds,
      };
}

/// [fraction] digits (1 to 9) of a unit of [unitSeconds] seconds,
/// in microseconds. Digits below the microsecond are dropped.
int _fractionToMicroseconds(String fraction, int unitSeconds) {
  // billionths of the unit. At most 999999999 * 3600 / 1000:
  // small enough to be exact on the web too
  final billionths = int.parse(fraction.padRight(9, '0'));
  return billionths * unitSeconds ~/ 1000;
}

/// [microseconds] (0 to 999999) as a decimal fraction of a second,
/// without trailing zeros: `.5` for 500000, empty for 0.
String _fractionToString(int microseconds) {
  if (microseconds == 0) {
    return '';
  }
  final digits = microseconds.toString().padLeft(6, '0');
  return '.${digits.replaceFirst(RegExp(r'0+$'), '')}';
}

abstract class _ISODurationError {
  static ArgumentError invalidIsoStringError(String isoString) =>
      ArgumentError.value(
        isoString,
        'isoString',
        'String does not follow correct format',
      );
}
