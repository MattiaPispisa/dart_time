import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

/// [ClockTimeRange] represents a range of [ClockTime]s.
@immutable
class ClockTimeRange {
  /// Creates a new [ClockTimeRange] instance.
  ///
  /// Example:
  /// ```dart
  /// // Working hours: 9 AM to 5 PM
  /// final workHours = ClockTimeRange(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  ///
  /// // Night shift: 10 PM to 6 AM (crosses midnight)
  /// final nightShift = ClockTimeRange(
  ///   start: ClockTime(22),
  ///   end: ClockTime(6),
  /// );
  /// ```
  const ClockTimeRange({
    required this.start,
    required this.end,
  });

  /// the start of the range
  final ClockTime start;

  /// the end of the range
  final ClockTime end;

  /// Returns the effective date range for this time range on the given [date].
  ///
  /// For time range within the same day returns the same day.
  /// For overnight shifts (e.g., 22:00-06:00), the end time is moved
  /// to the next day.
  ///
  /// Example:
  /// ```dart
  /// final timeRange = ClockTimeRange(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  /// final nightRange = ClockTimeRange(
  ///   start: ClockTime(22),
  ///   end: ClockTime(6),
  /// );
  ///
  /// final monday = DateTime(2023, 6, 12);
  ///
  /// // Day shift: same day
  /// final dayRange = timeRange.effectiveRange(monday);
  /// // Returns: 2023-06-12 09:00 to 2023-06-12 17:00
  ///
  /// // Night shift: crosses midnight
  /// final nightRange = nightRange.effectiveRange(monday);
  /// // Returns: 2023-06-12 22:00 to 2023-06-13 06:00
  /// ```
  DartDateRange effectiveRange(DateTime date) {
    final startDateTime = date.copyTime(start);
    final endDateTime = date.copyTime(end);

    if (end.isBefore(start)) {
      // Overnight shift: end time is next day
      return DartDateRange(
        start: startDateTime,
        end: endDateTime.addDays(1, ignoreDaylightSavings: true),
      );
    } else {
      // Regular shift: same day
      return DartDateRange(
        start: startDateTime,
        end: endDateTime,
      );
    }
  }

  /// check if [date] is within the range
  ///
  /// Example:
  /// ```dart
  /// final workHours = ClockTimeRange(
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
  /// // Works with midnight-crossing ranges
  /// final nightShift = ClockTimeRange(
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
      if (start.isAfter(date.clockTime)) {
        startDate = startDate.addDays(-1, ignoreDaylightSavings: true);
      } else {
        endDate = endDate.addDays(1, ignoreDaylightSavings: true);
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
        (other is ClockTimeRange && start == other.start && end == other.end);
  }

  @override
  int get hashCode => Object.hashAll([
        start,
        end,
      ]);
}
