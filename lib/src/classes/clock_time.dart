import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

const _zero = 0;
const int _hoursInDay = Duration.hoursPerDay;
const int _noonHour = 24 ~/ 2;
const _morningHour = 6;
const _afternoonHour = 18;
const _eveningHour = 22;
const int _minutesInHour = Duration.minutesPerHour;
const int _secondsInMinute = Duration.secondsPerMinute;
const int _millisecondsInSecond = Duration.millisecondsPerSecond;
const int _microsecondsInMillisecond = Duration.microsecondsPerMillisecond;

/// [ClockTime] represents the time of day
/// from 00:00:00.000000 to 23:59:59.999999.
@immutable
class ClockTime {
  /// Creates a new [ClockTime] instance.
  ///
  /// {@template dart_time.clock_time.ranges}
  /// The values must be in these ranges, otherwise an [ArgumentError]
  /// is thrown:
  /// - hour between 0 and 23
  /// - minute and second between 0 and 59
  /// - millisecond and microsecond between 0 and 999
  /// {@endtemplate}
  ///
  /// Example:
  /// ```dart
  /// final time1 = ClockTime(14, minute: 30);         // 14:30:00
  /// final time2 = ClockTime(9, minute: 15, second: 30); // 09:15:30
  /// final precise = ClockTime(12, minute: 0, second: 0,
  ///                          millisecond: 500);      // 12:00:00.500
  /// ```
  factory ClockTime(
    int hour, {
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
  }) {
    minute ??= _zero;
    second ??= _zero;
    millisecond ??= _zero;
    microsecond ??= _zero;

    if (hour < _zero || hour > _hoursInDay - 1) {
      throw _ClockTimeError.hourOutOfRangeError(hour);
    }
    if (minute < _zero || minute > _minutesInHour - 1) {
      throw _ClockTimeError.minuteOutOfRangeError(minute);
    }
    if (second < _zero || second > _secondsInMinute - 1) {
      throw _ClockTimeError.secondOutOfRangeError(second);
    }
    if (millisecond < _zero || millisecond > _millisecondsInSecond - 1) {
      throw _ClockTimeError.millisecondOutOfRangeError(millisecond);
    }
    if (microsecond < _zero || microsecond > _microsecondsInMillisecond - 1) {
      throw _ClockTimeError.microsecondOutOfRangeError(microsecond);
    }

    return ClockTime._(
      hour,
      minute: minute,
      second: second,
      millisecond: millisecond,
      microsecond: microsecond,
    );
  }

  /// Parses time string formatted like Duration.toString().
  /// The string should be of form hours:minutes:seconds.microseconds
  ///
  /// Hours, minutes are REQUIRED
  /// Seconds and microseconds are OPTIONAL
  ///
  /// The fraction of the second has 1 to 6 digits. A string in another
  /// format throws an [ArgumentError].
  ///
  /// {@macro dart_time.clock_time.ranges}
  ///
  /// For example `'24:00'` and `'-1:00'` are rejected.
  ///
  /// Example:
  /// ```dart
  /// ClockTime.parse('22:09:08.007006');
  /// ClockTime.parse('22:09');
  /// ```
  factory ClockTime.parse(String time) {
    final parts = time.split(':');

    if (parts.length != 2 && parts.length != 3) {
      throw _ClockTimeError.invalidTimeFormatError(time);
    }

    int parseField(String field) {
      final value = int.tryParse(field);
      if (value == null) {
        throw _ClockTimeError.invalidTimeFormatError(time);
      }
      return value;
    }

    final hour = parseField(parts[0]);
    final minute = parseField(parts[1]);
    var second = _zero;
    // fraction of the second, in microseconds
    var fraction = _zero;

    if (parts.length == 3) {
      final secondParts = parts[2].split('.');
      if (secondParts.length > 2) {
        throw _ClockTimeError.invalidTimeFormatError(time);
      }
      second = parseField(secondParts[0]);
      if (secondParts.length == 2) {
        final digits = secondParts[1];
        if (digits.isEmpty) {
          throw _ClockTimeError.invalidTimeFormatError(time);
        }
        fraction = parseField(digits.padRight(6, '0'));
      }
    }

    // the factory validates the ranges
    return ClockTime(
      hour,
      minute: minute,
      second: second,
      millisecond: fraction ~/ _microsecondsInMillisecond,
      microsecond: fraction % _microsecondsInMillisecond,
    );
  }

