import 'package:dart_time/dart_time.dart';
import 'package:test/test.dart';

import 'daylight_saving_days.dart';

/// Across a daylight saving change a day lasts 23 or 25 hours, so moving by
/// calendar days is not the same as moving by 24 hours.
/// These tests check that the calendar operations move by calendar days.
void main() {
  group('month length', () {
    const monthLengths = [31, 0, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

    for (final year in [2018, 2019, 2024]) {
      test('daysInMonth and endOfMonth are right for every month of $year', () {
        for (var month = 1; month <= 12; month++) {
          final expected = month == DateTime.february
              ? (DateTime(year).isLeapYear ? 29 : 28)
              : monthLengths[month - 1];
          final date = DateTime(year, month, 15);
          final endOfMonth = date.endOfMonth;

          expect(date.daysInMonth, equals(expected), reason: '$year-$month');
          expect(endOfMonth.month, equals(month), reason: '$year-$month');
          expect(endOfMonth.day, equals(expected), reason: '$year-$month');
          expect(endOfMonth.hour, equals(23), reason: '$year-$month');
          expect(endOfMonth.minute, equals(59), reason: '$year-$month');
        }
      });
    }
  });

  for (final day in kDaylightSavingDays) {
    group('daylight saving change on ${dstName(day)}', () {
      final allDays = WorkCalendar(
        workingDays: const {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
          DateTime.saturday,
          DateTime.sunday,
        },
      );

      group('nextDay and previousDay', () {
        // the same time of day as [date], [days] calendar days later.
        // Uses the actual time of [date]: where midnight does not exist
        // (Brazil, 2018-11-04), DateTime(..., 0) is already 01:00
        DateTime sameTimeOn(DateTime date, int days) => DateTime(
              date.year,
              date.month,
              date.day + days,
              date.hour,
              date.minute,
            );

        test('keep the time of day', () {
          for (final hour in [0, 12, 23]) {
            for (final days in [-1, 0, 1]) {
              final date = dstDate(day, days: days, hour: hour);

              expect(
                date.nextDay,
                equals(sameTimeOn(date, 1)),
                reason: '$date',
              );
              expect(
                date.previousDay,
                equals(sameTimeOn(date, -1)),
                reason: '$date',
              );
            }
          }
        });
      });

      group('isSameWeek', () {
        test('compares calendar days', () {
          final reference = dstDate(day, hour: 12);

          for (var firstDay = 1; firstDay <= 7; firstDay++) {
            var weekStarted = false;
            for (var days = 1; days <= 6; days++) {
              final (year, month, dayOfMonth) = day;
              weekStarted |=
                  DateTime.utc(year, month, dayOfMonth + days).weekday ==
                      firstDay;
              final date = dstDate(day, days: days, minute: 30);

              expect(
                date.isSameWeek(reference, firstDay),
                equals(!weekStarted),
                reason: '$date, first day of week $firstDay',
              );
              expect(
                reference.isSameWeek(date, firstDay),
                equals(!weekStarted),
                reason: '$date, first day of week $firstDay',
              );
            }
          }
        });
      });

      group('WorkCalendar', () {
        test('workingDaysBetween returns every calendar day at midnight', () {
          final start = dstDate(day, days: -2);
          final end = dstDate(day, days: 2);

          expect(
            allDays.workingDaysBetween(start: start, end: end, inclusive: true),
            equals([
              for (var days = -2; days <= 2; days++) dstDate(day, days: days),
            ]),
          );
          expect(
            allDays.workingDaysBetween(start: start, end: end),
            equals([
              for (var days = -1; days <= 1; days++) dstDate(day, days: days),
            ]),
          );
        });

        test('nextWorkingDay moves to the next calendar day', () {
          expect(
            allDays.nextWorkingDay(dstDate(day, minute: 30)),
            equals(dstDate(day, days: 1)),
          );
          expect(
            allDays.nextWorkingDay(dstDate(day, days: -1, hour: 23)),
            equals(dstDate(day)),
          );
          expect(
            allDays.nextWorkingDayWithLimit(dstDate(day, minute: 30)),
            equals(dstDate(day, days: 1)),
          );
        });

        test('previousWorkingDay moves to the previous calendar day', () {
          expect(
            allDays.previousWorkingDay(dstDate(day, days: 1, minute: 30)),
            equals(dstDate(day)),
          );
          expect(
            allDays.previousWorkingDay(dstDate(day, hour: 23)),
            equals(dstDate(day, days: -1)),
          );
          expect(
            allDays.previousWorkingDayWithLimit(
              dstDate(day, days: 1, minute: 30),
            ),
            equals(dstDate(day)),
          );
        });

        test('next and previous working day skip a holiday', () {
          final calendar = allDays.copyWith(holidays: {dstDate(day)});

          expect(
            calendar.nextWorkingDay(dstDate(day, days: -1, hour: 12)),
            equals(dstDate(day, days: 1)),
          );
          expect(
            calendar.previousWorkingDay(dstDate(day, days: 1, hour: 12)),
            equals(dstDate(day, days: -1)),
          );
        });

        test('isWorkingPeriod checks every calendar day', () {
          final start = dstDate(day, days: -1);
          final end = dstDate(day, days: 1);

          expect(allDays.isWorkingPeriod(start: start, end: end), isTrue);
          for (var days = -1; days <= 1; days++) {
            final calendar =
                allDays.copyWith(holidays: {dstDate(day, days: days)});

            expect(
              calendar.isWorkingPeriod(start: start, end: end),
              isFalse,
              reason: 'holiday on ${dstDate(day, days: days)}',
            );
          }
        });
      });

      group('DartDateRange.dates', () {
        test('returns one date per calendar day at midnight', () {
          final range = DartDateRange(
            start: dstDate(day, days: -1),
            end: dstDate(day, days: 2),
          );

          expect(
            range.dates.toList(),
            equals([
              for (var days = -1; days <= 2; days++) dstDate(day, days: days),
            ]),
          );
        });

        test('keeps the time of start', () {
          final range = DartDateRange(
            start: dstDate(day, days: -1, hour: 10),
            end: dstDate(day, days: 1, hour: 10),
          );

          expect(
            range.dates.toList(),
            equals([
              for (var days = -1; days <= 1; days++)
                dstDate(day, days: days, hour: 10),
            ]),
          );
        });
      });

      group('ClockTimeRange', () {
        final nightShift = ClockTimeRange(
          start: ClockTime(22),
          end: ClockTime(6),
        );

        test('effectiveRange of a night shift ends at the end clock time', () {
          for (final days in [-1, 0]) {
            final range = nightShift.effectiveRange(dstDate(day, days: days));

            expect(range.start, equals(dstDate(day, days: days, hour: 22)));
            expect(range.end, equals(dstDate(day, days: days + 1, hour: 6)));
          }
        });

        test('includes a night shift across the change', () {
          expect(nightShift.includes(dstDate(day, hour: 5)), isTrue);
          expect(nightShift.includes(dstDate(day, hour: 7)), isFalse);
          expect(
            nightShift.includes(dstDate(day, days: -1, hour: 23)),
            isTrue,
          );
          expect(nightShift.includes(dstDate(day, hour: 21)), isFalse);
          expect(nightShift.includes(dstDate(day, hour: 23)), isTrue);
        });
      });

      group('ActivityScheduler', () {
        List<ClockTimeRange> workingHours(DateTime _) => [
              ClockTimeRange(start: ClockTime(9), end: ClockTime(17)),
            ];

        test('findAvailableSlots returns each calendar day once', () {
          final slots = ActivityScheduler.findAvailableSlots(
            period: DartDateRange(
              start: dstDate(day, days: -1),
              end: dstDate(day, days: 2),
            ),
            slotDuration: const Duration(hours: 4),
            slotInterval: const Duration(hours: 4),
            busySlots: [],
            workingHours: workingHours,
          );

          expect(
            slots,
            equals([
              for (var days = -1; days <= 1; days++) ...[
                dstDate(day, days: days, hour: 9),
                dstDate(day, days: days, hour: 13),
              ],
            ]),
          );
        });

        test('findNextSlot moves past a non-working day', () {
          final calendar = _CountingCalendar(
            allDays.copyWith(holidays: {dstDate(day)}),
          );

          final slot = ActivityScheduler.findNextSlot(
            from: dstDate(day, minute: 30),
            slotDuration: const Duration(hours: 1),
            slotInterval: const Duration(hours: 1),
            busySlots: [],
            workingHours: workingHours,
            workCalendar: calendar,
          );

          expect(slot, equals(dstDate(day, days: 1, hour: 9)));
        });
      });
    });
  }
}

/// [WorkCalendar] that fails when it is asked too many times,
/// so a search that does not move forward fails instead of never ending.
// ignore: must_be_immutable, test double that counts the calls
class _CountingCalendar implements WorkCalendar {
  _CountingCalendar(this._calendar);

  final WorkCalendar _calendar;
  var _calls = 0;

  @override
  bool isWorkingDay(DateTime date) {
    if (++_calls > 1000) {
      throw StateError('the search does not move forward, stuck on $date');
    }
    return _calendar.isWorkingDay(date);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
