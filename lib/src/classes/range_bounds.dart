/// [RangeBounds] tells whether the start and the end of a range are part of
/// the range, in the math notation `[]`, `[)`, `(]` and `()`.
///
/// Used by `DartDateRange`.
///
/// Example:
/// ```dart
/// final range = DartDateRange(
///   start: DateTime(2023, 6, 1),
///   end: DateTime(2023, 6, 7),
///   bounds: RangeBounds.closedOpen,
/// );
///
/// range.includes(DateTime(2023, 6, 1)); // true
/// range.includes(DateTime(2023, 6, 7)); // false
///
/// RangeBounds.closedOpen.startInclusive; // true
/// RangeBounds.closedOpen.endInclusive; // false
/// ```
enum RangeBounds {
  /// closed - `[start, end]`: both the start and the end are included
  closed,

  /// closedOpen - `[start, end)`: the start is included, the end is not
  closedOpen,

  /// openClosed - `(start, end]`: the start is not included, the end is
  openClosed,

  /// open - `(start, end)`: neither the start nor the end are included
  open;

  /// whether the start is part of the range (`[`)
  ///
  /// Example:
  /// ```dart
  /// RangeBounds.closedOpen.startInclusive; // true
  /// RangeBounds.openClosed.startInclusive; // false
  /// ```
  bool get startInclusive => this == closed || this == closedOpen;

  /// whether the end is part of the range (`]`)
  ///
  /// Example:
  /// ```dart
  /// RangeBounds.closedOpen.endInclusive; // false
  /// RangeBounds.openClosed.endInclusive; // true
  /// ```
  bool get endInclusive => this == closed || this == openClosed;
}
