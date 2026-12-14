## Unreleased

### Features

- `ISODuration` supports a decimal fraction on the last component, if it is hours, minutes or seconds, as in ISO 8601 and ECMAScript Temporal: 1 to 9 digits after `.` or `,` (`PT0.5S`, `PT1,25M`, `PT1.5H`). The fraction is spread over the smaller components, and digits below the microsecond are dropped, as `DateTime.parse` does
- Add `ISODuration.milliseconds` and `ISODuration.microseconds`. `toIso` writes them as a fraction of the seconds (`PT1.25S`), and `toDuration`, `toJson`, `fromJson`, `copyWith` and `DurationHelper.parseISO` keep them. `fromJson` still reads JSON without them
- `isFuture`, `isPast`, `ClockTime.now` and `DartDateRange.today` read the current time from `package:clock`, so tests can fix it with `withClock`
- Add `startOfWeek` and `endOfWeek` to `DateTime`: the midnight of the first day and the `23:59:59.999999` of the last day of the week that contains the date, with a configurable first day (`DateTime.monday` by default). They move by calendar days and keep a UTC date in UTC, and throw an `ArgumentError` for a first day out of `1..7`
- Add `roundTo` to `DateTime` and the `TimeRoundingMode` enum: round a date to a multiple of a step counted from the local midnight, in `floor`, `ceil` or `nearest` mode (`nearest` by default, ties round up), as in `DateTime(2023, 6, 15, 10, 52).roundTo(const Duration(minutes: 15))` = `10:45`. The grid follows the wall clock, so it is not shifted on a daylight saving day, and a result past `24:00` moves to the next day. A UTC date stays in UTC. Throws an `ArgumentError` for a step that is not positive or does not divide a day exactly (7 minutes, 25 hours)
- Add `ISODuration.negate` and the unary `-` operator: every component changes sign (`ISODuration.parse('P1M2D').negate().toIso()` is `-P1M2D`, `-ISODuration.parse('-PT1.5S')` equals `ISODuration.parse('PT1.5S')`), and a zero duration stays zero
- Add `ISODuration.addTo` and `ISODuration.subtractFrom`, and `addIsoDuration` and `subIsoDuration` on `DateTime`, to apply an `ISODuration` to a date with calendar arithmetic, as in ECMAScript Temporal. Years and months are added together with a single clamp to the end of the month (`DateTime(2024, 2, 29)` + `P1Y1M` is `2025-03-29`), then weeks and days as calendar days that keep the clock time, then hours, minutes, seconds, milliseconds and microseconds as exact time. So, across a daylight saving change, `P1D` keeps the clock time and `PT24H` adds 24 real hours. A UTC date stays in UTC. `toDuration` still ignores years and months and counts days as 24 hours
- Add `ISODuration.between(start, end)`: the calendar duration from `start` to `end`, as the ECMAScript Temporal `until`. It takes the largest number of whole months (with the clamp to the end of the month), then of calendar days, then the rest as exact time, so `start.addIsoDuration(ISODuration.between(start, end))` is at the same moment as `end` (`2023-01-31` → `2023-03-01` is `P1M1D`; across the change to summer time, `2023-03-25 14:30` → `2023-03-26 14:30` is `P1D`). Weeks are always 0, all the components have the same sign (negative if `end` is before `start`), and `end` is converted to the time zone of `start`
- Add `RangeBounds` and the `bounds` parameter of `DartDateRange`: a range can be closed `[]` (the default, so existing code does not change), `[)`, `(]` or `()`, with the `startInclusive`, `endInclusive` and `isEmpty` getters. `includes`, `cross`, `contains`, `step`, `dates` and `merge` respect the bounds (`[a, b)` and `[b, c]` do not cross, `[a, b]` and `[b, c]` do), and `extend` and `copyWith` keep them. A range whose start and end are the same instant is allowed with any bounds, and is empty unless it is closed: an empty range includes and crosses nothing, is contained in every range and is ignored by `merge`, as in PostgreSQL. `toJson` writes `bounds`, and `fromJson` reads JSON without it as closed and throws an `ArgumentError` for an unknown value. `==` and `hashCode` compare the bounds, and `isSingleDay` and `isMultiDay` follow them (`[2023-06-01, 2023-06-02)` is single-day)
- Add the `*` operator to `ISODuration`: every component is multiplied by an `int` (`ISODuration.parse('P1M2D') * 3` is `P3M6D`). A factor of `0` gives a zero duration and a negative factor the negated multiple
- Add `DartDateRange.calendarStep(ISODuration step)`: the dates of the range moved from the start by a calendar step, with the arithmetic of `ISODuration.addTo`, unlike `step`, which adds an exact `Duration`. The i-th date is always `start + step * i`, so the clamp to the end of the month does not accumulate (monthly from `2023-01-31`: `01-31`, `02-28`, `03-31`, `04-30`, ...), and a weekly step keeps the clock time across a daylight saving change. The dates are generated lazily and respect the bounds. Throws an `ArgumentError` for a zero or negative step, or one with components of mixed signs. `dates` is now `calendarStep(ISODuration(days: 1))`, with the same results

### Breaking changes