  /// Create ClockTime for now (current time)
  ///
  /// {@template dart_time.impure_now}
  /// The current time comes from `clock.now()` of `package:clock`, so the
  /// result depends on when it is called. In tests, fix the current time
  /// with `withClock`:
  ///
  /// ```dart
  /// withClock(Clock.fixed(DateTime(2024, 1, 15, 10, 30)), () {
  ///   print(ClockTime.now()); // 10:30:00.000000
  /// });
  /// ```
  /// {@endtemplate}
  factory ClockTime.now() {
    final now = clock.now().toLocal();
    return ClockTime(
      now.hour,
      minute: now.minute,
      second: now.second,
      millisecond: now.millisecond,
      microsecond: now.microsecond,
    );
  }

  /// parse [json] to [ClockTime]
  factory ClockTime.fromJson(Map<String, dynamic> json) {
    return ClockTime(
      json['hour'] as int,
      minute: json['minute'] as int,
      second: json['second'] as int,
      microsecond: json['microsecond'] as int,
      millisecond: json['millisecond'] as int,
    );
  }

  /// Create ClockTime for midnight (00:00:00.000000)
  factory ClockTime.midnight() => ClockTime(_zero);

  /// Create ClockTime for noon (12:00:00.000000)
  factory ClockTime.noon() => ClockTime(_noonHour);

  const ClockTime._(
    this.hour, {
    required this.minute,
    required this.second,
    required this.millisecond,
    required this.microsecond,
  });

  /// The hour of the day.
  final int hour;

  /// The minute of the hour.
  final int minute;

  /// The second of the minute.
  final int second;

  /// The millisecond of the second.
  final int millisecond;

  /// The microsecond of the millisecond.
  final int microsecond;

  /// copy with new values
  ///
  /// Example:
  /// ```dart
  /// final original = ClockTime(14, minute: 30, second: 45);
  /// final modified = original.copyWith(hour: 15, minute: 35);
  /// // ClockTime(15, minute: 35, second: 45)
  ///
  /// final sameTime = original.copyWith();  // No changes
  /// ```
  ClockTime copyWith({
    int? hour,
    int? minute,
    int? second,
    int? millisecond,
    int? microsecond,
  }) {
    return ClockTime(
      hour ?? this.hour,
      minute: minute ?? this.minute,
      second: second ?? this.second,
      millisecond: millisecond ?? this.millisecond,
      microsecond: microsecond ?? this.microsecond,
    );
  }

  /// convert [ClockTime] to JSON
  Map<String, dynamic> toJson() => {
        'hour': hour,
        'minute': minute,
        'second': second,
        'millisecond': millisecond,
        'microsecond': microsecond,
      };

  /// check if `this` is the same as [other] clock time
  bool isAtSameTimeAs(ClockTime other) {
    final duration = toDuration();
    final otherDuration = other.toDuration();
    return duration.compareTo(otherDuration) == _zero;
  }

  /// {@template dart_time.clock_time.is_after}
  /// check if `this` is after [other] clock time
  /// {@endtemplate}
  bool isAfter(ClockTime other) {
    final duration = toDuration();
    final otherDuration = other.toDuration();
    return duration.compareTo(otherDuration) > _zero;
  }

  /// {@template dart_time.clock_time.is_before}
  /// check if `this` is before [other] clock time
  /// {@endtemplate}
  bool isBefore(ClockTime other) {
    final duration = toDuration();
    final otherDuration = other.toDuration();
    return duration.compareTo(otherDuration) < _zero;
  }

  /// {@template dart_time.clock_time.is_same_or_after}
  /// check if `this` is the same or after [other] clock time
  /// {@endtemplate}
  bool isSameOrAfter(ClockTime other) {
    return isAtSameTimeAs(other) || isAfter(other);
  }

  /// {@template dart_time.clock_time.is_same_or_before}
  /// check if `this` is the same or before [other] clock time
  /// {@endtemplate}
  bool isSameOrBefore(ClockTime other) {
    return isAtSameTimeAs(other) || isBefore(other);
  }

  /// {@macro dart_time.clock_time.is_before}
  ///
  /// (operator for [isBefore])
  bool operator <(ClockTime other) => isBefore(other);

  /// {@macro dart_time.clock_time.is_same_or_before}
  ///
  /// (operator for [isSameOrBefore])
  bool operator <=(ClockTime other) => isSameOrBefore(other);

  /// {@macro dart_time.clock_time.is_after}
  ///
  /// (operator for [isAfter])
  bool operator >(ClockTime other) => isAfter(other);

  /// {@macro dart_time.clock_time.is_same_or_after}
  ///
  /// (operator for [isSameOrAfter])
  bool operator >=(ClockTime other) => isSameOrAfter(other);

  /// subtract [other] clock time from `this`
  Duration operator -(ClockTime other) => toDuration() - other.toDuration();

  /// add [other] clock time to `this`
  Duration operator +(ClockTime other) => toDuration() + other.toDuration();

