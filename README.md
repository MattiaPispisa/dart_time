# Dart Time

[![dart_time_badge][dart_time_badge]][pub_link]
[![pub points][pub_points]][pub_link]
[![pub likes][pub_likes]][pub_link]
[![codecov][codecov_badge]][codecov_link]
[![ci_badge][ci_badge]][ci_link]
[![License: MIT][license_badge]][license_link]
[![pub publisher][pub_publisher]][pub_publisher_link]
[![style: very good analysis][badge_very_good_analysis]][badge_very_good_analysis_link]

- [Dart Time](#dart-time)
  - [What's Included](#whats-included)
    - [**Extensions**](#extensions)
    - [**Specialized Classes**](#specialized-classes)
    - [**Key Features**](#key-features)
  - [Installation](#installation)
  - [Usage](#usage)
  - [API Quick Reference](#api-quick-reference)
    - [**Extensions**](#extensions-1)
      - [`DateTimeHelper` - Enhanced DateTime](#datetimehelper---enhanced-datetime)
      - [`IterableDateTimeHelper` - Enhanced Iterable](#iterabledatetimehelper---enhanced-iterable)
      - [`DurationHelper` - Enhanced Duration](#durationhelper---enhanced-duration)
      - [`IntDurationHelper` \& `NumDurationHelper`](#intdurationhelper--numdurationhelper)
    - [**Classes**](#classes)
      - [`ClockTime` - Time without Date](#clocktime---time-without-date)
      - [`ClockTimeInterval` - Clock-Time Intervals](#clocktimeinterval---clock-time-intervals)
      - [`DateTimeInterval` - Date-Time Intervals](#datetimeinterval---date-time-intervals)
      - [`IsoDuration` - ISO 8601 Durations](#isoduration---iso-8601-durations)
      - [`WorkCalendar` - Work Calendar](#workcalendar---work-calendar)
      - [`ActivityScheduler` - Activity Scheduler](#activityscheduler---activity-scheduler)
    - [TimeGranularity Enum](#timegranularity-enum)


A comprehensive Dart library that extends and enhances Dart's built-in time functionality. This library provides powerful extensions to `DateTime` and `Duration`, plus specialized classes for advanced time operations.

## What's Included

### **Extensions**
Enhance existing Dart types with additional functionality:

- **`DateTimeHelper`** - Extends `DateTime` with 50+ methods for date manipulation, boundary calculations, granular comparisons, and DST-aware arithmetic
- **`DurationHelper`** - Extends `Duration` with formatting, validation, rounding, and ISO 8601 conversion
- **`IntDurationHelper`** - Extends `int` to create durations easily (e.g., `5.days`, `30.minutes`)
- **`NumDurationHelper`** - Extends `num` for fractional durations (e.g., `2.5.fractionalHours`)
- **`IterableDateTimeHelper`** - Extends `Iterable<DateTime>` with helper methods for dates manipulation

### **Specialized Classes**
New types for specific time-related operations:

- **`ClockTime`** - Represents time-of-day (14:30:45) without date information, with 12/24-hour formatting and time-period detection
- **`ClockTimeInterval`** - Represents clock-time intervals for schedule management and time-based filtering
- **`DateTimeInterval`** - Powerful date-time interval operations with closed, open and half-open bounds, iteration by exact or calendar steps, overlap detection, and boundary calculations
- **`IsoDuration`** - Full ISO 8601 duration support with positive/negative durations, component-based operations and calendar-aware application to dates
- **`WorkCalendar`** - Provides utilities for working days and holidays
- **`ActivityScheduler`** - Provides utilities for finding available time slots for scheduling

### **Key Features**

- **DST-Aware Operations**: Handle Daylight Saving Time transitions correctly, choosing between exact time and wall-clock (`wallClock: true`) arithmetic
- **Calendar Arithmetic**: Month-end clamping for `addMonths`/`addYears` (Jan 31 + 1 month = Feb 28), `startOfWeek`/`endOfWeek` and `roundTo` to a time grid
- **Testable Current Time**: `isFuture`, `isPast`, `ClockTime.now` and `DateTimeInterval.today` read the time from [`package:clock`][clock_link], so tests can fix it with `withClock` (add `clock` to your own pubspec, e.g. `dart pub add dev:clock`)
- **Granular Time Comparisons**: Compare dates/times at different precision levels (year, month, day, hour, etc.)
- **ISO 8601 Compliance**: Full standard support for durations and week numbering, and calendar-aware application of an `IsoDuration` to a date (`P1D` keeps the clock time, `PT24H` adds 24 real hours)
- **Flexible Formatting**: Multiple output formats for different use cases
- **Comprehensive Interval Operations**: Closed, open and half-open intervals, overlap detection, intersection, iteration through time periods by exact or calendar steps
- **Type Safety**: Immutable objects with clear APIs and extensive validation

## Installation

**❗ In order to start using Dart Time you must have the [Dart SDK][dart_install_link] installed on your machine (minimum Dart SDK version: `3.5.0` (08/2024))**

Install via `dart pub add`:

```sh
dart pub add dart_time
```

## Usage

```dart
import 'package:dart_time/dart_time.dart';

void main() {
  // 🔧 DateTime Extensions - Enhanced date manipulation
  final date = DateTime(2023, 6, 15, 14, 30);
  
  print(date.startOfDay);        // 2023-06-15 00:00:00.000
  print(date.endOfMonth);        // 2023-06-30 23:59:59.999999
  print(date.addMonths(2));      // 2023-08-15 14:30:00.000
  print(date.quarter);           // 2 (second quarter)
  print(date.isLeapYear);        // false
  print(date.daysInMonth);       // 30
  print(date.startOfWeek());     // 2023-06-12 00:00:00.000 (Monday)
  print(date.endOfWeek());       // 2023-06-18 23:59:59.999999 (Sunday)
  print(DateTime(2023, 6, 15, 10, 52).roundTo(Duration(minutes: 15)));
  // 2023-06-15 10:45:00.000

  // Month-end clamping
  print(DateTime(2023, 1, 31).addMonths(1)); // 2023-02-28 00:00:00.000
  print(DateTime(2024, 2, 29).addYears(1));  // 2025-02-28 00:00:00.000

  // Daylight saving (Europe/Rome, March 26, 2023 lasts 23 hours)
  final beforeDst = DateTime(2023, 3, 25, 12);
  print(beforeDst.addDays(1));                  // 2023-03-26 13:00:00.000
  print(beforeDst.addDays(1, wallClock: true)); // 2023-03-26 12:00:00.000
  
  // 🔧 Duration Extensions - Easy duration creation and formatting
  final duration = 2.5.fractionalHours;  // 2 hours 30 minutes
  print(duration.hhmmss);                 // "02:30:00"
  print(duration.inFractionalHours);      // 2.5
  print(90.minutes.roundToHour());        // 2 hours
  
  // 📅 ClockTime - Time-of-day operations without dates
  final meetingTime = ClockTime(14, minute: 30);  // 2:30 PM
  print(meetingTime.format12Hour);                 // "2:30 PM"
  print(meetingTime.isAfternoon);                  // true
  print(meetingTime.minutesSinceMidnight);         // 870
  
  final lunchBreak = ClockTimeInterval(
    start: ClockTime(12),
    end: ClockTime(13),
  );
  final workHours = ClockTimeInterval(
    start: ClockTime(9),
    end: ClockTime(17),
  );
  
  // 📅 Date-Time Intervals - Powerful interval operations
  final quarter = DateTimeInterval(
    start: DateTime(2023, 7, 1),   // Q3 start
    end: DateTime(2023, 9, 30),    // Q3 end
  );
  
  print(quarter.duration.inDays);        // 91 days
  print(quarter.includes(DateTime(2023, 8, 15)));  // true
  
  // Iterate through all Mondays in the quarter
  final mondays = quarter.dates
    .where((date) => date.weekday == DateTime.monday)
    .toList();

  // Half-open intervals: [start, end)
  final week = DateTimeInterval(
    start: DateTime(2023, 6, 1),
    end: DateTime(2023, 6, 8),
    bounds: IntervalBounds.closedOpen,
  );
  print(week);                               // [2023-06-01T00:00:00.000, 2023-06-08T00:00:00.000)
  print(week.includes(DateTime(2023, 6, 8))); // false
  print(week.dates.length);                  // 7

  // Calendar steps: monthly from January 31
  final months = DateTimeInterval(
    start: DateTime(2023, 1, 31),
    end: DateTime(2023, 4, 30),
  ).calendarStep(IsoDuration(months: 1));
  print(months.toList());
  // [2023-01-31 00:00:00.000, 2023-02-28 00:00:00.000,
  //  2023-03-31 00:00:00.000, 2023-04-30 00:00:00.000]
  
  // 📅 ISO Duration - Standards-compliant duration handling
  final projectDuration = IsoDuration.parse('P1Y2M15DT5H30M');
  print(projectDuration.years);          // 1
  print(projectDuration.months);         // 2
  print(projectDuration.days);           // 15
  print(projectDuration.toIso());        // "P1Y2M15DT5H30M"
  
  // Negative durations supported
  final timeAgo = IsoDuration.parse('-P6M');  // 6 months ago
  print(timeAgo.isNegative);                  // true

  // Apply an ISO duration to a date, with calendar arithmetic
  final oneMonthOneDay = IsoDuration(months: 1, days: 1);
  print(DateTime(2023, 1, 31).addIsoDuration(oneMonthOneDay)); // 2023-03-01 00:00:00.000
  print(oneMonthOneDay.subtractFrom(DateTime(2023, 3, 1)));    // 2023-01-31 00:00:00.000
  print(IsoDuration.between(DateTime(2023, 1, 31), DateTime(2023, 3, 1)).toIso()); // "P1M1D"
  print((-oneMonthOneDay).toIso());                            // "-P1M1D"
  print((oneMonthOneDay * 3).toIso());                         // "P3M3D"

  // 📅 Work Calendar - Working days and holidays
  final calendar = WorkCalendar(
    workingDays: const {
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    },
    holidays: {
      DateTime(2023, 6, 15),
    },
  );
  print(calendar.isWorkingDay(DateTime(2023, 6, 15))); // false
  print(calendar.isHoliday(DateTime(2023, 6, 15))); // true

  // 📅 Activity Scheduler - Find available time slots
  final availableSlots = ActivityScheduler.findAvailableSlots(
    period: DateTimeInterval(start: DateTime(2023, 6, 15), end: DateTime(2023, 6, 19)),
    slotDuration: Duration(hours: 1),
    busySlots: [],
    maxSlots: 2,
    workingHours: (date) => [workHours],
  );
  print(availableSlots); // [2023-06-15 09:00:00.000, 2023-06-15 09:15:00.000]
  final nextSlot = ActivityScheduler.findNextSlot(
    from: DateTime(2023, 6, 15),
    slotDuration: Duration(hours: 1),
    slotInterval: Duration(minutes: 15),
    busySlots: [],
    workingHours: (date) => [workHours],
  );
  print(nextSlot); // 2023-06-15 09:00:00.000
}
```

## API Quick Reference

> 💡 **Tip**: For complete API documentation with all methods and parameters, see the [full documentation](https://pub.dev/documentation/dart_time/latest/).

### **Extensions**

#### `DateTimeHelper` - Enhanced DateTime
Extends `DateTime` with 50+ additional methods:

**Boundaries & Navigation**
```dart
date.startOfDay, date.endOfMonth, date.nextDay, date.previousDay
date.startOfQuarter, date.endOfYear, date.quarter
date.startOfWeek(), date.endOfWeek()   // Monday 00:00 / Sunday 23:59:59.999999
date.startOfWeek(DateTime.sunday)      // weeks starting on Sunday
```

**Rounding**
```dart
final time = DateTime(2023, 6, 15, 10, 52);
time.roundTo(Duration(minutes: 15))                              // 10:45 (nearest, the default)
time.roundTo(Duration(minutes: 15), mode: TimeRoundingMode.floor) // 10:45
time.roundTo(Duration(minutes: 15), mode: TimeRoundingMode.ceil)  // 11:00
```

**Calendar Information**  
```dart
date.isLeapYear, date.daysInMonth, date.daysInYear
date.isoWeekOfYear, date.isSameWeek(other)
```

**DST-Aware Arithmetic**
```dart
date.addMonths(2), date.addDays(5, wallClock: true)
date.subYears(1), date.addHours(3)

// By default add*/sub* add exact time; wallClock: true moves the calendar
// fields and keeps the clock time (Europe/Rome, March 26, 2023 lasts 23 hours)
DateTime(2023, 3, 25, 12).addDays(1)                  // 2023-03-26 13:00
DateTime(2023, 3, 25, 12).addDays(1, wallClock: true) // 2023-03-26 12:00

// Months and years clamp to the last day of the target month
DateTime(2023, 1, 31).addMonths(1)   // 2023-02-28
DateTime(2023, 3, 31).subMonths(1)   // 2023-02-28
DateTime(2024, 2, 29).addYears(1)    // 2025-02-28

// Apply an IsoDuration with calendar arithmetic
DateTime(2023, 1, 31).addIsoDuration(IsoDuration(months: 1, days: 1)) // 2023-03-01
DateTime(2023, 3, 31).subIsoDuration(IsoDuration(months: 1))          // 2023-02-28
```

**Current Time**
`isFuture`, `isPast`, `ClockTime.now()` and `DateTimeInterval.today()` read the current time from [`package:clock`][clock_link], so tests can fix it with `withClock`. `dart_time` does not re-export `package:clock`, so add it to your own pubspec to use `withClock` and `Clock.fixed` in your tests:

```sh
dart pub add dev:clock
```

```dart
import 'package:clock/clock.dart';

withClock(Clock.fixed(DateTime(2023, 6, 15, 12)), () {
  DateTime(2023, 6, 16).isFuture  // true
  ClockTime.now()                 // 12:00
  DateTimeInterval.today()        // [2023-06-15T00:00:00.000, 2023-06-15T23:59:59.999999]
});
```

**Granular Comparisons**
```dart
date.isSameDay(other), date.isSameMonth(other)
date.isGranularAfter(other, TimeGranularity.hour)
```

**Date Comparison**
```dart
date.isFuture, date.isPast
date.isMonday, date.isTuesday, date.isWednesday, date.isThursday, date.isFriday, date.isSaturday, date.isSunday
date.isWeekend, date.isWeekday
```

#### `IterableDateTimeHelper` - Enhanced Iterable<DateTime>
Extends `Iterable<DateTime>` with helper methods for date manipulation:
```dart
dates.max();
dates.min();
```

#### `DurationHelper` - Enhanced Duration
Extends `Duration` with formatting and utilities:

```dart
duration.hhmmss              // "02:30:00"
duration.inFractionalHours   // 2.5
duration.roundToHour()       // Round to nearest hour
duration.isLongerThan(other) // Comparison
```

#### `IntDurationHelper` & `NumDurationHelper`
Easy duration creation from numbers:

```dart
5.days                  // Duration(days: 5)
30.minutes             // Duration(minutes: 30)  
2.5.fractionalHours    // 2 hours 30 minutes
```

### **Classes**

#### `ClockTime` - Time without Date
Represents time-of-day independently from dates:

```dart
ClockTime(14, minute: 30)         // 2:30 PM
ClockTime.parse("14:30:45")       // Parse time string
time.format12Hour                 // "2:30 PM"
time.isAfternoon                  // true
time.addHours(2)                  // 4:30 PM
```

#### `ClockTimeInterval` - Clock-Time Intervals
```dart
final workHours = ClockTimeInterval(
  start: ClockTime(9),   // 9:00 AM
  end: ClockTime(17),    // 5:00 PM
);
workHours.includes(DateTime.now());
```

#### `DateTimeInterval` - Date-Time Intervals
Powerful date-time interval operations:

```dart
final quarter = DateTimeInterval(
  start: DateTime(2023, 7, 1),
  end: DateTime(2023, 9, 30),
);

quarter.duration.inDays         // 91
quarter.includes(someDate)      // true/false
quarter.dates.toList()          // All dates in the interval
quarter.cross(otherInterval)    // Check overlap
quarter.toString()              // [2023-07-01T00:00:00.000, 2023-09-30T00:00:00.000]
```

Intervals are closed `[]` by default; `bounds` makes them `[)`, `(]` or `()`:

```dart
final week = DateTimeInterval(
  start: DateTime(2023, 6, 1),
  end: DateTime(2023, 6, 8),
  bounds: IntervalBounds.closedOpen,  // [start, end)
);
week.includes(DateTime(2023, 6, 8))  // false
week.startInclusive                  // true
week.endInclusive                    // false
week.isEmpty                         // false
week.dates.length                    // 7

final nextWeek = DateTimeInterval(start: DateTime(2023, 6, 8), end: DateTime(2023, 6, 15));
week.cross(nextWeek)                 // false: [a, b) and [b, c] do not overlap
```

`step` moves by an exact `Duration`, `calendarStep` by an `IsoDuration` with calendar arithmetic, without accumulating the month-end clamp:

```dart
DateTimeInterval(start: DateTime(2023, 1, 31), end: DateTime(2023, 5, 31))
    .calendarStep(IsoDuration(months: 1))
// 2023-01-31, 2023-02-28, 2023-03-31, 2023-04-30, 2023-05-31
```

#### `IsoDuration` - ISO 8601 Durations
Full ISO 8601 duration support with negative durations:

```dart
IsoDuration.parse("P1Y2M3DT4H30M")   // 1 year, 2 months, 3 days, 4h 30m
IsoDuration.parse("-P6M")            // 6 months ago
IsoDuration.parse("PT1.5S")          // 1 second, 500 milliseconds
IsoDuration.parse("PT1,5H")          // 1 hour, 30 minutes
duration.toIso()                     // Convert back to string
duration.isNegative                  // Check if negative
```

Negate, multiply, measure and apply to dates (years and months first with a month-end clamp, then weeks and days as calendar days, then hours and smaller units as exact time):

```dart
final iso = IsoDuration.parse("P1M2D");
iso.negate().toIso()                 // "-P1M2D"
(-iso).toIso()                       // "-P1M2D"
(iso * 3).toIso()                    // "P3M6D"

IsoDuration.parse("P1M").addTo(DateTime(2023, 1, 31))         // 2023-02-28
IsoDuration.parse("P1M").subtractFrom(DateTime(2023, 3, 31))  // 2023-02-28
IsoDuration.between(DateTime(2023, 1, 31), DateTime(2023, 3, 1)).toIso() // "P1M1D"

// Across a daylight saving change (Europe/Rome, March 26, 2023)
final start = DateTime(2023, 3, 25, 14, 30);
start.addIsoDuration(IsoDuration.parse("P1D"))   // 2023-03-26 14:30
start.addIsoDuration(IsoDuration.parse("PT24H")) // 2023-03-26 15:30
```

#### `WorkCalendar` - Work Calendar
Provides utilities for working days and holidays

```dart
final calendar = WorkCalendar();
print(calendar.isWorkingDay(DateTime(2023, 6, 15)));
```

#### `ActivityScheduler` - Activity Scheduler
Provides utilities for finding available time slots for scheduling activities, meetings, or appointments

```dart
final availableSlots = ActivityScheduler.findAvailableSlots(
  period: DateTimeInterval(start: DateTime(2023, 6, 15), end: DateTime(2023, 6, 19)),
  slotDuration: Duration(hours: 1),
  busySlots: [],
  workingHours: (date) => [workHours],
);
print(availableSlots);
final nextSlot = ActivityScheduler.findNextSlot(
  from: DateTime.now(),
  slotDuration: Duration(hours: 1),
  slotInterval: Duration(minutes: 15),
  busySlots: [],
  workingHours: (date) => [workHours],
);
print(nextSlot);
```




### TimeGranularity Enum
Control precision for comparisons:
```dart
TimeGranularity.year      // Compare by year only
TimeGranularity.month     // Compare by month
TimeGranularity.day       // Compare by day
TimeGranularity.hour      // Compare by hour
// ... and more: minute, second, millisecond, microsecond
```

---

[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[dart_time_badge]: https://img.shields.io/pub/v/dart_time.svg
[codecov_badge]: https://img.shields.io/codecov/c/github/MattiaPispisa/dart_time/main?logo=codecov
[codecov_link]: https://app.codecov.io/gh/MattiaPispisa/dart_time/tree/main
[ci_badge]: https://img.shields.io/github/actions/workflow/status/MattiaPispisa/dart_time/main.yaml
[ci_link]: https://github.com/MattiaPispisa/dart_time/actions/workflows/main.yaml
[pub_points]: https://img.shields.io/pub/points/dart_time
[pub_link]: https://pub.dev/packages/dart_time
[pub_publisher]: https://img.shields.io/pub/publisher/dart_time
[pub_publisher_link]: https://pub.dev/packages?q=publisher%3Amattiapispisa.it
[pub_likes]: https://img.shields.io/pub/likes/dart_time
[badge_very_good_analysis]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[badge_very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
[dart_install_link]: https://dart.dev/get-dart
[clock_link]: https://pub.dev/packages/clock
