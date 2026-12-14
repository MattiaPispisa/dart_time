import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

/// [DateTimeInterval] represents an interval of [DateTime]s.
///
/// The [bounds] tell whether [start] and [end] are part of the interval:
/// closed `[start, end]` by default, or `[start, end)`, `(start, end]` and
/// `(start, end)`. An interval whose [start] and [end] are the same instant is
/// empty unless it is closed (see [isEmpty]).
@immutable
class DateTimeInterval {
  /// Creates a new [DateTimeInterval] instance.
  ///
  /// If [start] is after [end], an [ArgumentError] is thrown. [start] and
  /// [end] can be the same instant with any [bounds]: with bounds other than
  /// [IntervalBounds.closed] the interval is empty.
  ///
  /// [bounds] tells whether [start] and [end] are part of the interval
  /// ([IntervalBounds.closed] by default).
  ///
  /// Example:
  /// ```dart
  /// // A week interval
  /// final week = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// // A quarter interval
  /// final q2 = DateTimeInterval(
  ///   start: DateTime(2023, 4, 1),
  ///   end: DateTime(2023, 6, 30),
  /// );
  ///
  /// // A half-open interval: June 1 is included, June 8 is not
  /// final june1To7 = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 8),
  ///   bounds: IntervalBounds.closedOpen,
  /// );
  /// ```
  factory DateTimeInterval({
    required DateTime start,
    required DateTime end,
    IntervalBounds bounds = IntervalBounds.closed,
  }) {
    if (start.isAfter(end)) {
      throw _DateTimeIntervalError.startAfterEndError(start, end);
    }

    return DateTimeInterval._(start: start, end: end, bounds: bounds);
  }

  /// create a new [DateTimeInterval] instance for [date]
  /// (`startOfDay` to `endOfDay`)
  ///
  /// Example:
  /// ```dart
  /// final today = DateTimeInterval.day(DateTime(2023, 6, 15));
  /// // From 2023-06-15 00:00:00.000 to 2023-06-15 23:59:59.999999
  ///
  /// final someDay = DateTimeInterval.day(DateTime.now());
  /// // Today from midnight to end of day
  /// ```
  factory DateTimeInterval.day(DateTime date) {
    return DateTimeInterval(
      start: date.startOfDay,
      end: date.endOfDay,
    );
  }

  /// create a new [DateTimeInterval] instance for today
  /// (`startOfDay` to `endOfDay`)
  ///
  /// {@macro dart_time.impure_now}
  ///
  /// Example:
  /// ```dart
  /// final today = DateTimeInterval.today();
  /// // Today from midnight to end of day
  /// ```
  factory DateTimeInterval.today() {
    return DateTimeInterval.day(clock.now().toLocal());
  }

