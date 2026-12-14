import 'package:dart_time/dart_time.dart';

/// default slot interval
const kDefaultSlotInterval = Duration(minutes: 15);

/// default search limit in days
const kDefaultSearchLimitInDays = 30;

/// [ActivityScheduler] provides utilities for finding available time slots
/// for scheduling activities, meetings, or appointments.
class ActivityScheduler {
  /// Finds the next available time slot [from] the given datetime.
  ///
  /// Returns `null` if no slot is found
  /// within [searchLimitInDays].
  ///
  /// {@template dart_time.activity_scheduler.local_working_hours}
  /// [workingHours] are local clock times ("open at 9:00"), and
  /// [workCalendar] works on local calendar days: a UTC input date is
  /// converted to local time first, and the result is in the time zone
  /// (UTC or local) of the input.
  /// {@endtemplate}
  ///
  /// Parameters:
  /// - [from]: The datetime from which to search for a slot
  /// - [slotDuration]: The required duration of the slot
  /// - [searchLimitInDays]: Maximum days to search ahead
  /// (default: [kDefaultSearchLimitInDays])
  /// {@template dart_time.activity_scheduler.parameters}
  /// - [busySlots]: List of already booked date-time intervals to avoid
  /// - [workingHours]: A function that returns the working hours
  /// for a given date
  /// - [workCalendar]: Optional business calendar for holidays and working days
  /// - [slotInterval]: Minimum time between slot start times
  /// {@endtemplate}
  ///
  /// Example:
  /// ```dart
  /// final workingHours = ClockTimeInterval(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  ///
  /// final nextSlot = ActivityScheduler.findNextSlot(
  ///   from: DateTime.now(),
  ///   slotDuration: Duration(hours: 1),
  ///   slotInterval: Duration(minutes: 15),
  ///   busySlots: [
  ///     DateTimeInterval(
  ///       start: DateTime(2024, 1, 15, 10),
  ///       end: DateTime(2024, 1, 15, 12),
  ///     ),
  ///   ],
  ///   workingHours: (date) => [workingHours],
  /// );
  /// ```
  static DateTime? findNextSlot({
    required DateTime from,
    required Duration slotDuration,
    required Duration slotInterval,
    required List<DateTimeInterval> busySlots,
    required List<ClockTimeInterval> Function(DateTime date) workingHours,
    WorkCalendar? workCalendar,
    int searchLimitInDays = kDefaultSearchLimitInDays,
  }) {
    if (slotDuration.inMicroseconds <= 0) {
      throw _ActivitySchedulerError.slotDurationNegativeError(slotDuration);
    }

    if (slotInterval.inMicroseconds <= 0) {
      throw _ActivitySchedulerError.slotIntervalNegativeError(slotInterval);
    }

    // working hours are local clock times
    var searchDate = from.toLocal();
    final searchEnd = from.add(Duration(days: searchLimitInDays));

    // Remove busy slots that start after search end
    final sortedBusySlots = List<DateTimeInterval>.from(busySlots)
      ..removeWhere((slot) => slot.start.isAfter(searchEnd))
      ..sort((a, b) => a.start.compareTo(b.start));

    while (searchDate.isBefore(searchEnd)) {
      // Skip non-working days if calendar is provided
      if (workCalendar != null && !workCalendar.isWorkingDay(searchDate)) {
        searchDate = _nextDay(searchDate);
        continue;
      }

      // Get working hours for this day
      final dayWorkingHours = workingHours(searchDate);

      for (final workingHour in dayWorkingHours) {
        final effectiveInterval = workingHour.effectiveInterval(searchDate);

        // Start search from max of current search time or day start
        var currentTime = searchDate.isBefore(effectiveInterval.start)
            ? effectiveInterval.start
            : searchDate;

        // Search within this day's working hours
        while (currentTime
            .add(slotDuration)
            .isSameOrBefore(effectiveInterval.end)) {
          final potentialSlot = DateTimeInterval(
            start: currentTime,
            end: currentTime.add(slotDuration),
          );

          // Check if this slot conflicts with any busy slots
          final hasConflict = _hasConflict(potentialSlot, sortedBusySlots);

          if (!hasConflict) {
            return from.isUtc ? currentTime.toUtc() : currentTime;
          }

          // Move to next time slot
          currentTime = currentTime.add(slotInterval);
        }
      }
      // Move to next day
      searchDate = _nextDay(searchDate);
    }

    return null; // No slot found within search limit
  }

