import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';
import 'package:meta/meta.dart';

/// [DartDateRange] represents a range of [DateTime]s.
///
/// The [bounds] tell whether [start] and [end] are part of the range:
/// closed `[start, end]` by default, or `[start, end)`, `(start, end]` and
/// `(start, end)`. A range whose [start] and [end] are the same instant is
/// empty unless it is closed (see [isEmpty]).
@immutable
class DartDateRange {
  /// Creates a new [DartDateRange] instance.
  ///
  /// If [start] is after [end], an [ArgumentError] is thrown. [start] and
  /// [end] can be the same instant with any [bounds]: with bounds other than
  /// [RangeBounds.closed] the range is empty.
  ///
  /// [bounds] tells whether [start] and [end] are part of the range
  /// ([RangeBounds.closed] by default).
  ///
  /// Example:
  /// ```dart
  /// // A week range
  /// final week = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// // A quarter range
  /// final q2 = DartDateRange(
  ///   start: DateTime(2023, 4, 1),
  ///   end: DateTime(2023, 6, 30),
  /// );
  ///
  /// // A half-open range: June 1 is included, June 8 is not
  /// final june1To7 = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 8),
  ///   bounds: RangeBounds.closedOpen,
  /// );
  /// ```
  factory DartDateRange({
    required DateTime start,
    required DateTime end,
    RangeBounds bounds = RangeBounds.closed,
  }) {
    if (start.isAfter(end)) {
      throw _DartDateRangeError.startAfterEndError(start, end);
    }

    return DartDateRange._(start: start, end: end, bounds: bounds);
  }

  /// create a new [DartDateRange] instance for [date]
  /// (`startOfDay` to `endOfDay`)
  ///
  /// Example:
  /// ```dart
  /// final today = DartDateRange.day(DateTime(2023, 6, 15));
  /// // From 2023-06-15 00:00:00.000 to 2023-06-15 23:59:59.999999
  ///
  /// final someDay = DartDateRange.day(DateTime.now());
  /// // Today from midnight to end of day
  /// ```
  factory DartDateRange.day(DateTime date) {
    return DartDateRange(
      start: date.startOfDay,
      end: date.endOfDay,
    );
  }

  /// create a new [DartDateRange] instance for today
  /// (`startOfDay` to `endOfDay`)
  ///
  /// {@macro dart_time.impure_now}
  ///
  /// Example:
  /// ```dart
  /// final today = DartDateRange.today();
  /// // Today from midnight to end of day
  /// ```
  factory DartDateRange.today() {
    return DartDateRange.day(clock.now().toLocal());
  }