  /// parse [json] to [DateTimeInterval]
  ///
  /// `bounds` is the name of an [IntervalBounds] value; when it is missing the
  /// interval is [IntervalBounds.closed].
  /// An unknown `bounds` throws the [ArgumentError]
  /// of [EnumByName.byName].
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval.fromJson({
  ///   'start': '2023-06-01T00:00:00.000',
  ///   'end': '2023-06-08T00:00:00.000',
  ///   'bounds': 'closedOpen',
  /// });
  /// // [2023-06-01T00:00:00.000, 2023-06-08T00:00:00.000)
  /// ```
  factory DateTimeInterval.fromJson(Map<String, dynamic> json) {
    final bounds = json['bounds'] as String?;

    return DateTimeInterval(
      end: DateTime.parse(json['end'] as String),
      start: DateTime.parse(json['start'] as String),
      bounds: bounds == null
          ? IntervalBounds.closed
          : IntervalBounds.values.byName(bounds),
    );
  }

  const DateTimeInterval._({
    required this.start,
    required this.end,
    required this.bounds,
  });

  /// the start of the interval
  final DateTime start;

  /// the end of the interval
  final DateTime end;

  /// whether [start] and [end] are part of the interval
  final IntervalBounds bounds;

  /// whether [start] is part of the interval
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: IntervalBounds.openClosed,
  /// );
  ///
  /// interval.startInclusive; // false
  /// ```
  bool get startInclusive => bounds.startInclusive;

  /// whether [end] is part of the interval
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: IntervalBounds.openClosed,
  /// );
  ///
  /// interval.endInclusive; // true
  /// ```
  bool get endInclusive => bounds.endInclusive;

  /// whether the interval contains no instant: [start] and [end] are the same
  /// instant and at least one of them is excluded (`[a, a)`, `(a, a]`,
  /// `(a, a)`)
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 1);
  ///
  /// DateTimeInterval(start: date, end: date).isEmpty; // false: [a, a]
  /// DateTimeInterval(
  ///   start: date,
  ///   end: date,
  ///   bounds: IntervalBounds.closedOpen,
  /// ).isEmpty; // true: [a, a)
  /// ```
  bool get isEmpty =>
      start.isAtSameMomentAs(end) && bounds != IntervalBounds.closed;

  /// copy with new values
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// interval.copyWith(bounds: IntervalBounds.closedOpen);
  /// // [2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000)
  /// ```
  DateTimeInterval copyWith({
    DateTime? start,
    DateTime? end,
    IntervalBounds? bounds,
  }) {
    return DateTimeInterval(
      start: start ?? this.start,
      end: end ?? this.end,
      bounds: bounds ?? this.bounds,
    );
  }

  /// check if [date] is within the interval
  ///
  /// [start] and [end] are included according to [bounds]. An empty interval
  /// (see [isEmpty]) includes no date.
  ///
  /// Example:
  /// ```dart
  /// final week = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// week.includes(DateTime(2023, 6, 3));   // true
  /// week.includes(DateTime(2023, 6, 10));  // false
  /// week.includes(DateTime(2023, 6, 1));   // true (start date)
  /// week.includes(DateTime(2023, 6, 7));   // true (end date)
  ///
  /// final halfOpen = week.copyWith(bounds: IntervalBounds.closedOpen);
  /// halfOpen.includes(DateTime(2023, 6, 7)); // false (end excluded)
  /// ```
  bool includes(DateTime date) =>
      (startInclusive ? !date.isBefore(start) : date.isAfter(start)) &&
      (endInclusive ? !date.isAfter(end) : date.isBefore(end));

  /// check if [other] is cross the interval, that is if the two intervals share
  /// at least one instant
  ///
  /// The [bounds] are respected: `[a, b)` and `[b, c]` do not cross, while
  /// `[a, b]` and `[b, c]` cross at `b`. An empty interval (see [isEmpty])
  /// crosses nothing.
  ///
  /// ### Example 1: No overlap
  /// ```md
  /// |---- Interval A ------|
  ///                                  |---- Interval B -----|
  /// ```
  /// Result: `A.cross(B) => false`
  ///
  /// ### Example 2: Partial overlap (B starts within A)
  /// ```md
  /// |---- Interval A ------|
  ///                    |---- Interval B -----|
  /// ```
  /// Result: `A.cross(B) => true`
  ///
  /// ### Example 3: Partial overlap (A starts within B)
  /// ```md
  ///              |---- Interval A ------|
  /// |---- Interval B -----|
  /// ```
  /// Result: `A.cross(B) => true`
  ///
  /// ### Example 4: B contains A
  /// ```md
  ///        |---- Interval A ------|
  /// |---------------- Interval B ----------------|
  /// ```
  /// Result: `A.cross(B) => true`
  bool cross(DateTimeInterval other) {
    if (isEmpty || other.isEmpty) {
      return false;
    }

    // the latest start; on the same instant it is included only if both are
    final DateTime latestStart;
    final bool latestStartInclusive;
    if (start.isAtSameMomentAs(other.start)) {
      latestStart = start;
      latestStartInclusive = startInclusive && other.startInclusive;
    } else if (start.isAfter(other.start)) {
      latestStart = start;
      latestStartInclusive = startInclusive;
    } else {
      latestStart = other.start;
      latestStartInclusive = other.startInclusive;
    }

    // the earliest end; on the same instant it is included only if both are
    final DateTime earliestEnd;
    final bool earliestEndInclusive;
    if (end.isAtSameMomentAs(other.end)) {
      earliestEnd = end;
      earliestEndInclusive = endInclusive && other.endInclusive;
    } else if (end.isBefore(other.end)) {
      earliestEnd = end;
      earliestEndInclusive = endInclusive;
    } else {
      earliestEnd = other.end;
      earliestEndInclusive = other.endInclusive;
    }

    return latestStart.isBefore(earliestEnd) ||
        (latestStart.isAtSameMomentAs(earliestEnd) &&
            latestStartInclusive &&
            earliestEndInclusive);
  }

  /// check if [other] is contained in this interval, that is if every
  /// instant of [other] is in this interval
  ///
  /// The [bounds] are respected: `[a, b]` contains `(a, b)`, but `(a, b)`
  /// does not contain `[a, b]`. An empty [other] (see [isEmpty]) is
  /// contained in every interval, as in PostgreSQL.
  ///
  /// ### Example 1: No overlap
  /// ```md
  /// |---- Interval A ------|
  ///                                  |---- Interval B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 2: Partial overlap (B starts within A)
  /// ```md
  /// |---- Interval A ------|
  ///                    |---- Interval B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 3: Partial overlap (A starts within B)
  /// ```md
  ///              |---- Interval A ------|
  /// |---- Interval B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 4: Complete overlap
  /// ```md
  /// |---- Interval A ------|
  ///   |- Interval B -|
  /// ```
  /// Result: `A.contains(B) => true`
  ///
  bool contains(DateTimeInterval other) {
    if (other.isEmpty) {
      return true;
    }

    final startOk = other.start.isAfter(start) ||
        (other.start.isAtSameMomentAs(start) &&
            (startInclusive || !other.startInclusive));
    final endOk = other.end.isBefore(end) ||
        (other.end.isAtSameMomentAs(end) &&
            (endInclusive || !other.endInclusive));

    return startOk && endOk;
  }

  /// get the duration of the interval
  ///
  /// Example:
  /// ```dart
  /// final week = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// print(week.duration.inDays);  // 6
  /// print(week.duration.inHours); // 144
  /// ```
  Duration get duration => end.difference(start);

  /// Generate DateTime instances within the interval
  /// using the specified [step] interval.
  ///
  /// Returns an iterable of DateTime objects starting from [start]
  /// and incrementing by [step] until reaching or exceeding [end].
  /// The last generated DateTime will not exceed [end].
  ///
  /// The [bounds] are respected: [start] is skipped if it is excluded, and
  /// a date at the same instant as [end] is not returned if [end] is
  /// excluded. An empty interval (see [isEmpty]) gives no date.
  ///
  /// [step] is exact time: across a daylight saving change a
  /// `Duration(days: 1)` step shifts the clock time by an hour. To move by
  /// calendar days, weeks, months or years use [calendarStep].
  ///
  /// Throws [ArgumentError] if [step] is zero or negative.
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1, 9),
  ///   end: DateTime(2023, 6, 1, 12),
  ///   bounds: IntervalBounds.closedOpen,
  /// );
  ///
  /// interval.step(const Duration(hours: 1)).toList();
  /// // [09:00, 10:00, 11:00]
  /// ```
  Iterable<DateTime> step(Duration step) {
    if (step.inMicroseconds <= 0) {
      throw _DateTimeIntervalError.stepNegativeError(step);
    }

    bool beforeEnd(DateTime date) =>
        endInclusive ? !date.isAfter(end) : date.isBefore(end);

    return Iterable.generate(
      (duration.inMicroseconds / step.inMicroseconds).floor() + 1,
      (index) => start.add(step * index),
    ).skip(startInclusive ? 0 : 1).takeWhile(beforeEnd);
  }