  /// Finds all available time slots within the given period.
  ///
  /// Returns a list of DateTime objects representing the start times
  /// of available slots.
  ///
  /// {@macro dart_time.activity_scheduler.local_working_hours}
  ///
  /// Parameters:
  /// - [period]: The time period to search within
  /// - [slotDuration]: The required duration of each slot
  /// - [maxSlots]: Maximum number of slots to return (optional)
  /// {@macro dart_time.activity_scheduler.parameters}
  /// (default: [kDefaultSlotInterval])
  ///
  /// Example:
  /// ```dart
  /// final workingHours = ClockTimeInterval(
  ///   start: ClockTime(9),
  ///   end: ClockTime(17),
  /// );
  ///
  /// final availableSlots = ActivityScheduler.findAvailableSlots(
  ///   period: DateTimeInterval(
  ///     start: DateTime(2024, 1, 15),
  ///     end: DateTime(2024, 1, 19),
  ///   ),
  ///   slotDuration: Duration(hours: 1),
  ///   busySlots: [],
  ///   workingHours: (date) => [workingHours],
  ///   maxSlots: 10,
  /// );
  /// ```
  static List<DateTime> findAvailableSlots({
    required DateTimeInterval period,
    required Duration slotDuration,
    required List<DateTimeInterval> busySlots,
    required List<ClockTimeInterval> Function(DateTime date) workingHours,
    WorkCalendar? workCalendar,
    int? maxSlots,
    Duration slotInterval = kDefaultSlotInterval,
  }) {
    if (slotDuration.inMicroseconds <= 0) {
      throw _ActivitySchedulerError.slotDurationNegativeError(slotDuration);
    }

    if (slotInterval.inMicroseconds <= 0) {
      throw _ActivitySchedulerError.slotIntervalNegativeError(slotInterval);
    }

    final availableSlots = <DateTime>[];
    // working hours are local clock times
    final periodStart = period.start.toLocal();
    final periodEnd = period.end.toLocal();
    var searchDate = periodStart.startOfDay;
    final sortedBusySlots = List<DateTimeInterval>.from(busySlots)
      ..removeWhere((slot) => slot.start.isAfter(periodEnd))
      ..sort((a, b) => a.start.compareTo(b.start));

    while (searchDate.isSameOrBefore(periodEnd) &&
        (maxSlots == null || availableSlots.length < maxSlots)) {
      // Skip non-working days if calendar is provided
      if (workCalendar != null && !workCalendar.isWorkingDay(searchDate)) {
        searchDate = _nextDay(searchDate);
        continue;
      }

      final dayWorkingHours = workingHours(searchDate);
      for (final workingHour in dayWorkingHours) {
        final effectiveInterval = workingHour.effectiveInterval(searchDate);

        // Start search from max of period start or day start
        var currentTime = periodStart.isAfter(effectiveInterval.start)
            ? periodStart
            : effectiveInterval.start;

        // Search within this day's working hours
        while (currentTime
                .add(slotDuration)
                .isSameOrBefore(effectiveInterval.end) &&
            currentTime.isSameOrBefore(periodEnd) &&
            (maxSlots == null || availableSlots.length < maxSlots)) {
          final potentialSlot = DateTimeInterval(
            start: currentTime,
            end: currentTime.add(slotDuration),
          );

          // Check if this slot is within our search period
          if (potentialSlot.start.isSameOrAfter(periodStart) &&
              potentialSlot.end.isSameOrBefore(periodEnd)) {
            // Check if this slot conflicts with any busy slots
            final hasConflict = _hasConflict(potentialSlot, sortedBusySlots);

            if (!hasConflict) {
              availableSlots.add(
                period.start.isUtc ? currentTime.toUtc() : currentTime,
              );
            }
          }

          // Move to next time slot
          currentTime = currentTime.add(slotInterval);
        }
      }
      // Move to next day
      searchDate = _nextDay(searchDate);
    }

    return availableSlots;
  }

  /// start of the calendar day after [date].
  ///
  /// Moves by a calendar day, not by 24 hours: across a daylight saving
  /// change a day lasts 23 or 25 hours.
  static DateTime _nextDay(DateTime date) =>
      date.addDays(1, wallClock: true).startOfDay;

  /// check if [potentialSlot] cross any [sortedBusySlots].
  ///
  /// [sortedBusySlots] must be sorted by start date.
  static bool _hasConflict(
    DateTimeInterval potentialSlot,
    List<DateTimeInterval> sortedBusySlots,
  ) {
    for (final busySlot in sortedBusySlots) {
      // Since busySlots are sorted by start time, if this busySlot starts
      // after our potential slot ends, no more conflicts are possible
      if (busySlot.start.isSameOrAfter(potentialSlot.end)) {
        break;
      }

      // Check for overlap
      if (busySlot.end.isAfter(potentialSlot.start) &&
          potentialSlot.end.isAfter(busySlot.start)) {
        return true;
      }
    }
    return false;
  }
}

abstract class _ActivitySchedulerError {
  static ArgumentError slotIntervalNegativeError(Duration slotInterval) =>
      ArgumentError.value(
        slotInterval,
        'slotInterval',
        'Interval must be positive',
      );

  static ArgumentError slotDurationNegativeError(Duration slotDuration) =>
      ArgumentError.value(
        slotDuration,
        'slotDuration',
        'Duration must be positive',
      );
}
