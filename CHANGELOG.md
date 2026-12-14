## Unreleased

### Features

- `DateTime`: `startOfWeek` and `endOfWeek` (configurable first day), `roundTo` with `TimeRoundingMode` (`floor`, `ceil` or `nearest` to a step that divides a day: `10:52` → `10:45` with 15 minutes), `addIsoDuration` and `subIsoDuration`
- `IsoDuration`: decimal fraction on the last time component (`PT0.5S`, `PT1,25M`), `milliseconds` and `microseconds`, `negate` and unary `-`, `*` by an `int`, `addTo` and `subtractFrom` with calendar arithmetic as in ECMAScript Temporal (`P1D` keeps the clock time, `PT24H` adds 24 real hours), `between(start, end)` (`2023-01-31` → `2023-03-01` is `P1M1D`)
- `DateTimeInterval`: `bounds` with `IntervalBounds` (`[]` by default, `[)`, `(]`, `()`), followed by every method, JSON and equality, the `startInclusive`, `endInclusive` and `isEmpty` getters, and `calendarStep(IsoDuration)` to iterate by calendar steps (monthly from `01-31`: `01-31`, `02-28`, `03-31`, ...)
- `isFuture`, `isPast`, `ClockTime.now` and `DateTimeInterval.today` read the current time from `package:clock`, so tests can fix it with `withClock`

### Breaking changes

- `DartDateRange` is renamed `DateTimeInterval` and `ClockTimeRange` `ClockTimeInterval` (and `effectiveRange` `effectiveInterval`), to avoid the `DateTimeRange` of Flutter and use the ISO 8601 term: rename the references;
  `date_range.dart` and `clock_time_range.dart` are renamed `date_time_interval.dart` and `clock_time_interval.dart`; imports of `package:dart_time/dart_time.dart` are not affected
- `ISODuration` is renamed `IsoDuration`, `DurationHelper.parseISO` `parseIso`, and the `TimeGranularity` values and getters are singular (`millisecond`, `microsecond`, `isMillisecond`, `isMicrosecond`, and the `millisecond:`/`microsecond:` parameters of `map`), following Effective Dart: rename the references
- `ignoreDaylightSavings` is renamed `wallClock` on `addDays`, `addHours`, `addMinutes`, `addSeconds`, `addMilliseconds`, `addMicroseconds` and the `sub*` methods: only the name changes, rename the argument
- `addMonths`, `subMonths`, `addYears` and `subYears` clamp to the last day of the month (`2023-01-31` + 1 month is `2023-02-28`, was `2023-03-03`), like Java and Temporal
- `nextDay` and `previousDay` move by a calendar day and keep the time across daylight saving changes; for exactly 24 hours use `add(const Duration(days: 1))`
- `spanInDays` counts calendar days instead of periods of 24 hours (`2023-06-15 23:00` → `2023-06-16 01:00` is 1 day)
- `DateTimeHelper.copyWith` is removed in favor of `DateTime.copyWith` from `dart:core`: calls keep compiling, and the methods built on it (`startOf*`, `endOf*`, `copyTime`, `addMonths`, ...) keep a UTC date in UTC (thx to @gabriarceus)
- `endOfQuarter` ends at `23:59:59.999999`, like `endOfMonth` (thx to @gabriarceus)
- `ClockTime` `+` and `-` keep seconds, milliseconds and microseconds (thx to @gabriarceus)
- `ClockTime.parse` throws an `ArgumentError` for values out of range (`'24:00'`, `'-1:00'`) and for fields that are not numbers, instead of wrapping them or throwing a `FormatException`
- `IsoDuration.parse` throws an `ArgumentError` for signed components (`P-5D`) and fractional dates (`P1.5D`), and `tryParse` returns `null` (thx to @gabriarceus)
- `IsoDuration.parse` and `DurationHelper.parseIso` follow the ISO 8601 grammar: they reject `P`, `PT`, `PY`, `P1DT` and components too large for an `int`
- `IsoDuration.toString` has a space after `seconds:` and ends with `milliseconds` and `microseconds` (thx to @gabriarceus)
- `Duration.toIsoDuration` and `toIsoString` keep milliseconds and microseconds (`Duration(milliseconds: 500)` is `PT0.5S`, was `P0D`)
- `DateTimeInterval.toString` uses the bounds notation (`[2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000)`) instead of `start: ... -- end: ...`
- `actvity_scheduler.dart` is renamed `activity_scheduler.dart`; imports of `package:dart_time/dart_time.dart` are not affected (thx to @gabriarceus)
- The minimum Dart SDK is 3.5.0, the first that keeps microseconds in `DateTime` on the web, where `endOf*` rounded `.999999` up (thx to @gabriarceus)

### Fixes

- `ClockTime.toString` pads the fields (`09:05:00.000000`, was `90:50:00.000000`) (thx to @gabriarceus)
- `DateTimeInterval.cross` is `true` when one interval contains the other (thx to @gabriarceus)
- `Duration.toIsoDuration` and `toIsoString` keep the sign of negative durations (thx to @gabriarceus)
- `isoWeekOfYear` is right across daylight saving changes and before ISO week 1 (thx to @gabriarceus)
- `isSame*`, `isGranular*`, `isSameOrBefore` and `isSameOrAfter` compare a UTC and a local date in the same time zone
- `WorkCalendar` matches holidays by calendar date, whether they are UTC or local
- Across daylight saving changes these move by calendar days, not 24 hours: `endOfMonth`, `daysInMonth`, `isSameWeek`, `DateTimeInterval.dates`, the `WorkCalendar` working-day methods and `ActivityScheduler`, which no longer loops forever or repeats slots
- `ClockTimeInterval.effectiveInterval` and `includes` end a night shift at its end time, also on the day the clocks go forward
- `ActivityScheduler` reads the working hours as local times also for a UTC input, and returns the slots in the time zone of the input
- `mode` counts the same instant in UTC and in local time as one date

## 0.2.0

- Add `ActivityScheduler` class for finding available time slots
- Add `WorkCalendar` class for working days and holidays
- Add `effectiveRange` method to `ClockTimeRange` class
- Add `median`, `mode`, `averageGap` methods to `Iterable<DateTime>` extension
- Add `merge` method to `DartDateRange` class
- Add `inDate` method to `ClockTime` class
- chore: use `DateTime` and `Duration` constants for better readability
- chore: move errors to separate classes

## 0.1.0

- Initial release