  /// get the dates in the interval, one per calendar day,
  /// at the time of [start].
  ///
  /// Unlike [step] with `Duration(days: 1)`, it moves by calendar days,
  /// so across a daylight saving change (a day of 23 or 25 hours) the time
  /// does not drift and no day is repeated or skipped.
  ///
  /// The [bounds] are respected: [start] is skipped if it is excluded, and
  /// a date at the same instant as [end] is not returned if [end] is
  /// excluded. An empty interval (see [isEmpty]) gives no date.
  ///
  /// Example:
  /// ```dart
  /// final weekend = DateTimeInterval(
  ///   start: DateTime(2023, 6, 3),  // Saturday
  ///   end: DateTime(2023, 6, 4),    // Sunday
  /// );
  ///
  /// final allDates = weekend.dates.toList();
  /// // [2023-06-03 00:00:00.000, 2023-06-04 00:00:00.000]
  ///
  /// print(allDates.length); // 2
  ///
  /// weekend.copyWith(bounds: IntervalBounds.closedOpen).dates.toList();
  /// // [2023-06-03 00:00:00.000]
  /// ```
  Iterable<DateTime> get dates => calendarStep(IsoDuration(days: 1));

  /// Generate DateTime instances within the interval, moving from [start] by
  /// the calendar [step].
  ///
  /// Unlike [step], which adds an exact [Duration], the [step] is applied
  /// with the calendar arithmetic of [IsoDuration.addTo]: months are
  /// clamped to the end of the month, and weeks and days are calendar days
  /// that keep the clock time across a daylight saving change. Hours,
  /// minutes, seconds, milliseconds and microseconds are exact time.
  ///
  /// The i-th date is always `start.addIsoDuration(step * i)`, never the
  /// previous date plus [step], so the clamp to the end of the month does
  /// not accumulate: monthly from January 31 gives February 28, then
  /// March 31 (not March 28).
  ///
  /// The [bounds] are respected: [start] is skipped if it is excluded, and
  /// a date at the same instant as [end] is not returned if [end] is
  /// excluded. An empty interval (see [isEmpty]) gives no date. The dates are
  /// generated lazily.
  ///
  /// Throws [ArgumentError] if [step] is zero or negative (a [step] with
  /// components of mixed signs counts as negative).
  ///
  /// Example:
  /// ```dart
  /// final year = DateTimeInterval(
  ///   start: DateTime(2023, 1, 31),
  ///   end: DateTime(2023, 12, 31),
  /// );
  ///
  /// year.calendarStep(IsoDuration(months: 1)).take(4).toList();
  /// // [2023-01-31, 2023-02-28, 2023-03-31, 2023-04-30]
  ///
  /// // Europe/Rome, across the change to summer time (2023-03-26)
  /// DateTimeInterval(
  ///   start: DateTime(2023, 3, 20, 14, 30),
  ///   end: DateTime(2023, 4, 3, 14, 30),
  /// ).calendarStep(IsoDuration(weeks: 1)).toList();
  /// // [2023-03-20 14:30, 2023-03-27 14:30, 2023-04-03 14:30]
  /// ```
  Iterable<DateTime> calendarStep(IsoDuration step) {
    if (step.isZero || step.isNegative) {
      throw _DateTimeIntervalError.calendarStepNotPositiveError(step);
    }

    return _calendarStep(step);
  }