  /// convert [ClockTime] to [Duration]
  Duration toDuration() {
    return Duration(
      hours: hour,
      minutes: minute,
      seconds: second,
      microseconds: microsecond,
      milliseconds: millisecond,
    );
  }

  /// Apply `this` to [date]
  /// (same as [DateTimeHelper.copyTime])
  DateTime inDate(DateTime date) {
    return date.copyTime(this);
  }

  /// Add duration to this time, wrapping around 24 hours if necessary
  ///
  /// Example:
  /// ```dart
  /// ClockTime(23, minute: 30).add(Duration(hours: 1)); // 00:30:00
  /// ClockTime(10, minute: 45).add(Duration(minutes: 30)); // 11:15:00
  /// ```
  ClockTime add(Duration duration) {
    final totalMicroseconds =
        toDuration().inMicroseconds + duration.inMicroseconds;
    final dayMicroseconds = const Duration(days: 1).inMicroseconds;
    final wrappedMicroseconds = totalMicroseconds % dayMicroseconds;

    final wrappedDuration = Duration(microseconds: wrappedMicroseconds);
    return ClockTime(
      wrappedDuration.inHours,
      minute: wrappedDuration.inMinutes % _minutesInHour,
      second: wrappedDuration.inSeconds % _secondsInMinute,
      millisecond: wrappedDuration.inMilliseconds % _millisecondsInSecond,
      microsecond: wrappedDuration.inMicroseconds % _microsecondsInMillisecond,
    );
  }

  /// Subtract duration from this time, wrapping around 24 hours if necessary
  /// (Same as [add] with negative duration)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(1, minute: 30).subtract(Duration(hours: 2)); // 23:30:00
  /// ClockTime(10, minute: 15).subtract(Duration(minutes: 30)); // 09:45:00
  /// ```
  ClockTime subtract(Duration duration) => add(-duration);

  /// Add hours to this time, wrapping around 24 hours if necessary
  ///
  /// Example:
  /// ```dart
  /// ClockTime(22).addHours(3); // 01:00:00
  /// ClockTime(10).addHours(5); // 15:00:00
  /// ```
  ClockTime addHours(int hours) => add(Duration(hours: hours));

  /// Add minutes to this time, wrapping around 24 hours if necessary
  ///
  /// Example:
  /// ```dart
  /// ClockTime(23, minute: 45).addMinutes(30); // 00:15:00
  /// ClockTime(10, minute: 30).addMinutes(45); // 11:15:00
  /// ```
  ClockTime addMinutes(int minutes) => add(Duration(minutes: minutes));

  /// Add seconds to this time, wrapping around 24 hours if necessary
  ///
  /// Example:
  /// ```dart
  /// ClockTime(10, minute: 30, second: 30).addSeconds(45);  // 10:31:15
  /// ClockTime(23, minute: 59, second: 30).addSeconds(45);  // 00:00:15 (next day)
  /// ```
  ClockTime addSeconds(int seconds) => add(Duration(seconds: seconds));