  /// parse [json] to [DartDateRange]
  ///
  /// `bounds` is the name of a [RangeBounds] value; when it is missing the
  /// range is [RangeBounds.closed], so JSON written before the bounds
  /// existed is still read. An unknown `bounds` throws the [ArgumentError]
  /// of [EnumByName.byName].
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange.fromJson({
  ///   'start': '2023-06-01T00:00:00.000',
  ///   'end': '2023-06-08T00:00:00.000',
  ///   'bounds': 'closedOpen',
  /// });
  /// // [2023-06-01T00:00:00.000, 2023-06-08T00:00:00.000)
  /// ```
  factory DartDateRange.fromJson(Map<String, dynamic> json) {
    final bounds = json['bounds'] as String?;

    return DartDateRange(
      end: DateTime.parse(json['end'] as String),
      start: DateTime.parse(json['start'] as String),
      bounds: bounds == null
          ? RangeBounds.closed
          : RangeBounds.values.byName(bounds),
    );
  }

  const DartDateRange._({
    required this.start,
    required this.end,
    required this.bounds,
  });

  /// the start of the range
  final DateTime start;

  /// the end of the range
  final DateTime end;

  /// whether [start] and [end] are part of the range
  final RangeBounds bounds;

  /// whether [start] is part of the range
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: RangeBounds.openClosed,
  /// );
  ///
  /// range.startInclusive; // false
  /// ```
  bool get startInclusive => bounds.startInclusive;

  /// whether [end] is part of the range
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: RangeBounds.openClosed,
  /// );
  ///
  /// range.endInclusive; // true
  /// ```
  bool get endInclusive => bounds.endInclusive;

  /// whether the range contains no instant: [start] and [end] are the same
  /// instant and at least one of them is excluded (`[a, a)`, `(a, a]`,
  /// `(a, a)`)
  ///
  /// Example:
  /// ```dart
  /// final date = DateTime(2023, 6, 1);
  ///
  /// DartDateRange(start: date, end: date).isEmpty; // false: [a, a]
  /// DartDateRange(
  ///   start: date,
  ///   end: date,
  ///   bounds: RangeBounds.closedOpen,
  /// ).isEmpty; // true: [a, a)
  /// ```
  bool get isEmpty =>
      start.isAtSameMomentAs(end) && bounds != RangeBounds.closed;

  /// copy with new values
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// range.copyWith(bounds: RangeBounds.closedOpen);
  /// // [2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000)
  /// ```
  DartDateRange copyWith({
    DateTime? start,
    DateTime? end,
    RangeBounds? bounds,
  }) {
    return DartDateRange(
      start: start ?? this.start,
      end: end ?? this.end,
      bounds: bounds ?? this.bounds,
    );
  }

  /// check if [date] is within the range
  ///
  /// [start] and [end] are included according to [bounds]. An empty range
  /// (see [isEmpty]) includes no date.
  ///
  /// Example:
  /// ```dart
  /// final week = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// week.includes(DateTime(2023, 6, 3));   // true
  /// week.includes(DateTime(2023, 6, 10));  // false
  /// week.includes(DateTime(2023, 6, 1));   // true (start date)
  /// week.includes(DateTime(2023, 6, 7));   // true (end date)
  ///
  /// final halfOpen = week.copyWith(bounds: RangeBounds.closedOpen);
  /// halfOpen.includes(DateTime(2023, 6, 7)); // false (end excluded)
  /// ```
  bool includes(DateTime date) =>
      (startInclusive ? !date.isBefore(start) : date.isAfter(start)) &&
      (endInclusive ? !date.isAfter(end) : date.isBefore(end));

  /// check if [other] is cross the range, that is if the two ranges share
  /// at least one instant
  ///
  /// The [bounds] are respected: `[a, b)` and `[b, c]` do not cross, while
  /// `[a, b]` and `[b, c]` cross at `b`. An empty range (see [isEmpty])
  /// crosses nothing.
  ///
  /// ### Example 1: No overlap
  /// ```md
  /// |---- DateRange A ------|
  ///                                  |---- DateRange B -----|
  /// ```
  /// Result: `A.cross(B) => false`
  ///
  /// ### Example 2: Partial overlap (B starts within A)
  /// ```md
  /// |---- DateRange A ------|
  ///                    |---- DateRange B -----|
  /// ```
  /// Result: `A.cross(B) => true`
  ///
  /// ### Example 3: Partial overlap (A starts within B)
  /// ```md
  ///              |---- DateRange A ------|
  /// |---- DateRange B -----|
  /// ```
  /// Result: `A.cross(B) => true`
  ///
  /// ### Example 4: B contains A
  /// ```md
  ///        |---- DateRange A ------|
  /// |---------------- DateRange B ----------------|
  /// ```
  /// Result: `A.cross(B) => true`
  bool cross(DartDateRange other) {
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

  /// check if [range] is contained in the range, that is if every instant
  /// of [range] is in the range
  ///
  /// The [bounds] are respected: `[a, b]` contains `(a, b)`, but `(a, b)`
  /// does not contain `[a, b]`. An empty [range] (see [isEmpty]) is
  /// contained in every range, as in PostgreSQL.
  ///
  /// ### Example 1: No overlap
  /// ```md
  /// |---- DateRange A ------|
  ///                                  |---- DateRange B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 2: Partial overlap (B starts within A)
  /// ```md
  /// |---- DateRange A ------|
  ///                    |---- DateRange B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 3: Partial overlap (A starts within B)
  /// ```md
  ///              |---- DateRange A ------|
  /// |---- DateRange B -----|
  /// ```
  /// Result: `A.contains(B) => false`
  ///
  /// ### Example 4: Complete overlap
  /// ```md
  /// |---- DateRange A ------|
  ///   |- DateRange B -|
  /// ```
  /// Result: `A.contains(B) => true`
  ///
  bool contains(DartDateRange range) {
    if (range.isEmpty) {
      return true;
    }

    final startOk = range.start.isAfter(start) ||
        (range.start.isAtSameMomentAs(start) &&
            (startInclusive || !range.startInclusive));
    final endOk = range.end.isBefore(end) ||
        (range.end.isAtSameMomentAs(end) &&
            (endInclusive || !range.endInclusive));

    return startOk && endOk;
  }

  /// get the duration of the range
  ///
  /// Example:
  /// ```dart
  /// final week = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// print(week.duration.inDays);  // 6
  /// print(week.duration.inHours); // 144
  /// ```
  Duration get duration => end.difference(start);

  /// Generate DateTime instances within the range
  /// using the specified [step] interval.
  ///
  /// Returns an iterable of DateTime objects starting from [start]
  /// and incrementing by [step] until reaching or exceeding [end].
  /// The last generated DateTime will not exceed [end].
  ///
  /// The [bounds] are respected: [start] is skipped if it is excluded, and
  /// a date at the same instant as [end] is not returned if [end] is
  /// excluded. An empty range (see [isEmpty]) gives no date.
  ///
  /// [step] is exact time: across a daylight saving change a
  /// `Duration(days: 1)` step shifts the clock time by an hour. To move by
  /// calendar days, weeks, months or years use [calendarStep].
  ///
  /// Throws [ArgumentError] if [step] is zero or negative.
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1, 9),
  ///   end: DateTime(2023, 6, 1, 12),
  ///   bounds: RangeBounds.closedOpen,
  /// );
  ///
  /// range.step(const Duration(hours: 1)).toList();
  /// // [09:00, 10:00, 11:00]
  /// ```
  Iterable<DateTime> step(Duration step) {
    if (step.inMicroseconds <= 0) {
      throw _DartDateRangeError.stepNegativeError(step);
    }

    bool beforeEnd(DateTime date) =>
        endInclusive ? !date.isAfter(end) : date.isBefore(end);

    return Iterable.generate(
      (duration.inMicroseconds / step.inMicroseconds).floor() + 1,
      (index) => start.add(step * index),
    ).skip(startInclusive ? 0 : 1).takeWhile(beforeEnd);
  }

  /// get the dates in the range, one per calendar day,
  /// at the time of [start].
  ///
  /// The same as [calendarStep] with `ISODuration(days: 1)`.
  ///
  /// Unlike [step] with `Duration(days: 1)`, it moves by calendar days,
  /// so across a daylight saving change (a day of 23 or 25 hours) the time
  /// does not drift and no day is repeated or skipped.
  ///
  /// The [bounds] are respected: [start] is skipped if it is excluded, and
  /// a date at the same instant as [end] is not returned if [end] is
  /// excluded. An empty range (see [isEmpty]) gives no date.
  ///
  /// Example:
  /// ```dart
  /// final weekend = DartDateRange(
  ///   start: DateTime(2023, 6, 3),  // Saturday
  ///   end: DateTime(2023, 6, 4),    // Sunday
  /// );
  ///
  /// final allDates = weekend.dates.toList();
  /// // [2023-06-03 00:00:00.000, 2023-06-04 00:00:00.000]
  ///
  /// print(allDates.length); // 2
  ///
  /// weekend.copyWith(bounds: RangeBounds.closedOpen).dates.toList();
  /// // [2023-06-03 00:00:00.000]
  /// ```
  Iterable<DateTime> get dates => calendarStep(ISODuration(days: 1));

  /// Generate DateTime instances within the range, moving from [start] by
  /// the calendar [step].
  ///
  /// Unlike [step], which adds an exact [Duration], the [step] is applied
  /// with the calendar arithmetic of [ISODuration.addTo]: months are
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
  /// excluded. An empty range (see [isEmpty]) gives no date. The dates are
  /// generated lazily.
  ///
  /// Throws [ArgumentError] if [step] is zero or negative (a [step] with
  /// components of mixed signs counts as negative).
  ///
  /// Example:
  /// ```dart
  /// final year = DartDateRange(
  ///   start: DateTime(2023, 1, 31),
  ///   end: DateTime(2023, 12, 31),
  /// );
  ///
  /// year.calendarStep(ISODuration(months: 1)).take(4).toList();
  /// // [2023-01-31, 2023-02-28, 2023-03-31, 2023-04-30]
  ///
  /// // Europe/Rome, across the change to summer time (2023-03-26)
  /// DartDateRange(
  ///   start: DateTime(2023, 3, 20, 14, 30),
  ///   end: DateTime(2023, 4, 3, 14, 30),
  /// ).calendarStep(ISODuration(weeks: 1)).toList();
  /// // [2023-03-20 14:30, 2023-03-27 14:30, 2023-04-03 14:30]
  /// ```
  Iterable<DateTime> calendarStep(ISODuration step) {
    if (step.isZero || step.isNegative) {
      throw _DartDateRangeError.calendarStepNotPositiveError(step);
    }

    return _calendarStep(step);
  }

  Iterable<DateTime> _calendarStep(ISODuration step) sync* {
    for (var i = startInclusive ? 0 : 1;; i++) {
      final date = start.addIsoDuration(step * i);
      if (endInclusive ? date.isAfter(end) : !date.isBefore(end)) {
        return;
      }
      yield date;
    }
  }

  /// merge the range with [other]
  ///
  /// Returns the smallest range that contains both ranges. Its start is the
  /// earliest start, with the bound of that start; if both ranges start at
  /// the same instant, the start is included if at least one of them
  /// includes it. The end is symmetric.
  ///
  /// If one of the ranges is empty (see [isEmpty]), the other is returned
  /// (`this` if both are empty), as in PostgreSQL.
  ///
  /// Example:
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  /// );
  ///
  /// final other = DartDateRange(
  ///   start: DateTime(2023, 6, 8),
  ///   end: DateTime(2023, 6, 14),
  /// );
  ///
  /// final merged = range.merge(other);
  /// // From 2023-06-01 00:00:00.000 to 2023-06-14 00:00:00.000
  /// ```
  DartDateRange merge(DartDateRange other) {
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

    return DartDateRange(
      start: start.isBefore(other.start) ? start : other.start,
      end: end.isAfter(other.end) ? end : other.end,
      bounds: _boundsOf(
        startInclusive: mergedStartInclusive,
        endInclusive: mergedEndInclusive,
      ),
    );
  }

  /// Whether the range includes dates of more than one day.
  ///
  /// It is the opposite of [isSingleDay], which describes how the [bounds]
  /// are read.
  ///
  /// **Example:**
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 2),
  /// );
  ///
  /// range.isMultiDay; // true: [2023-06-01 00:00, 2023-06-02 00:00]
  /// range.copyWith(bounds: RangeBounds.closedOpen).isMultiDay; // false
  /// ```
  bool get isMultiDay => !isSingleDay;

  /// Whether all the dates included in the range are on the same day.
  ///
  /// The [bounds] are respected: the first included date is [start], or
  /// [start] plus one microsecond if it is excluded, and the last included
  /// date is [end], or [end] minus one microsecond if it is excluded. The
  /// range is single-day when these two dates are on the same day (see
  /// [DateTimeHelper.isSameDay]). For a closed range they are [start]
  /// and [end].
  ///
  /// An empty range (see [isEmpty]) includes no date: it is single-day,
  /// because its [start] and [end] are the same instant. The same holds
  /// when the first included date is after the last, that is for a range
  /// with no date at microsecond resolution, such as the open range
  /// `(2023-05-31 23:59:59.999999, 2023-06-01 00:00)`.
  ///
  /// **Example:**
  /// ```dart
  /// final range = DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 2),
  ///   bounds: RangeBounds.closedOpen,
  /// );
  ///
  /// range.isSingleDay; // true: [2023-06-01 00:00, 2023-06-02 00:00)
  /// range.copyWith(bounds: RangeBounds.closed).isSingleDay; // false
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

  /// extend the range by [before] and [after], keeping the [bounds]
  DartDateRange extend({
    Duration? before,
    Duration? after,
  }) {
    return DartDateRange(
      start: start - (before ?? Duration.zero),
      end: end + (after ?? Duration.zero),
      bounds: bounds,
    );
  }

  /// convert [DartDateRange] to JSON
  ///
  /// `bounds` is written as the name of the [RangeBounds] value.
  ///
  /// Example:
  /// ```dart
  /// DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 8),
  ///   bounds: RangeBounds.closedOpen,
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
        (other is DartDateRange &&
            start == other.start &&
            end == other.end &&
            bounds == other.bounds);
  }

  @override
  int get hashCode => Object.hash(start, end, bounds);

  /// the range in math notation, with `[`/`]` for an included bound and
  /// `(`/`)` for an excluded one
  ///
  /// Example:
  /// ```dart
  /// DartDateRange(
  ///   start: DateTime(2023, 6, 1),
  ///   end: DateTime(2023, 6, 7),
  ///   bounds: RangeBounds.closedOpen,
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

/// the [RangeBounds] with the given inclusion of the start and of the end
RangeBounds _boundsOf({
  required bool startInclusive,
  required bool endInclusive,
}) {
  if (startInclusive) {
    return endInclusive ? RangeBounds.closed : RangeBounds.closedOpen;
  }
  return endInclusive ? RangeBounds.openClosed : RangeBounds.open;
}

abstract class _DartDateRangeError {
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

  static ArgumentError calendarStepNotPositiveError(ISODuration step) =>
      ArgumentError.value(
        step,
        'step',
        'Step must be positive: not zero and with no negative component',
      );
}