  Iterable<DateTime> _calendarStep(IsoDuration step) sync* {
    for (var i = startInclusive ? 0 : 1;; i++) {
      final date = start.addIsoDuration(step * i);
      if (endInclusive ? date.isAfter(end) : !date.isBefore(end)) {
        return;
      }
      yield date;
    }
  }

  /// merge the interval with [other]
  ///
  /// Returns the smallest interval that contains both intervals. Its start is
  /// the earliest start, with the bound of that start; if both intervals
  /// start at the same instant, the start is included if at least one of them
  /// includes it. The end is symmetric.
  ///
  /// If one of the intervals is empty (see [isEmpty]), the other is returned
  /// (`this` if both are empty), as in PostgreSQL.
  ///
  /// Example:
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// final other = DateTimeInterval(
  ///   start: DateTime(2023, 6, 8),
  ///   end: DateTime(2023, 6, 14),
  /// );
  ///
  /// final merged = interval.merge(other);
  /// // From 2023-06-01 00:00:00.000 to 2023-06-14 00:00:00.000
  /// ```
  DateTimeInterval merge(DateTimeInterval other) {
    if (other.isEmpty) {
      return this;
    }
    if (isEmpty) {
      return other;
    }

    final bool mergedStartInclusive;
    if (start.isAtSameMomentAs(other.start)) {
      mergedStartInclusive = startInclusive || other.startInclusive;
    } else if (start.isBefore(other.start)) {
      mergedStartInclusive = startInclusive;
    } else {
      mergedStartInclusive = other.startInclusive;
    }

    final bool mergedEndInclusive;
    if (end.isAtSameMomentAs(other.end)) {
      mergedEndInclusive = endInclusive || other.endInclusive;
    } else if (end.isAfter(other.end)) {
      mergedEndInclusive = endInclusive;
    } else {
      mergedEndInclusive = other.endInclusive;
    }

    return DateTimeInterval(
      start: start.isBefore(other.start) ? start : other.start,
      end: end.isAfter(other.end) ? end : other.end,
      bounds: _boundsOf(
        startInclusive: mergedStartInclusive,
        endInclusive: mergedEndInclusive,
      ),
    );
  }