- `DartDateRange.toString` uses the math notation of the bounds (`[2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000)`) instead of `start: ... -- end: ...`
- `addMonths`, `subMonths`, `addYears` and `subYears` clamp the day to the last day of the target month (`DateTime(2023, 1, 31).addMonths(1)` is `2023-02-28` instead of `2023-03-03`), like Java, ECMAScript Temporal and date-fns
- Rename the `ignoreDaylightSavings` parameter of `addDays`, `addHours`, `addMinutes`, `addSeconds`, `addMilliseconds`, `addMicroseconds` and the matching `sub*` methods to `wallClock`. Only the name changes: `ignoreDaylightSavings: true` becomes `wallClock: true`, the default is still `false` and the results are the same
- `ClockTime` `+` and `-` keep seconds, milliseconds and microseconds (thx to @gabriarceus)
- Remove `DateTimeHelper.copyWith` in favor of `DateTime.copyWith` from `dart:core`, which has the same parameters plus `isUtc`. Calls like `date.copyWith(...)` keep compiling, but now keep a UTC date in UTC. The methods built on it (`startOf*`, `endOf*`, `copyTime`, `addMonths`, `addYears`, `ClockTime.inDate`, ...) now return a UTC date for a UTC input, instead of a local date built from the UTC fields (thx to @gabriarceus)
- `endOfQuarter` ends at `23:59:59.999999`, like `endOfMonth` and `endOfYear` (thx to @gabriarceus)
- `ISODuration.parse` throws an `ArgumentError` for signed components (`P-5D`) and for fractional years, months, weeks and days (`P1.5D`), and `tryParse` returns `null`, instead of reading a wrong value. Fractional hours, minutes and seconds are now supported, see below (thx to @gabriarceus)
- `ISODuration.parse` and `DurationHelper.parseISO` follow the ISO 8601 grammar and reject a duration without components (`P`, `PT`), designators without digits (`PY`, `PDT`), a `T` without a time component (`P1DT`) and components too large for an `int`, where `tryParse` used to throw
- `ClockTime.parse` rejects values out of the ranges of the `ClockTime` factory with an `ArgumentError`: hours above 23 are no longer wrapped (`'24:00'`, `'25:00'`), negative values are rejected (`'-1:00'`), and fields that are not numbers throw an `ArgumentError` instead of a `FormatException`
- `nextDay` and `previousDay` move by a calendar day and keep the time of day, instead of adding or subtracting 24 hours. Across a daylight saving change they no longer shift the time by an hour. For exactly 24 hours use `add(const Duration(days: 1))`
- `spanInDays` counts the calendar days between the earliest and latest dates, instead of the periods of 24 hours: from `2023-06-15 23:00` to `2023-06-16 01:00` is 1 day, and across a daylight saving change no day is lost (in Europe, from March 30 to April 1, 2024 was 1 day)
- `ISODuration.toString` has a space after `seconds:`, and ends with `milliseconds` and `microseconds` (thx to @gabriarceus)
- `Duration.toIsoDuration` and `toIsoString` keep milliseconds and microseconds (`Duration(milliseconds: 500).toIsoString()` is `PT0.5S` instead of `P0D`)
- Rename `actvity_scheduler.dart` to `activity_scheduler.dart`. Code that imports `package:dart_time/dart_time.dart` is not affected (thx to @gabriarceus)
- The minimum Dart SDK is 3.5.0, the first version where `DateTime` keeps microseconds on the web. On older web SDKs, `endOfDay`, `endOfMonth`, `endOfYear` and the other `endOf*` getters rounded `.999999` up to the start of the next period (thx to @gabriarceus)

### Fixes

- `ClockTime.toString` pads the fields on the left (`09:05:00.000000` instead of `90:50:00.000000`) (thx to @gabriarceus)
- `DartDateRange.cross` returns `true` when one range contains the other (thx to @gabriarceus)
- `Duration.toIsoDuration` and `toIsoString` keep the sign of negative durations (thx to @gabriarceus)
- `isoWeekOfYear` returns the right week across daylight saving changes and for the days before ISO week 1 (thx to @gabriarceus)
- `isGranularSame`, `isSameDay`, `isSameWeek`, `isSameOrBefore`, `isSameOrAfter`, `isGranularBefore`, `isGranularAfter` and the other `isSame*` shortcuts convert the other date to the time zone of `this` when one date is UTC and the other is local, instead of truncating each date in its own zone
- `WorkCalendar` matches holidays by calendar date (year, month, day), whether the holiday or the checked date is UTC or local
- Across daylight saving changes, where a day lasts 23 or 25 hours, these methods move by calendar days instead of 24 hours:
  - `endOfMonth` and `daysInMonth` no longer lose the last day of a month that ends with a daylight saving change (March 2024 in Europe had 30 days)
  - `WorkCalendar.workingDaysBetween`, `isWorkingPeriod`, `nextWorkingDay`, `previousWorkingDay` and their `WithLimit` variants no longer skip or repeat a day, and return dates at midnight
  - `ActivityScheduler.findNextSlot` no longer loops forever from a non-working day of 25 hours, and `findAvailableSlots` no longer returns the slots of that day twice
  - `DartDateRange.dates` returns one date per calendar day, at the time of `start`
  - `ClockTimeRange.effectiveRange` and `includes` end a night shift at its end time
  - `isSameWeek` finds the right first day of the week
- `ActivityScheduler.findNextSlot` and `findAvailableSlots` read the working hours as local clock times also when `from` or `period` is UTC, and return the slots in the time zone of the input
- `ClockTimeRange.effectiveRange` builds the end of a range that crosses midnight on the next calendar day, so it is no longer moved by the daylight saving gap of the start day: `22:00-02:30` on `2023-03-26` in Rome ends at `2023-03-27 02:30` instead of `03:30`
- `mode` counts the same instant in UTC and in local time as the same date, like `max`, `min`, `median` and the sort methods already compare instants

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