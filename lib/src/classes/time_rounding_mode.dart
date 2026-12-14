/// [TimeRoundingMode] is the direction used to round a time to a grid.
///
/// Used by `DateTimeHelper.roundTo`.
///
/// Example:
/// ```dart
/// final date = DateTime(2023, 6, 15, 10, 52);
/// const step = Duration(minutes: 15);
///
/// date.roundTo(step, mode: TimeRoundingMode.floor); // 10:45
/// date.roundTo(step, mode: TimeRoundingMode.ceil); // 11:00
/// date.roundTo(step); // 10:45 (nearest)
/// ```
enum TimeRoundingMode {
  /// floor - round down to the previous point of the grid
  floor,

  /// ceil - round up to the next point of the grid
  ceil,

  /// nearest - round to the closest point of the grid; a time exactly
  /// halfway between two points is rounded up
  nearest,
}