  /// Format as 12-hour time with AM/PM
  ///
  /// Example:
  /// ```dart
  /// ClockTime(0).format12Hour; // "12:00 AM"
  /// ClockTime(13, minute: 30).format12Hour; // "1:30 PM"
  /// ClockTime(23, minute: 45).format12Hour; // "11:45 PM"
  /// ```
  String get format12Hour {
    final period = hour < _noonHour ? 'AM' : 'PM';
    final displayHour = hour == _zero
        ? _noonHour
        : (hour > _noonHour ? hour - _noonHour : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  /// Format as HH:MM (24-hour format)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(9, minute: 5).format24Hour; // "09:05"
  /// ClockTime(15, minute: 30).format24Hour; // "15:30"
  /// ```
  String get format24Hour {
    return '${hour.toString().padLeft(2, '0')}'
        ':${minute.toString().padLeft(2, '0')}';
  }

  /// Format as HH:MM:SS
  ///
  /// Example:
  /// ```dart
  /// ClockTime(9, minute: 5, second: 30).formatWithSeconds; // "09:05:30"
  /// ```
  String get formatWithSeconds {
    return '$format24Hour:${second.toString().padLeft(2, '0')}';
  }

  /// Check if this is morning time (06:00-11:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(8).isMorning;   // true
  /// ClockTime(14).isMorning;  // false
  /// ClockTime(5).isMorning;   // false (night)
  /// ```
  bool get isMorning => hour >= _morningHour && hour < _noonHour;

  /// Check if this is afternoon time (12:00-17:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(14).isAfternoon;  // true
  /// ClockTime(10).isAfternoon;  // false
  /// ClockTime(19).isAfternoon;  // false (evening)
  /// ```
  bool get isAfternoon => hour >= _noonHour && hour < _afternoonHour;

  /// Check if this is evening time (18:00-21:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(19).isEvening;  // true
  /// ClockTime(14).isEvening;  // false
  /// ClockTime(23).isEvening;  // false (night)
  /// ```
  bool get isEvening => hour >= _afternoonHour && hour < _eveningHour;

  /// Check if this is night time (22:00-05:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(23).isNight;  // true
  /// ClockTime(2).isNight;   // true
  /// ClockTime(14).isNight;  // false
  /// ```
  bool get isNight => hour >= _eveningHour || hour < _morningHour;

  /// Check if this is AM (00:00-11:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(9).isAM;   // true
  /// ClockTime(14).isAM;  // false
  /// ClockTime(0).isAM;   // true (midnight)
  /// ```
  bool get isAM => hour < _noonHour;

  /// Check if this is PM (12:00-23:59)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(14).isPM;  // true
  /// ClockTime(9).isPM;   // false
  /// ClockTime(12).isPM;  // true (noon)
  /// ```
  bool get isPM => hour >= _noonHour;

  /// Get the time period as a string
  ///
  /// Returns "morning", "afternoon", "evening", or "night"
  ///
  /// Example:
  /// ```dart
  /// ClockTime(8).period; // "morning"
  /// ClockTime(14).period; // "afternoon"
  /// ClockTime(19).period; // "evening"
  /// ClockTime(23).period; // "night"
  /// ```
  String get period {
    if (isMorning) return 'morning';
    if (isAfternoon) return 'afternoon';
    if (isEvening) return 'evening';
    return 'night';
  }

  /// Get total minutes since midnight
  ///
  /// Example:
  /// ```dart
  /// ClockTime(1, minute: 30).minutesSinceMidnight; // 90
  /// ClockTime(12).minutesSinceMidnight; // 720
  /// ```
  int get minutesSinceMidnight => hour * _minutesInHour + minute;

  /// Get total seconds since midnight
  ///
  /// Example:
  /// ```dart
  /// ClockTime(0, minute: 1, second: 30).secondsSinceMidnight; // 90
  /// ```
  int get secondsSinceMidnight =>
      minutesSinceMidnight * _secondsInMinute + second;

  /// Get minutes until midnight (next day)
  ///
  /// Example:
  /// ```dart
  /// ClockTime(23, minute: 30).minutesUntilMidnight; // 30
  /// ClockTime(0).minutesUntilMidnight; // 1440 (24 hours)
  /// ```
  int get minutesUntilMidnight =>
      (_hoursInDay * _minutesInHour) - minutesSinceMidnight;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ClockTime &&
            hour == other.hour &&
            minute == other.minute &&
            second == other.second &&
            millisecond == other.millisecond &&
            microsecond == other.microsecond);
  }

  @override
  int get hashCode => Object.hashAll(
        [
          hour,
          minute,
          second,
          millisecond,
          microsecond,
        ],
      );

  @override
  String toString() {
    final micro = millisecond * _microsecondsInMillisecond + microsecond;
    return '${hour.toString().padLeft(2, '0')}'
        ':${minute.toString().padLeft(2, '0')}'
        ':${second.toString().padLeft(2, '0')}'
        '.${micro.toString().padLeft(6, '0')}';
  }
}

abstract class _ClockTimeError {
  static ArgumentError hourOutOfRangeError(int hour) => ArgumentError.value(
        hour,
        'hour',
        'Hour must be between $_zero'
            ' and ${_hoursInDay - 1}',
      );

  static ArgumentError minuteOutOfRangeError(int minute) => ArgumentError.value(
        minute,
        'minute',
        'Minute must be between $_zero'
            ' and ${_minutesInHour - 1}',
      );

  static ArgumentError secondOutOfRangeError(int second) => ArgumentError.value(
        second,
        'second',
        'Second must be between $_zero'
            ' and ${_secondsInMinute - 1}',
      );

  static ArgumentError millisecondOutOfRangeError(int millisecond) =>
      ArgumentError.value(
        millisecond,
        'millisecond',
        'Millisecond must be between $_zero'
            ' and ${_millisecondsInSecond - 1}',
      );

  static ArgumentError microsecondOutOfRangeError(int microsecond) =>
      ArgumentError.value(
        microsecond,
        'microsecond',
        'Microsecond must be between $_zero'
            ' and ${_microsecondsInMillisecond - 1}',
      );

  static ArgumentError invalidTimeFormatError(String time) =>
      ArgumentError.value(
        time,
        'time',
        'Invalid time format',
      );
}