  /// Whether the interval includes dates of more than one day.
  ///
  /// It is the opposite of [isSingleDay], which describes how the [bounds]
  /// are read.
  ///
  /// **Example:**
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 2),
  /// );
  ///
  /// interval.isMultiDay; // true: [2023-06-01 00:00, 2023-06-02 00:00]
  /// interval.copyWith(bounds: IntervalBounds.closedOpen).isMultiDay; // false
  /// ```
  bool get isMultiDay => !isSingleDay;

  /// Whether all the dates included in the interval are on the same day.
  ///
  /// The [bounds] are respected: the first included date is [start], or
  /// [start] plus one microsecond if it is excluded, and the last included
  /// date is [end], or [end] minus one microsecond if it is excluded. The
  /// interval is single-day when these two dates are on the same day (see
  /// [DateTimeHelper.isSameDay]). For a closed interval they are [start]
  /// and [end].
  ///
  /// An empty interval (see [isEmpty]) includes no date: it is single-day,
  /// because its [start] and [end] are the same instant. The same holds
  /// when the first included date is after the last, that is for an interval
  /// with no date at microsecond resolution, such as the open interval
  /// `(2023-05-31 23:59:59.999999, 2023-06-01 00:00)`.
  ///
  /// **Example:**
  /// ```dart
  /// final interval = DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 2),
  ///   bounds: IntervalBounds.closedOpen,
  /// );
  ///
  /// interval.isSingleDay; // true: [2023-06-01 00:00, 2023-06-02 00:00)
  /// interval.copyWith(bounds: IntervalBounds.closed).isSingleDay; // false
  /// ```
  bool get isSingleDay {
    if (isEmpty) {
      return start.isSameDay(end);
    }

    const microsecond = Duration(microseconds: 1);
    final first = startInclusive ? start : start.add(microsecond);
    final last = endInclusive ? end : end.subtract(microsecond);

    if (first.isAfter(last)) {
      return true;
    }

    return first.isSameDay(last);
  }

  /// extend the interval by [before] and [after], keeping the [bounds]
  DateTimeInterval extend({
    Duration? before,
    Duration? after,
  }) {
    return DateTimeInterval(
      start: start - (before ?? Duration.zero),
      end: end + (after ?? Duration.zero),
      bounds: bounds,
    );
  }

  /// convert [DateTimeInterval] to JSON
  ///
  /// `bounds` is written as the name of the [IntervalBounds] value.
  ///
  /// Example:
  /// ```dart
  /// DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 8),
  ///   bounds: IntervalBounds.closedOpen,
  /// ).toJson();
  /// // {
  /// //   'start': '2023-06-01T00:00:00.000',
  /// //   'end': '2023-06-08T00:00:00.000',
  /// //   'bounds': 'closedOpen',
  /// // }
  /// ```
  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'bounds': bounds.name,
      };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is DateTimeInterval &&
            start == other.start &&
            end == other.end &&
            bounds == other.bounds);
  }

  @override
  int get hashCode => Object.hash(start, end, bounds);

  /// the interval in math notation, with `[`/`]` for an included bound and
  /// `(`/`)` for an excluded one
  ///
  /// Example:
  /// ```dart
  /// DateTimeInterval(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: IntervalBounds.closedOpen,
  /// ).toString();
  /// // [2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000)
  /// ```
  @override
  String toString() {
    return '${startInclusive ? '[' : '('}'
        '${start.toIso8601String()}, ${end.toIso8601String()}'
        '${endInclusive ? ']' : ')'}';
  }
}

/// the [IntervalBounds] with the given inclusion of the start and of the end
IntervalBounds _boundsOf({
  required bool startInclusive,
  required bool endInclusive,
}) {
  if (startInclusive) {
    return endInclusive ? IntervalBounds.closed : IntervalBounds.closedOpen;
  }
  return endInclusive ? IntervalBounds.openClosed : IntervalBounds.open;
}

abstract class _DateTimeIntervalError {
  static ArgumentError startAfterEndError(DateTime start, DateTime end) =>
      ArgumentError.value(
        start,
        'start',
        'Start date must be before or equal to end date',
      );

  static ArgumentError stepNegativeError(Duration step) => ArgumentError.value(
        step,
        'step',
        'Step duration must be positive',
      );

  static ArgumentError calendarStepNotPositiveError(IsoDuration step) =>
      ArgumentError.value(
        step,
        'step',
        'Step must be positive: not zero and with no negative component',
      );
}
