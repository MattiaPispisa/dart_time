import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

/// [ClockTimeInterval] represents an interval of [ClockTime]s.
@immutable
class ClockTimeInterval {
  /// Creates a new [ClockTimeInterval] instance.
  ///
  /// Example:
  /// ```dart
  /// // Working hours: 9 AM to 5 PM
  /// final workHours = ClockTimeInterval(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  ///
  /// // Night shift: 10 PM to 6 AM (crosses midnight)
  /// final nightShift = ClockTimeInterval(
  ///   start: ClockTime(22),
  ///   end: ClockTime(6),
  /// );
  /// ```
  const ClockTimeInterval({
    required this.start,
    required this.end,
  });

  /// the start of the interval
  final ClockTime start;

  /// the end of the interval
  final ClockTime end;

  /// Returns the effective date-time interval for this clock-time interval
  /// on the given [date].
  ///
  /// For a clock-time interval within the same day returns the same day.
  /// For overnight shifts (e.g., 22:00-06:00), the end time is moved
  /// to the next day.
  ///
  /// Example:
  /// ```dart
  /// final dayShift = ClockTimeInterval(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  /// final nightShift = ClockTimeInterval(
  ///   start: ClockTime(22),
  ///   end: ClockTime(6),
  /// );
  ///
  /// final monday = DateTime(2023, 6, 12);
  ///
  /// // Day shift: same day
  /// final dayInterval = dayShift.effectiveInterval(monday);
  /// // Returns: 2023-06-12 09:00 to 2023-06-12 17:00
  ///
  /// // Night shift: crosses midnight
  /// final nightInterval = nightShift.effectiveInterval(monday);
  /// // Returns: 2023-06-12 22:00 to 2023-06-13 06:00
  /// ```
  DateTimeInterval effectiveInterval(DateTime date) {
    final startDateTime = date.copyTime(start);

    if (end.isBefore(start)) {
      // Overnight shift: end time is on the next calendar day. The end is
      // built on that day, so a daylight saving gap on the start day does
      // not move it.
      return DateTimeInterval(
        start: startDateTime,
        end: date.addDays(1, wallClock: true).copyTime(end),
      );
    } else {
      // Regular shift: same day
      return DateTimeInterval(
        start: startDateTime,
        end: date.copyTime(end),
      );
    }
  }

  /// check if [date] is within the interval
  ///
  /// Example:
  /// ```dart
  /// final workHours = ClockTimeInterval(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  ///
  /// final morning = DateTime(2023, 6, 15, 10, 30);  // 10:30 AM
  /// final evening = DateTime(2023, 6, 15, 20, 30);  // 8:30 PM
  ///
  /// workHours.includes(morning);  // true
  /// workHours.includes(evening);  // false
  ///
  /// // Works with midnight-crossing intervals
  /// final nightShift = ClockTimeInterval(
  ///   start: ClockTime(22),
  ///   end: ClockTime(6),
  /// );
  /// final midnight = DateTime(2023, 6, 15, 2, 0);  // 2:00 AM
  /// nightShift.includes(midnight);  // true
  /// ```
  bool includes(DateTime date) {
    var startDate = date.copyTime(start);
    var endDate = date.copyTime(end);

    if (end.isBefore(start)) {
      // the other bound is built directly on the previous or next calendar
      // day, so a daylight saving gap on the day of [date] does not move it
      if (start.isAfter(date.clockTime)) {
        startDate = date.addDays(-1, wallClock: true).copyTime(start);
      } else {
        endDate = date.addDays(1, wallClock: true).copyTime(end);
      }
    }

    return startDate <= date && date <= endDate;
  }

  @override
  String toString() {
    return 'start: $start --- end: $end';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ClockTimeInterval &&
            start == other.start &&
            end == other.end);
  }

  @override
  int get hashCode => Object.hashAll([
        start,
        end,
      ]);
}
