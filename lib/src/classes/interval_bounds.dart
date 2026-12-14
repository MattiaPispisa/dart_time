/// [IntervalBounds] tells whether the start and the end of an interval are
/// part of the interval, in the math notation `[]`, `[)`, `(]` and `()`.
///
/// Used by `DateTimeInterval`.
///
/// Example:
/// ```dart
/// final interval = DateTimeInterval(
///   start: DateTime(2023, 6, 1),
///   end: DateTime(2023, 6, 7),
///   bounds: IntervalBounds.closedOpen,
/// );
///
/// interval.includes(DateTime(2023, 6, 1)); // true
/// interval.includes(DateTime(2023, 6, 7)); // false
///
/// IntervalBounds.closedOpen.startInclusive; // true
/// IntervalBounds.closedOpen.endInclusive; // false
/// ```
enum IntervalBounds {
  /// closed - `[start, end]`: both the start and the end are included
  closed,

  /// closedOpen - `[start, end)`: the start is included, the end is not
  closedOpen,

  /// openClosed - `(start, end]`: the start is not included, the end is
  openClosed,

  /// open - `(start, end)`: neither the start nor the end are included
  open;

  /// whether the start is part of the interval (`[`)
  ///
  /// Example:
  /// ```dart
  /// IntervalBounds.closedOpen.startInclusive; // true
  /// IntervalBounds.openClosed.startInclusive; // false
  /// ```
  bool get startInclusive => this == closed || this == closedOpen;

  /// whether the end is part of the interval (`]`)
  ///
  /// Example:
  /// ```dart
  /// IntervalBounds.closedOpen.endInclusive; // false
  /// IntervalBounds.openClosed.endInclusive; // true
  /// ```
  bool get endInclusive => this == closed || this == openClosed;
}
