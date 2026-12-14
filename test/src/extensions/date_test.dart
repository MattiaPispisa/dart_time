import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';
import 'package:test/test.dart';

import '../daylight_saving_days.dart';

void main() {
  group('DateTimeHelper', () {
    final testDate = DateTimeHelper.named(
      year: 2023,
      month: 6,
      day: 15,
      hour: 14,
      minute: 30,
      second: 45,
      millisecond: 123,
      microsecond: 456,
    );

    group('named', () {
      group('local dates', () {
        test('should create DateTime with all parameters', () {
          final date = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 123,
            microsecond: 456,
          );

          expect(date.year, equals(2023));
          expect(date.month, equals(6));
          expect(date.day, equals(15));
          expect(date.hour, equals(14));
          expect(date.minute, equals(30));
          expect(date.second, equals(45));
          expect(date.millisecond, equals(123));
          expect(date.microsecond, equals(456));
        });
        test('should create DateTime with only year', () {
          final date = DateTimeHelper.named(year: 2023);

          expect(date.year, equals(2023));
          expect(date.month, equals(1));
          expect(date.day, equals(1));
          expect(date.hour, equals(0));
          expect(date.minute, equals(0));
          expect(date.second, equals(0));
          expect(date.millisecond, equals(0));
          expect(date.microsecond, equals(0));
        });
      });
      group('UTC and local dates', () {
        test('should create a local date', () {
          final date = DateTimeHelper.named(year: 2024, month: 6, day: 15);

          expect(date.isUtc, isFalse);
          expect(date, equals(DateTime(2024, 6, 15)));
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should create the start of ${dstName(day)}', () {
            final (year, month, dayOfMonth) = day;

            expect(
              DateTimeHelper.named(year: year, month: month, day: dayOfMonth),
              equals(dstDate(day)),
            );
          });
        }
      });
    });

    group('copyWith', () {
      group('local dates', () {
        test('should copy with new values', () {
          final copied = testDate.copyWith(year: 2024, month: 7);

          expect(copied.year, equals(2024));
          expect(copied.month, equals(7));
          expect(copied.day, equals(15));
          expect(copied.hour, equals(14));
          expect(copied.minute, equals(30));
          expect(copied.second, equals(45));
          expect(copied.millisecond, equals(123));
          expect(copied.microsecond, equals(456));
        });
        test('should copy with no changes', () {
          final copied = testDate.copyWith();

          expect(copied, equals(testDate));
        });
      });
      group('UTC and local dates', () {
        test('should keep UTC dates in UTC', () {
          final utc = DateTime.utc(2026, 12, 10, 23, 30);

          expect(
            utc.copyWith(day: 11),
            equals(DateTime.utc(2026, 12, 11, 23, 30)),
          );
          expect(utc.startOfDay, equals(DateTime.utc(2026, 12, 10)));
          expect(
            utc.endOfMonth,
            equals(DateTime.utc(2026, 12, 31, 23, 59, 59, 999, 999)),
          );
          expect(utc.addMonths(1), equals(DateTime.utc(2027, 1, 10, 23, 30)));
          expect(
            utc.copyTime(ClockTime(1)),
            equals(DateTime.utc(2026, 12, 10, 1)),
          );
          expect(
            utc.addDays(1, wallClock: true),
            equals(DateTime.utc(2026, 12, 11, 23, 30)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should keep the time of day across ${dstName(day)}', () {
            final date = dstDate(day, days: -1, hour: 12);
            final (_, _, dayOfMonth) = day;

            expect(
              date.copyWith(day: dayOfMonth),
              equals(dstDate(day, hour: 12)),
            );
          });
        }
      });
    });

    group('copyTime', () {
      group('local dates', () {
        test('should copy ClockTime to DateTime', () {
          final time = ClockTime(
            10,
            minute: 20,
            second: 30,
            millisecond: 100,
            microsecond: 200,
          );
          final copied = testDate.copyTime(time);

          expect(copied.year, equals(2023));
          expect(copied.month, equals(6));
          expect(copied.day, equals(15));
          expect(copied.hour, equals(10));
          expect(copied.minute, equals(20));
          expect(copied.second, equals(30));
          expect(copied.millisecond, equals(100));
          expect(copied.microsecond, equals(200));
        });
      });
      group('UTC and local dates', () {
        test('should keep the time zone of the date', () {
          final time = ClockTime(9, minute: 30);

          expect(
            DateTime.utc(2023, 6, 15, 14).copyTime(time),
            equals(DateTime.utc(2023, 6, 15, 9, 30)),
          );
          expect(
            DateTime(2023, 6, 15, 14).copyTime(time),
            equals(DateTime(2023, 6, 15, 9, 30)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should set the clock time on ${dstName(day)}', () {
            for (final hour in [0, 12, 23]) {
              expect(
                dstDate(day, hour: 6).copyTime(ClockTime(hour)),
                equals(dstDate(day, hour: hour)),
                reason: '$hour',
              );
            }
          });
        }
      });
    });

    group('start of period', () {
      group('local dates', () {
        test('startOfYear should work correctly', () {
          final result = testDate.startOfYear;

          expect(result.year, equals(2023));
          expect(result.month, equals(1));
          expect(result.day, equals(1));
          expect(result.hour, equals(0));
          expect(result.minute, equals(0));
          expect(result.second, equals(0));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
        test('startOfMonth should work correctly', () {
          final result = testDate.startOfMonth;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(1));
          expect(result.hour, equals(0));
          expect(result.minute, equals(0));
          expect(result.second, equals(0));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
        test('startOfDay should work correctly', () {
          final result = testDate.startOfDay;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(0));
          expect(result.minute, equals(0));
          expect(result.second, equals(0));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
        test('startOfHour should work correctly', () {
          final result = testDate.startOfHour;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(0));
          expect(result.second, equals(0));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
        test('startOfMinute should work correctly', () {
          final result = testDate.startOfMinute;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(0));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
        test('startOfSecond should work correctly', () {
          final result = testDate.startOfSecond;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(45));
          expect(result.millisecond, equals(0));
          expect(result.microsecond, equals(0));
        });
      });
      group('UTC and local dates', () {
        test('should keep a UTC date in UTC', () {
          final date = DateTime.utc(2023, 6, 15, 14, 30, 45, 123, 456);

          expect(date.startOfYear, equals(DateTime.utc(2023)));
          expect(date.startOfMonth, equals(DateTime.utc(2023, 6)));
          expect(date.startOfDay, equals(DateTime.utc(2023, 6, 15)));
          expect(date.startOfHour, equals(DateTime.utc(2023, 6, 15, 14)));
          expect(date.startOfMinute, equals(DateTime.utc(2023, 6, 15, 14, 30)));
          expect(
            date.startOfSecond,
            equals(DateTime.utc(2023, 6, 15, 14, 30, 45)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should start the periods of ${dstName(day)}', () {
            final (year, month, _) = day;
            final date = dstDate(day, hour: 12, minute: 30);

            expect(date.startOfYear, equals(DateTime(year)));
            expect(date.startOfMonth, equals(DateTime(year, month)));
            expect(date.startOfDay, equals(dstDate(day)));
            expect(date.startOfHour, equals(dstDate(day, hour: 12)));
            expect(date.startOfMinute, equals(date));
            expect(date.startOfSecond, equals(date));
          });
        }
      });
    });

    group('end of period', () {
      group('local dates', () {
        test('endOfYear should work correctly', () {
          final result = testDate.endOfYear;

          expect(result.year, equals(2023));
          expect(result.month, equals(12));
          expect(result.day, equals(31));
          expect(result.hour, equals(23));
          expect(result.minute, equals(59));
          expect(result.second, equals(59));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
        test('endOfMonth should work correctly', () {
          final result = testDate.endOfMonth;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(30)); // June has 30 days, not 31
          expect(result.hour, equals(23));
          expect(result.minute, equals(59));
          expect(result.second, equals(59));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
        test('endOfMonth should handle different months correctly', () {
          // January - 31 days
          expect(DateTime(2023, 1, 15).endOfMonth.day, equals(31));

          // February non-leap year - 28 days
          expect(DateTime(2023, 2, 15).endOfMonth.day, equals(28));
          expect(DateTime(2023, 2, 15).endOfMonth.millisecond, equals(999));
          expect(DateTime(2023, 2, 15).endOfMonth.microsecond, equals(999));

          // February leap year - 29 days
          expect(DateTime(2020, 2, 15).endOfMonth.day, equals(29));

          // April - 30 days
          expect(DateTime(2023, 4, 15).endOfMonth.day, equals(30));

          // December - 31 days
          expect(DateTime(2023, 12, 15).endOfMonth.day, equals(31));
        });
        test('endOfDay should work correctly', () {
          final result = testDate.endOfDay;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(23));
          expect(result.minute, equals(59));
          expect(result.second, equals(59));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
        test('endOfHour should work correctly', () {
          final result = testDate.endOfHour;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(59));
          expect(result.second, equals(59));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
        test('endOfMinute should work correctly', () {
          final result = testDate.endOfMinute;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(59));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
        test('endOfSecond should work correctly', () {
          final result = testDate.endOfSecond;

          expect(result.year, equals(2023));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(45));
          expect(result.millisecond, equals(999));
          expect(result.microsecond, equals(999));
        });
      });
      group('UTC and local dates', () {
        test('should keep a UTC date in UTC', () {
          final date = DateTime.utc(2023, 6, 15, 14, 30, 45);

          expect(
            date.endOfYear,
            equals(DateTime.utc(2023, 12, 31, 23, 59, 59, 999, 999)),
          );
          expect(
            date.endOfMonth,
            equals(DateTime.utc(2023, 6, 30, 23, 59, 59, 999, 999)),
          );
          expect(
            date.endOfDay,
            equals(DateTime.utc(2023, 6, 15, 23, 59, 59, 999, 999)),
          );
          expect(
            date.endOfHour,
            equals(DateTime.utc(2023, 6, 15, 14, 59, 59, 999, 999)),
          );
          expect(
            date.endOfMinute,
            equals(DateTime.utc(2023, 6, 15, 14, 30, 59, 999, 999)),
          );
          expect(
            date.endOfSecond,
            equals(DateTime.utc(2023, 6, 15, 14, 30, 45, 999, 999)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should end the day just before the next one on ${dstName(day)}',
              () {
            final endOfDay = dstDate(day, hour: 12).endOfDay;

            expect(endOfDay, equals(dstDate(day, days: 1).subtract(_micro)));
            expect(endOfDay.isSameDay(dstDate(day)), isTrue);
          });

          test('should end the month of ${dstName(day)} on its last day', () {
            final endOfMonth = dstDate(day).endOfMonth;
            final (year, month, _) = day;

            expect(endOfMonth.month, equals(month));
            expect(
              endOfMonth.day,
              equals(DateTime.utc(year, month + 1, 0).day),
            );
            expect(endOfMonth.hour, equals(23));
          });
        }
      });
    });

    group('nextDay and previousDay', () {
      group('local dates', () {
        test('nextDay should work correctly', () {
          final result = testDate.nextDay;

          expect(result.day, equals(16));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(45));
          expect(result.millisecond, equals(123));
          expect(result.microsecond, equals(456));
        });
        test('previousDay should work correctly', () {
          final result = testDate.previousDay;

          expect(result.day, equals(14));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
          expect(result.second, equals(45));
          expect(result.millisecond, equals(123));
          expect(result.microsecond, equals(456));
        });
        test('nextDay and previousDay cross months and years', () {
          expect(DateTime(2024, 1, 31, 10).nextDay, DateTime(2024, 2, 1, 10));
          expect(DateTime(2024, 2, 28, 10).nextDay, DateTime(2024, 2, 29, 10));
          expect(DateTime(2024, 12, 31, 10).nextDay, DateTime(2025, 1, 1, 10));
          expect(
            DateTime(2024, 3, 1, 10).previousDay,
            DateTime(2024, 2, 29, 10),
          );
          expect(
            DateTime(2025, 1, 1, 10).previousDay,
            DateTime(2024, 12, 31, 10),
          );
        });
      });
      group('UTC and local dates', () {
        test('nextDay and previousDay keep a UTC date in UTC', () {
          expect(
            DateTime.utc(2024, 3, 30, 12).nextDay,
            equals(DateTime.utc(2024, 3, 31, 12)),
          );
          expect(
            DateTime.utc(2024, 4, 1, 12).previousDay,
            equals(DateTime.utc(2024, 3, 31, 12)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should keep the time of day across ${dstName(day)}', () {
            for (final hour in [0, 12, 23]) {
              for (final days in [-1, 0, 1]) {
                final date = dstDate(day, days: days, hour: hour);

                expect(
                  date.nextDay,
                  equals(_sameTimeOn(date, 1)),
                  reason: '$date',
                );
                expect(
                  date.previousDay,
                  equals(_sameTimeOn(date, -1)),
                  reason: '$date',
                );
              }
            }
          });
        }
      });
    });

    group('granular comparisons', () {
      group('local dates', () {
        test('isGranularSame should work correctly', () {
          final other = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 10,
            minute: 20,
            second: 30,
          );

          expect(testDate.isGranularSame(other, TimeGranularity.day), isTrue);
          expect(testDate.isGranularSame(other, TimeGranularity.hour), isFalse);
          expect(testDate.isGranularSame(testDate), isTrue);
        });
        test('isGranularSame should work correctly with second granularity',
            () {
          // testDate: 2023-06-15 14:30:45.123456
          final sameSecond = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 999, // Different milliseconds
            microsecond: 999, // Different microseconds
          );

          final differentSecond = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 44, // Different second
          );

          expect(
            testDate.isGranularSame(sameSecond, TimeGranularity.second),
            isTrue,
          );
          expect(
            testDate.isGranularSame(differentSecond, TimeGranularity.second),
            isFalse,
          );
        });
        test('isGranularSame should work with milliseconds granularity', () {
          // testDate: 2023-06-15 14:30:45.123456
          final sameMillisecond = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 123,
            microsecond: 999, // Different microseconds
          );

          final differentMillisecond = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 124, // Different millisecond
            microsecond: 456,
          );

          expect(
            testDate.isGranularSame(
              sameMillisecond,
              TimeGranularity.milliseconds,
            ),
            isTrue,
          );
          expect(
            testDate.isGranularSame(
              differentMillisecond,
              TimeGranularity.milliseconds,
            ),
            isFalse,
          );
        });
        test('isGranularSame should work with microseconds granularity', () {
          // testDate: 2023-06-15 14:30:45.123456
          final exactSame = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 123,
            microsecond: 456,
          );

          final differentMicrosecond = DateTimeHelper.named(
            year: 2023,
            month: 6,
            day: 15,
            hour: 14,
            minute: 30,
            second: 45,
            millisecond: 123,
            microsecond: 457, // Different microsecond
          );

          expect(testDate.isGranularSame(exactSame), isTrue);
          expect(testDate.isGranularSame(differentMicrosecond), isFalse);
        });
        test('isSameYear should work correctly', () {
          final sameYear = DateTime(2023, 12);
          final differentYear = DateTime(2024, 6, 15);

          expect(testDate.isSameYear(sameYear), isTrue);
          expect(testDate.isSameYear(differentYear), isFalse);
        });
        test('isSameMonth should work correctly', () {
          final sameMonth = DateTime(2023, 6);
          final differentMonth = DateTime(2023, 7, 15);

          expect(testDate.isSameMonth(sameMonth), isTrue);
          expect(testDate.isSameMonth(differentMonth), isFalse);
        });
        test('isSameDay should work correctly', () {
          final sameDay = DateTime(2023, 6, 15, 10);
          final differentDay = DateTime(2023, 6, 16);

          expect(testDate.isSameDay(sameDay), isTrue);
          expect(testDate.isSameDay(differentDay), isFalse);
        });
        test('isSameHour should work correctly', () {
          final sameHour = DateTime(2023, 6, 15, 14, 10);
          final differentHour = DateTime(2023, 6, 15, 15);

          expect(testDate.isSameHour(sameHour), isTrue);
          expect(testDate.isSameHour(differentHour), isFalse);
        });
        test('isSameMinute should work correctly', () {
          final sameMinute = DateTime(2023, 6, 15, 14, 30, 10);
          final differentMinute = DateTime(2023, 6, 15, 14, 31);

          expect(testDate.isSameMinute(sameMinute), isTrue);
          expect(testDate.isSameMinute(differentMinute), isFalse);
        });
        test('isSameOrAfter should work correctly', () {
          final earlier = DateTime(2023, 6, 14);
          final same = DateTime(2023, 6, 15, 14, 30, 45, 123, 456);
          final later = DateTime(2023, 6, 16);

          expect(testDate.isSameOrAfter(earlier), isTrue);
          expect(testDate.isSameOrAfter(same), isTrue);
          expect(testDate.isSameOrAfter(later), isFalse);

          // Test with second granularity
          final sameSecond = DateTime(
            2023,
            6,
            15,
            14,
            30,
            45,
            999,
          ); // Same second, different ms
          final earlierSecond =
              DateTime(2023, 6, 15, 14, 30, 44); // 1 second earlier
          expect(
            testDate.isSameOrAfter(sameSecond, TimeGranularity.second),
            isTrue,
          );
          expect(
            testDate.isSameOrAfter(earlierSecond, TimeGranularity.second),
            isTrue,
          );

          // Test with milliseconds granularity
          final sameMs = DateTime(
            2023,
            6,
            15,
            14,
            30,
            45,
            123,
            999,
          ); // Same ms, different μs
          final earlierMs =
              DateTime(2023, 6, 15, 14, 30, 45, 122); // 1ms earlier
          expect(
            testDate.isSameOrAfter(sameMs, TimeGranularity.milliseconds),
            isTrue,
          );
          expect(
            testDate.isSameOrAfter(earlierMs, TimeGranularity.milliseconds),
            isTrue,
          );
        });
        test('isSameOrBefore should work correctly', () {
          final earlier = DateTime(2023, 6, 14);
          final same = DateTime(2023, 6, 15, 14, 30, 45, 123, 456);
          final later = DateTime(2023, 6, 16);

          expect(testDate.isSameOrBefore(earlier), isFalse);
          expect(testDate.isSameOrBefore(same), isTrue);
          expect(testDate.isSameOrBefore(later), isTrue);

          // Test with second granularity
          final sameSecond = DateTime(
            2023,
            6,
            15,
            14,
            30,
            45,
            999,
          ); // Same second, different ms
          final laterSecond =
              DateTime(2023, 6, 15, 14, 30, 46); // 1 second later
          expect(
            testDate.isSameOrBefore(sameSecond, TimeGranularity.second),
            isTrue,
          );
          expect(
            testDate.isSameOrBefore(laterSecond, TimeGranularity.second),
            isTrue,
          );

          // Test with milliseconds granularity
          final sameMs = DateTime(
            2023,
            6,
            15,
            14,
            30,
            45,
            123,
            999,
          ); // Same ms, different μs
          final laterMs = DateTime(2023, 6, 15, 14, 30, 45, 124); // 1ms later
          expect(
            testDate.isSameOrBefore(sameMs, TimeGranularity.milliseconds),
            isTrue,
          );
          expect(
            testDate.isSameOrBefore(laterMs, TimeGranularity.milliseconds),
            isTrue,
          );
        });
        test('isGranularAfter should work correctly', () {
          final earlier = DateTime(2023, 6, 14);
          final later = DateTime(2023, 6, 16);
          final sameDay = DateTime(2023, 6, 15, 10, 20, 30);

          // Default granularity (microseconds)
          expect(testDate.isGranularAfter(earlier), isTrue);
          expect(testDate.isGranularAfter(later), isFalse);
          expect(testDate.isGranularAfter(sameDay), isTrue);

          // Day granularity
          expect(
            testDate.isGranularAfter(earlier, TimeGranularity.day),
            isTrue,
          );
          expect(testDate.isGranularAfter(later, TimeGranularity.day), isFalse);
          expect(
            testDate.isGranularAfter(sameDay, TimeGranularity.day),
            isFalse,
          );

          // Hour granularity
          expect(
            testDate.isGranularAfter(sameDay, TimeGranularity.hour),
            isTrue,
          );

          // Second granularity
          final earlierSecond =
              DateTime(2023, 6, 15, 14, 30, 44); // 1 second earlier
          final laterSecond =
              DateTime(2023, 6, 15, 14, 30, 46); // 1 second later
          expect(
            testDate.isGranularAfter(earlierSecond, TimeGranularity.second),
            isTrue,
          );
          expect(
            testDate.isGranularAfter(laterSecond, TimeGranularity.second),
            isFalse,
          );

          // Milliseconds granularity
          final earlierMs =
              DateTime(2023, 6, 15, 14, 30, 45, 122); // 1ms earlier
          final laterMs = DateTime(2023, 6, 15, 14, 30, 45, 124); // 1ms later
          expect(
            testDate.isGranularAfter(earlierMs, TimeGranularity.milliseconds),
            isTrue,
          );
          expect(
            testDate.isGranularAfter(laterMs, TimeGranularity.milliseconds),
            isFalse,
          );
        });
        test('isGranularBefore should work correctly', () {
          final earlier = DateTime(2023, 6, 14);
          final later = DateTime(2023, 6, 16);
          final sameDay = DateTime(2023, 6, 15, 16, 40, 50);

          // Default granularity (microseconds)
          expect(testDate.isGranularBefore(earlier), isFalse);
          expect(testDate.isGranularBefore(later), isTrue);
          expect(testDate.isGranularBefore(sameDay), isTrue);

          // Day granularity
          expect(
            testDate.isGranularBefore(earlier, TimeGranularity.day),
            isFalse,
          );
          expect(testDate.isGranularBefore(later, TimeGranularity.day), isTrue);
          expect(
            testDate.isGranularBefore(sameDay, TimeGranularity.day),
            isFalse,
          );

          // Hour granularity
          expect(
            testDate.isGranularBefore(sameDay, TimeGranularity.hour),
            isTrue,
          );

          // Second granularity
          final earlierSecond =
              DateTime(2023, 6, 15, 14, 30, 44); // 1 second earlier
          final laterSecond =
              DateTime(2023, 6, 15, 14, 30, 46); // 1 second later
          expect(
            testDate.isGranularBefore(earlierSecond, TimeGranularity.second),
            isFalse,
          );
          expect(
            testDate.isGranularBefore(laterSecond, TimeGranularity.second),
            isTrue,
          );

          // Milliseconds granularity
          final earlierMs =
              DateTime(2023, 6, 15, 14, 30, 45, 122); // 1ms earlier
          final laterMs = DateTime(2023, 6, 15, 14, 30, 45, 124); // 1ms later
          expect(
            testDate.isGranularBefore(earlierMs, TimeGranularity.milliseconds),
            isFalse,
          );
          expect(
            testDate.isGranularBefore(laterMs, TimeGranularity.milliseconds),
            isTrue,
          );
        });
      });
      group('UTC and local dates', () {
        // `local` is the same instant as `utc`, so every comparison below
        // holds in any time zone. With a non-UTC local zone, truncating each
        // date in its own zone would give two different instants.
        final utc = DateTime.utc(2024, 6, 15, 12);
        final local = utc.toLocal();

        test('isSameDay compares the dates in the same time zone', () {
          expect(utc.isSameDay(local), isTrue);
          expect(local.isSameDay(utc), isTrue);
          expect(
            utc.isSameDay(DateTime.utc(2024, 6, 16, 12).toLocal()),
            isFalse,
          );
        });
        test('isSameDay is true for the same instant near midnight', () {
          // 23:00 UTC is already the next day in zones east of UTC
          final lateUtc = DateTime.utc(2024, 6, 15, 23);

          expect(lateUtc.isSameDay(lateUtc.toLocal()), isTrue);
          expect(lateUtc.toLocal().isSameDay(lateUtc), isTrue);
        });
        test('isSameYear, isSameMonth, isSameHour and isSameMinute', () {
          expect(utc.isSameYear(local), isTrue);
          expect(utc.isSameMonth(local), isTrue);
          expect(utc.isSameHour(local), isTrue);
          expect(utc.isSameMinute(local), isTrue);
          expect(
            utc.isSameHour(DateTime.utc(2024, 6, 15, 13).toLocal()),
            isFalse,
          );
        });
        test('isGranularSame compares the dates in the same time zone', () {
          for (final granularity in TimeGranularity.values) {
            expect(utc.isGranularSame(local, granularity), isTrue);
            expect(local.isGranularSame(utc, granularity), isTrue);
          }
        });
        test('granular before/after compare the dates in the same time zone',
            () {
          final morning = DateTime.utc(2024, 6, 15, 1);
          final evening = DateTime.utc(2024, 6, 15, 22).toLocal();

          expect(
            morning.isGranularBefore(evening, TimeGranularity.day),
            isFalse,
          );
          expect(
            morning.isGranularAfter(evening, TimeGranularity.day),
            isFalse,
          );
          expect(morning.isSameOrBefore(evening, TimeGranularity.day), isTrue);
          expect(morning.isSameOrAfter(evening, TimeGranularity.day), isTrue);

          final nextDay = DateTime.utc(2024, 6, 16, 1).toLocal();

          expect(
            morning.isGranularBefore(nextDay, TimeGranularity.day),
            isTrue,
          );
          expect(morning.isSameOrBefore(nextDay, TimeGranularity.day), isTrue);
          expect(nextDay.isGranularAfter(morning, TimeGranularity.day), isTrue);
          expect(nextDay.isSameOrAfter(morning, TimeGranularity.day), isTrue);
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should compare the calendar day of ${dstName(day)}', () {
            final early = dstDate(day, minute: 30);
            final late = dstDate(day, hour: 23, minute: 30);
            final nextDay = dstDate(day, days: 1, minute: 30);

            expect(early.isSameDay(late), isTrue);
            expect(late.isSameDay(nextDay), isFalse);
            expect(late.isGranularBefore(nextDay, TimeGranularity.day), isTrue);
            expect(early.isGranularBefore(late, TimeGranularity.day), isFalse);
            expect(early.isSameOrAfter(late, TimeGranularity.day), isTrue);
            expect(nextDay.isGranularAfter(late, TimeGranularity.day), isTrue);
            expect(nextDay.isSameOrBefore(late, TimeGranularity.day), isFalse);
          });

          test('should compare the hours of ${dstName(day)}', () {
            final noon = dstDate(day, hour: 12);

            expect(noon.isSameHour(dstDate(day, hour: 12, minute: 59)), isTrue);
            expect(noon.isSameHour(dstDate(day, hour: 13)), isFalse);
            expect(noon.isSameMonth(dstDate(day)), isTrue);
            expect(noon.isSameYear(dstDate(day)), isTrue);
          });
        }
      });
    });

    group('weeks', () {
      group('local dates', () {
        test('isSameWeek should work correctly with default first day (Monday)',
            () {
          final monday = DateTime(2023, 6, 12); // Monday
          final friday = DateTime(2023, 6, 16); // Friday same week
          final nextMonday = DateTime(2023, 6, 19); // Monday next week

          expect(monday.isSameWeek(friday), isTrue);
          expect(monday.isSameWeek(nextMonday), isFalse);
        });
        test('isSameWeek should work correctly with custom first day', () {
          final sunday = DateTime(2023, 6, 11); // Sunday
          final monday = DateTime(2023, 6, 12); // Monday

          // With Sunday as first day of week
          expect(sunday.isSameWeek(monday, DateTime.sunday), isTrue);
          // With Monday as first day of week (default)
          expect(sunday.isSameWeek(monday), isFalse);
        });
        test('weekOfYear should return correct week number', () {
          // Test specific ISO 8601 week numbers for 2023

          // Sunday, should be week 52 of 2022
          final jan1_2023 = DateTimeHelper.named(year: 2023, month: 1, day: 1);

          // Monday, should be week 1 of 2023
          final jan2_2023 = DateTime(2023, 1, 2);

          // Sunday, should be week 2 of 2023
          final jan15_2023 = DateTime(2023, 1, 15);

          // Thursday, should be around week 24
          final jun15_2023 = DateTime(2023, 6, 15);

          // Sunday, should be week 52 of 2023
          final dec31_2023 = DateTime(2023, 12, 31);

          // Jan 1, 2023 is a Sunday, in the last week of the previous year
          expect(jan1_2023.isoWeekOfYear, equals(52));

          // Jan 2, 2023 is a Monday and starts week 1 of 2023
          expect(jan2_2023.isoWeekOfYear, equals(1));

          // Jan 15, 2023 should be week 2
          expect(jan15_2023.isoWeekOfYear, equals(2));

          // June 15, 2023 should be around week 24
          expect(jun15_2023.isoWeekOfYear, equals(24));

          // Dec 31, 2023 should be week 52
          expect(dec31_2023.isoWeekOfYear, equals(52));

          // Test with leap year boundary

          // Wednesday, should be week 1
          final jan1_2020 = DateTimeHelper.named(year: 2020, month: 1, day: 1);
          expect(jan1_2020.isoWeekOfYear, equals(1));
        });
        test('isoWeekOfYear should not depend on the time of day', () {
          // Monday of ISO week 25, during daylight saving time in many zones
          expect(DateTime(2026, 6, 15).isoWeekOfYear, equals(25));
          expect(DateTime(2026, 6, 15, 0, 30).isoWeekOfYear, equals(25));
          expect(DateTime(2026, 6, 15, 12).isoWeekOfYear, equals(25));

          // Sunday before ISO week 1, last day of week 53 of 2026
          expect(DateTime(2027, 1, 3).isoWeekOfYear, equals(53));
          expect(DateTime(2027, 1, 3, 12).isoWeekOfYear, equals(53));
          expect(DateTime.utc(2027, 1, 3, 12).isoWeekOfYear, equals(53));
        });
      });
      group('UTC and local dates', () {
        test('isSameWeek compares the dates in the same time zone', () {
          final monday = DateTime.utc(2024, 6, 10, 12);
          final friday = DateTime.utc(2024, 6, 14, 12);
          final nextMonday = DateTime.utc(2024, 6, 17, 12);

          expect(monday.isSameWeek(friday.toLocal()), isTrue);
          expect(monday.toLocal().isSameWeek(friday), isTrue);
          expect(monday.isSameWeek(nextMonday.toLocal()), isFalse);
        });

        test('isoWeekOfYear uses the calendar date of a UTC date', () {
          expect(DateTime.utc(2024, 12, 30).isoWeekOfYear, equals(1));
          expect(DateTime.utc(2024, 6, 15, 23).isoWeekOfYear, equals(24));
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('isSameWeek compares calendar days around ${dstName(day)}', () {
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

          test('isoWeekOfYear does not depend on the time on ${dstName(day)}',
              () {
            final (year, month, dayOfMonth) = day;
            final expected =
                DateTime.utc(year, month, dayOfMonth).isoWeekOfYear;

            for (final hour in [0, 12, 23]) {
              expect(dstDate(day, hour: hour).isoWeekOfYear, equals(expected));
            }
          });
        }
      });
    });

    group('startOfWeek and endOfWeek', () {
      group('local dates', () {
        test('use Monday as the default first day', () {
          // Thursday
          final date = DateTime(2023, 6, 15, 14, 30, 15, 500, 250);

          expect(date.startOfWeek(), equals(DateTime(2023, 6, 12)));
          expect(
            date.endOfWeek(),
            equals(DateTime(2023, 6, 18, 23, 59, 59, 999, 999)),
          );
        });

        test('use Sunday as the first day', () {
          // Thursday
          final date = DateTime(2023, 6, 15, 14, 30);

          expect(
            date.startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 6, 11)),
          );
          expect(
            date.endOfWeek(DateTime.sunday),
            equals(DateTime(2023, 6, 17, 23, 59, 59, 999, 999)),
          );
        });

        test('return the same day when it is already the first day', () {
          final monday = DateTime(2023, 6, 12, 8);
          final sunday = DateTime(2023, 6, 11, 8);
          final saturday = DateTime(2023, 6, 17, 8);

          expect(monday.startOfWeek(), equals(DateTime(2023, 6, 12)));
          expect(
            sunday.startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 6, 11)),
          );
          expect(
            saturday.startOfWeek(DateTime.saturday),
            equals(DateTime(2023, 6, 17)),
          );
          expect(
            saturday.endOfWeek(DateTime.saturday),
            equals(DateTime(2023, 6, 23, 23, 59, 59, 999, 999)),
          );
        });

        test('return the last day when it is already the last day', () {
          final sunday = DateTime(2023, 6, 18, 23, 59, 59, 999, 999);

          expect(sunday.endOfWeek(), equals(sunday));
          expect(sunday.startOfWeek(), equals(DateTime(2023, 6, 12)));
        });

        test('cross a month boundary', () {
          // Thursday, the week starts in May
          final date = DateTime(2023, 6, 1, 10);

          expect(date.startOfWeek(), equals(DateTime(2023, 5, 29)));
          expect(
            date.endOfWeek(),
            equals(DateTime(2023, 6, 4, 23, 59, 59, 999, 999)),
          );
        });

        test('cross a year boundary', () {
          // Tuesday, the week ends in 2025
          final date = DateTime(2024, 12, 31, 10);

          expect(date.startOfWeek(), equals(DateTime(2024, 12, 30)));
          expect(
            date.endOfWeek(),
            equals(DateTime(2025, 1, 5, 23, 59, 59, 999, 999)),
          );

          // Wednesday, the week starts in 2024
          final newYear = DateTime(2025, 1, 1, 10);
          expect(
            newYear.startOfWeek(DateTime.sunday),
            equals(DateTime(2024, 12, 29)),
          );
          expect(
            newYear.endOfWeek(DateTime.sunday),
            equals(DateTime(2025, 1, 4, 23, 59, 59, 999, 999)),
          );
        });

        test('work with every first day of the week', () {
          // Thursday
          final date = DateTime(2023, 6, 15, 14, 30);

          for (var firstDay = 1; firstDay <= 7; firstDay++) {
            final start = date.startOfWeek(firstDay);
            final end = date.endOfWeek(firstDay);

            expect(start.weekday, equals(firstDay));
            expect(start.isSameOrBefore(date), isTrue);
            expect(end.isAfter(date), isTrue);
            expect(end.weekday, equals((firstDay + 5) % 7 + 1));
            expect(
              end.difference(start),
              equals(
                const Duration(days: 7) - const Duration(microseconds: 1),
              ),
            );
          }
        });
      });

      group('UTC and local dates', () {
        test('keep a UTC date in UTC', () {
          // Thursday
          final date = DateTime.utc(2023, 6, 15, 23, 30);

          final start = date.startOfWeek();
          final end = date.endOfWeek();

          expect(start.isUtc, isTrue);
          expect(end.isUtc, isTrue);
          expect(start, equals(DateTime.utc(2023, 6, 12)));
          expect(end, equals(DateTime.utc(2023, 6, 18, 23, 59, 59, 999, 999)));
          expect(
            date.startOfWeek(DateTime.sunday),
            equals(DateTime.utc(2023, 6, 11)),
          );
          expect(
            date.endOfWeek(DateTime.sunday),
            equals(DateTime.utc(2023, 6, 17, 23, 59, 59, 999, 999)),
          );
        });

        test('use the calendar date of the UTC date', () {
          // Sunday 23:30 UTC is Monday 01:30 in Europe/Rome
          final date = DateTime.utc(2023, 6, 18, 23, 30);

          expect(date.startOfWeek(), equals(DateTime.utc(2023, 6, 12)));
          expect(
            date.endOfWeek(),
            equals(DateTime.utc(2023, 6, 18, 23, 59, 59, 999, 999)),
          );
        });
      });

      group('daylight saving changes', () {
        test('the week of 2023-03-26 (23 hours) in Europe/Rome', () {
          // Sunday, clocks go forward at 02:00
          final dstDay = DateTime(2023, 3, 26, 12);
          final monday = DateTime(2023, 3, 20, 12);

          for (final date in [dstDay, monday]) {
            expect(date.startOfWeek(), equals(DateTime(2023, 3, 20)));
            expect(
              date.endOfWeek(),
              equals(DateTime(2023, 3, 26, 23, 59, 59, 999, 999)),
            );
          }

          expect(
            dstDay.startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 3, 26)),
          );
          expect(
            dstDay.endOfWeek(DateTime.sunday),
            equals(DateTime(2023, 4, 1, 23, 59, 59, 999, 999)),
          );
          expect(
            DateTime(2023, 3, 30, 12).startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 3, 26)),
          );
        });

        test('the week of 2023-10-29 (25 hours) in Europe/Rome', () {
          // Sunday, clocks go back at 03:00
          final dstDay = DateTime(2023, 10, 29, 12);
          final monday = DateTime(2023, 10, 23, 12);

          for (final date in [dstDay, monday]) {
            expect(date.startOfWeek(), equals(DateTime(2023, 10, 23)));
            expect(
              date.endOfWeek(),
              equals(DateTime(2023, 10, 29, 23, 59, 59, 999, 999)),
            );
          }

          expect(
            dstDay.startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 10, 29)),
          );
          expect(
            dstDay.endOfWeek(DateTime.sunday),
            equals(DateTime(2023, 11, 4, 23, 59, 59, 999, 999)),
          );
          expect(
            DateTime(2023, 11, 2, 12).startOfWeek(DateTime.sunday),
            equals(DateTime(2023, 10, 29)),
          );
        });

        for (final day in kDaylightSavingDays) {
          test('start and end on calendar days around ${dstName(day)}', () {
            for (var days = -3; days <= 3; days++) {
              final date = dstDate(day, days: days, hour: 12);
              final start = date.startOfWeek();
              final end = date.endOfWeek();

              expect(start.weekday, equals(DateTime.monday), reason: '$date');
              expect(end.weekday, equals(DateTime.sunday), reason: '$date');
              expect(end.hour, equals(23), reason: '$date');
              expect(date.isSameWeek(start), isTrue, reason: '$date');
              expect(date.isSameWeek(end), isTrue, reason: '$date');
            }
          });
        }
      });

      group('invalid input', () {
        test('throw an ArgumentError for a first day out of 1..7', () {
          final date = DateTime(2023, 6, 15);

          for (final firstDay in [0, 8, -1]) {
            expect(
              () => date.startOfWeek(firstDay),
              throwsA(isA<ArgumentError>()),
              reason: 'first day $firstDay',
            );
            expect(
              () => date.endOfWeek(firstDay),
              throwsA(isA<ArgumentError>()),
              reason: 'first day $firstDay',
            );
          }
        });

        test('isSameWeek still accepts 0 and 8', () {
          final sunday = DateTime(2023, 6, 11);
          final monday = DateTime(2023, 6, 12);

          // 0 acts as Sunday, 8 as Monday
          expect(sunday.isSameWeek(monday, 0), isTrue);
          expect(sunday.isSameWeek(monday, 8), isFalse);
        });
      });
    });

    group('roundTo', () {
      const quarter = Duration(minutes: 15);

      test('rounds 10:52 to a 15 minute grid in every mode', () {
        final date = DateTime(2023, 6, 15, 10, 52);

        expect(
          date.roundTo(quarter, mode: TimeRoundingMode.floor),
          equals(DateTime(2023, 6, 15, 10, 45)),
        );
        expect(
          date.roundTo(quarter, mode: TimeRoundingMode.ceil),
          equals(DateTime(2023, 6, 15, 11)),
        );
        expect(date.roundTo(quarter), equals(DateTime(2023, 6, 15, 10, 45)));
      });

      test('uses nearest by default', () {
        expect(
          DateTime(2023, 6, 15, 10, 52).roundTo(quarter),
          equals(DateTime(2023, 6, 15, 10, 45)),
        );
        expect(
          DateTime(2023, 6, 15, 10, 53).roundTo(quarter),
          equals(DateTime(2023, 6, 15, 11)),
        );
      });

      test('rounds a tie up in nearest mode', () {
        expect(
          DateTime(2023, 6, 15, 10, 52, 30).roundTo(quarter),
          equals(DateTime(2023, 6, 15, 11)),
        );
      });

      test('keeps a value already on the grid in every mode', () {
        final date = DateTime(2023, 6, 15, 10, 45);

        for (final mode in TimeRoundingMode.values) {
          expect(date.roundTo(quarter, mode: mode), equals(date));
        }
      });

      test('moves a ceil past 24:00 to the next day', () {
        expect(
          DateTime(2023, 6, 15, 23, 50).roundTo(
            quarter,
            mode: TimeRoundingMode.ceil,
          ),
          equals(DateTime(2023, 6, 16)),
        );
        expect(
          DateTime(2023, 12, 31, 23, 50).roundTo(
            quarter,
            mode: TimeRoundingMode.ceil,
          ),
          equals(DateTime(2024)),
        );
      });

      test('rounds to a step of 1 second', () {
        final date = DateTime(2023, 6, 15, 10, 52, 30, 500, 250);
        const step = Duration(seconds: 1);

        expect(
          date.roundTo(step, mode: TimeRoundingMode.floor),
          equals(DateTime(2023, 6, 15, 10, 52, 30)),
        );
        expect(
          date.roundTo(step, mode: TimeRoundingMode.ceil),
          equals(DateTime(2023, 6, 15, 10, 52, 31)),
        );
        expect(
          date.roundTo(step),
          equals(DateTime(2023, 6, 15, 10, 52, 31)),
        );
      });

      test('rounds to a step of 1 hour', () {
        final date = DateTime(2023, 6, 15, 10, 29, 59, 999, 999);
        const step = Duration(hours: 1);

        expect(
          date.roundTo(step, mode: TimeRoundingMode.floor),
          equals(DateTime(2023, 6, 15, 10)),
        );
        expect(
          date.roundTo(step, mode: TimeRoundingMode.ceil),
          equals(DateTime(2023, 6, 15, 11)),
        );
        expect(date.roundTo(step), equals(DateTime(2023, 6, 15, 10)));
      });

      test('rounds to a step of 1 day', () {
        const step = Duration(days: 1);
        final morning = DateTime(2023, 6, 15, 10, 52);
        final evening = DateTime(2023, 6, 15, 12);

        expect(
          morning.roundTo(step, mode: TimeRoundingMode.floor),
          equals(DateTime(2023, 6, 15)),
        );
        expect(
          morning.roundTo(step, mode: TimeRoundingMode.ceil),
          equals(DateTime(2023, 6, 16)),
        );
        expect(morning.roundTo(step), equals(DateTime(2023, 6, 15)));
        expect(evening.roundTo(step), equals(DateTime(2023, 6, 16)));
      });

      test('keeps a UTC date in UTC', () {
        final date = DateTime.utc(2023, 6, 15, 23, 52);

        final floor = date.roundTo(quarter, mode: TimeRoundingMode.floor);
        final ceil = date.roundTo(quarter, mode: TimeRoundingMode.ceil);

        expect(floor.isUtc, isTrue);
        expect(floor, equals(DateTime.utc(2023, 6, 15, 23, 45)));
        expect(ceil.isUtc, isTrue);
        expect(ceil, equals(DateTime.utc(2023, 6, 16)));
      });

      test('uses the wall clock grid when clocks go forward', () {
        // 2023-03-26 in Europe/Rome: 02:00 -> 03:00, a 23 hour day
        expect(
          DateTime(2023, 3, 26, 4, 7).roundTo(
            const Duration(hours: 2),
            mode: TimeRoundingMode.floor,
          ),
          equals(DateTime(2023, 3, 26, 4)),
        );
      });

      test('uses the wall clock grid when clocks go back', () {
        // 2023-10-29 in Europe/Rome: 03:00 -> 02:00, a 25 hour day
        expect(
          DateTime(2023, 10, 29, 4, 7).roundTo(
            const Duration(hours: 2),
            mode: TimeRoundingMode.floor,
          ),
          equals(DateTime(2023, 10, 29, 4)),
        );
      });

      test('keeps the wall clock fields in the repeated hour', () {
        // 2023-10-29 in Europe/Rome: 02:00-03:00 happens twice
        final result = DateTime(2023, 10, 29, 2, 30).roundTo(
          const Duration(hours: 1),
          mode: TimeRoundingMode.floor,
        );

        expect(result.day, equals(29));
        expect(result.hour, equals(2));
        expect(result.minute, equals(0));
      });

      test('throws an ArgumentError for an invalid step', () {
        final date = DateTime(2023, 6, 15, 10, 52);

        for (final step in [
          Duration.zero,
          const Duration(minutes: -15),
          const Duration(minutes: 7),
          const Duration(hours: 25),
        ]) {
          expect(() => date.roundTo(step), throwsArgumentError);
        }
      });
    });

    group('isLeapYear', () {
      group('local dates', () {
        test('isLeapYear should work correctly', () {
          expect(DateTime(2020).isLeapYear, isTrue); // Divisible by 4
          expect(DateTime(2021).isLeapYear, isFalse); // Not divisible by 4
          expect(
            DateTime(1900).isLeapYear,
            isFalse,
          ); // Divisible by 100, not 400
          expect(DateTime(2000).isLeapYear, isTrue); // Divisible by 400
          expect(DateTime(2004).isLeapYear, isTrue); // Divisible by 4
        });
      });
      group('UTC and local dates', () {
        test('should use the year of a UTC date', () {
          expect(DateTime.utc(2024).isLeapYear, isTrue);
          expect(DateTime.utc(2023, 12, 31, 23).isLeapYear, isFalse);
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should use the year of ${dstName(day)}', () {
            final (year, _, _) = day;

            expect(dstDate(day).isLeapYear, equals(year == 2024));
          });
        }
      });
    });

    group('quarters', () {
      group('local dates', () {
        test('quarter should return correct quarter', () {
          expect(DateTime(2023, 1, 15).quarter, equals(1));
          expect(DateTime(2023, 3, 31).quarter, equals(1));
          expect(DateTime(2023, 4).quarter, equals(2));
          expect(DateTime(2023, 6, 30).quarter, equals(2));
          expect(DateTime(2023, 7).quarter, equals(3));
          expect(DateTime(2023, 9, 30).quarter, equals(3));
          expect(DateTime(2023, 10).quarter, equals(4));
          expect(DateTime(2023, 12, 31).quarter, equals(4));
        });
        test('startOfQuarter should work correctly', () {
          final q1Date = DateTime(2023, 2, 15);
          final q2Date = DateTime(2023, 5, 15);
          final q3Date = DateTime(2023, 8, 15);
          final q4Date = DateTime(2023, 11, 15);

          expect(q1Date.startOfQuarter, equals(DateTime(2023)));
          expect(q2Date.startOfQuarter, equals(DateTime(2023, 4)));
          expect(q3Date.startOfQuarter, equals(DateTime(2023, 7)));
          expect(q4Date.startOfQuarter, equals(DateTime(2023, 10)));
        });
        test('endOfQuarter should work correctly', () {
          final q1Date = DateTime(2023, 2, 15);
          final q2Date = DateTime(2023, 5, 15);
          final q3Date = DateTime(2023, 8, 15);
          final q4Date = DateTime(2023, 11, 15);

          expect(q1Date.endOfQuarter.month, equals(3));
          expect(q1Date.endOfQuarter.day, equals(31));
          expect(q2Date.endOfQuarter.month, equals(6));
          expect(q2Date.endOfQuarter.day, equals(30));
          expect(q3Date.endOfQuarter.month, equals(9));
          expect(q3Date.endOfQuarter.day, equals(30));
          expect(q4Date.endOfQuarter.month, equals(12));
          expect(q4Date.endOfQuarter.day, equals(31));
        });
        test('endOfQuarter should end at the last microsecond', () {
          expect(
            DateTime(2023, 8, 15).endOfQuarter,
            equals(DateTime(2023, 9, 30).endOfMonth),
          );
          expect(
            DateTime(2023, 8, 15).endOfQuarter,
            equals(DateTime(2023, 9, 30, 23, 59, 59, 999, 999)),
          );
        });
        test('isSameQuarter should work correctly', () {
          final jan = DateTime(2023, 1, 15);
          final mar = DateTime(2023, 3, 20);
          final jul = DateTime(2023, 7, 10);
          final janNextYear = DateTime(2024, 1, 15);

          expect(jan.isSameQuarter(mar), isTrue);
          expect(jan.isSameQuarter(jul), isFalse);
          expect(jan.isSameQuarter(janNextYear), isFalse);
        });
      });
      group('UTC and local dates', () {
        test('should keep a UTC date in UTC', () {
          final date = DateTime.utc(2023, 5, 15, 10);

          expect(date.quarter, equals(2));
          expect(date.startOfQuarter, equals(DateTime.utc(2023, 4)));
          expect(
            date.endOfQuarter,
            equals(DateTime.utc(2023, 6, 30, 23, 59, 59, 999, 999)),
          );
          expect(date.isSameQuarter(DateTime(2023, 6, 15)), isTrue);
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should end the quarter of ${dstName(day)} on its last day', () {
            final (year, month, _) = day;
            final lastMonth = ((month - 1) ~/ 3 + 1) * 3;
            final endOfQuarter = dstDate(day, hour: 12).endOfQuarter;

            expect(endOfQuarter.month, equals(lastMonth));
            expect(
              endOfQuarter.day,
              equals(DateTime.utc(year, lastMonth + 1, 0).day),
            );
            expect(
              endOfQuarter,
              equals(DateTime(year, lastMonth + 1).subtract(_micro)),
            );
            expect(
              dstDate(day, hour: 12).startOfQuarter,
              equals(DateTime(year, lastMonth - 2)),
            );
          });
        }
      });
    });

    group('daysInYear and daysInMonth', () {
      group('local dates', () {
        test('should return correct days in year', () {
          expect(DateTime(2020, 6, 15).daysInYear, equals(366)); // Leap year
          expect(DateTime(2021, 6, 15).daysInYear, equals(365)); // Regular year
          expect(DateTime(2000).daysInYear, equals(366)); // Leap year
          expect(DateTime(1900).daysInYear, equals(365)); // Not leap year
        });
        test('should return correct days in month', () {
          // Months with 31 days
          expect(DateTime(2023, 1, 15).daysInMonth, equals(31)); // January
          expect(DateTime(2023, 3, 15).daysInMonth, equals(31)); // March
          expect(DateTime(2023, 5, 15).daysInMonth, equals(31)); // May
          expect(DateTime(2023, 7, 15).daysInMonth, equals(31)); // July
          expect(DateTime(2023, 8, 15).daysInMonth, equals(31)); // August
          expect(DateTime(2023, 10, 15).daysInMonth, equals(31)); // October
          expect(DateTime(2023, 12, 15).daysInMonth, equals(31)); // December

          // Months with 30 days
          expect(DateTime(2023, 4, 15).daysInMonth, equals(30)); // April
          expect(DateTime(2023, 6, 15).daysInMonth, equals(30)); // June
          expect(DateTime(2023, 9, 15).daysInMonth, equals(30)); // September
          expect(DateTime(2023, 11, 15).daysInMonth, equals(30)); // November

          // February in non-leap year
          expect(DateTime(2023, 2, 15).daysInMonth, equals(28));

          // February in leap year
          expect(DateTime(2020, 2, 15).daysInMonth, equals(29));
          expect(DateTime(2000, 2, 15).daysInMonth, equals(29));

          // February in non-leap year (divisible by 100 but not 400)
          expect(DateTime(1900, 2, 15).daysInMonth, equals(28));
        });
      });
      group('UTC and local dates', () {
        test('should use the calendar of a UTC date', () {
          expect(DateTime.utc(2024, 2, 10).daysInMonth, equals(29));
          expect(DateTime.utc(2024, 3, 31, 23).daysInMonth, equals(31));
          expect(DateTime.utc(2024, 6).daysInYear, equals(366));
        });
      });
      group('daylight saving changes', () {
        for (final year in [2018, 2019, 2024]) {
          test('should be right for every month of $year', () {
            const monthLengths = [
              31,
              0,
              31,
              30,
              31,
              30,
              31,
              31,
              30,
              31,
              30,
              31,
            ];

            for (var month = 1; month <= 12; month++) {
              final expected = month == DateTime.february
                  ? (DateTime(year).isLeapYear ? 29 : 28)
                  : monthLengths[month - 1];
              final date = DateTime(year, month, 15);
              final endOfMonth = date.endOfMonth;

              expect(
                date.daysInMonth,
                equals(expected),
                reason: '$year-$month',
              );
              expect(endOfMonth.month, equals(month), reason: '$year-$month');
              expect(endOfMonth.day, equals(expected), reason: '$year-$month');
              expect(endOfMonth.hour, equals(23), reason: '$year-$month');
              expect(endOfMonth.minute, equals(59), reason: '$year-$month');
            }
          });
        }
      });
    });

    group('isFuture and isPast', () {
      group('local dates', () {
        test('isFuture should work correctly', () {
          final future = DateTime.now().addDays(1);
          final past = DateTime.now().subDays(2);

          expect(future.isFuture, isTrue);
          expect(past.isFuture, isFalse);
        });
        test('isPast should work correctly', () {
          final future = DateTime.now().addDays(1);
          final past = DateTime.now().subDays(2);

          expect(future.isPast, isFalse);
          expect(past.isPast, isTrue);
        });
      });
      group('fixed clock', () {
        final fixed = DateTime(2024, 1, 15, 10, 30);

        test('should consider a later date in the future', () {
          withClock(Clock.fixed(fixed), () {
            final later = fixed.add(const Duration(microseconds: 1));

            expect(later.isFuture, isTrue);
            expect(later.isPast, isFalse);
          });
        });
        test('should consider an earlier date in the past', () {
          withClock(Clock.fixed(fixed), () {
            final earlier = fixed.subtract(const Duration(microseconds: 1));

            expect(earlier.isPast, isTrue);
            expect(earlier.isFuture, isFalse);
          });
        });
        test('should consider now neither future nor past', () {
          withClock(Clock.fixed(fixed), () {
            expect(fixed.isFuture, isFalse);
            expect(fixed.isPast, isFalse);
          });
        });
      });
      group('UTC and local dates', () {
        test('should compare a UTC date with now', () {
          final now = DateTime.now().toUtc();

          expect(now.add(const Duration(hours: 1)).isFuture, isTrue);
          expect(now.subtract(const Duration(hours: 1)).isPast, isTrue);
        });
        test('should compare instants with a fixed UTC clock', () {
          withClock(Clock.fixed(DateTime.utc(2024, 1, 15, 9, 30)), () {
            // 10:30 in Europe/Rome (UTC+1) is the same instant
            final sameInstant = DateTime(2024, 1, 15, 10, 30);

            expect(sameInstant.isFuture, isFalse);
            expect(sameInstant.isPast, isFalse);
            expect(DateTime(2024, 1, 15, 10, 31).isFuture, isTrue);
            expect(DateTime(2024, 1, 15, 10, 29).isPast, isTrue);
          });
        });
      });
      group('daylight saving changes with a fixed clock', () {
        test('should compare instants across the repeated hour', () {
          // 2023-10-29 02:30 happens twice in Europe/Rome: at 00:30 UTC
          // (+02:00) and at 01:30 UTC (+01:00)
          withClock(Clock.fixed(DateTime.utc(2023, 10, 29, 1)), () {
            expect(DateTime.utc(2023, 10, 29, 0, 30).isPast, isTrue);
            expect(DateTime.utc(2023, 10, 29, 1, 30).isFuture, isTrue);
          });
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should consider ${dstName(day)} in the past', () {
            expect(dstDate(day, hour: 12).isPast, isTrue);
            expect(dstDate(day, hour: 12).isFuture, isFalse);
          });
        }
      });
    });

    group('operators', () {
      group('local dates', () {
        test('operators should work correctly', () {
          final earlier = DateTime(2023, 6, 14);
          final later = DateTime(2023, 6, 16);

          expect(testDate < later, isTrue);
          expect(testDate <= testDate, isTrue);
          expect(testDate > earlier, isTrue);
          expect(testDate >= testDate, isTrue);
        });
        test('arithmetic operators should work correctly', () {
          const duration = Duration(days: 1);
          final result1 = testDate + duration;
          final result2 = testDate - duration;

          expect(result1.day, equals(16));
          expect(result2.day, equals(14));
        });
      });
      group('UTC and local dates', () {
        test('should compare UTC and local dates as instants', () {
          final local = DateTime(2023, 6, 15, 12);
          final utc = local.toUtc();
          final later = utc.add(_micro);

          expect(local <= utc, isTrue);
          expect(local >= utc, isTrue);
          expect(local < later, isTrue);
          expect(later > local, isTrue);
          expect(
            utc + const Duration(hours: 1),
            equals(utc.add(const Duration(hours: 1))),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should add and subtract exact durations across ${dstName(day)}',
              () {
            final date = dstDate(day, days: -1, hour: 12);
            final later = date + const Duration(days: 1);

            expect(later.difference(date), equals(const Duration(days: 1)));
            expect(later - const Duration(days: 1), equals(date));
            expect(date < later, isTrue);
          });
        }
      });
    });

    group('add', () {
      group('local dates', () {
        test('addYears should work correctly', () {
          final result = testDate.addYears(2);

          expect(result.year, equals(2025));
          expect(result.month, equals(6));
          expect(result.day, equals(15));
        });
        test('addMonths should work correctly', () {
          final result = testDate.addMonths(3);

          expect(result.year, equals(2023));
          expect(result.month, equals(9));
          expect(result.day, equals(15));
        });
        group('addMonths and addYears clamp to the end of the month', () {
          test('January 31 + 1 month is the end of February', () {
            expect(
              DateTime(2023, 1, 31).addMonths(1),
              equals(DateTime(2023, 2, 28)),
            );
            expect(
              DateTime(2024, 1, 31).addMonths(1),
              equals(DateTime(2024, 2, 29)),
            );
          });

          test('March 31 - 1 month is the end of February', () {
            expect(
              DateTime(2023, 3, 31).addMonths(-1),
              equals(DateTime(2023, 2, 28)),
            );
            expect(
              DateTime(2023, 3, 31).subMonths(1),
              equals(DateTime(2023, 2, 28)),
            );
          });

          test('May 31 + 1 month is June 30', () {
            expect(
              DateTime(2023, 5, 31).addMonths(1),
              equals(DateTime(2023, 6, 30)),
            );
          });

          test('February 29 + years is clamped in a non-leap year', () {
            expect(
              DateTime(2024, 2, 29).addYears(1),
              equals(DateTime(2025, 2, 28)),
            );
            expect(
              DateTime(2024, 2, 29).addYears(4),
              equals(DateTime(2028, 2, 29)),
            );
            expect(
              DateTime(2024, 2, 29).subYears(1),
              equals(DateTime(2023, 2, 28)),
            );
          });

          test('a day that exists in the target month is not clamped', () {
            expect(
              DateTime(2023, 6, 15).addMonths(2),
              equals(DateTime(2023, 8, 15)),
            );
          });

          test('a negative amount crosses the year', () {
            expect(
              DateTime(2023, 1, 15).addMonths(-2),
              equals(DateTime(2022, 11, 15)),
            );
            expect(
              DateTime(2023, 1, 15).subMonths(14),
              equals(DateTime(2021, 11, 15)),
            );
            expect(
              DateTime(2023, 11, 30).addMonths(3),
              equals(DateTime(2024, 2, 29)),
            );
          });

          test('the time of day is kept', () {
            expect(
              DateTime(2023, 1, 31, 13, 45, 30, 123, 456).addMonths(1),
              equals(DateTime(2023, 2, 28, 13, 45, 30, 123, 456)),
            );
            expect(
              DateTime(2024, 2, 29, 23, 59).addYears(1),
              equals(DateTime(2025, 2, 28, 23, 59)),
            );
          });

          test('a UTC date stays in UTC', () {
            final result = DateTime.utc(2023, 1, 31, 23, 30).addMonths(1);

            expect(result.isUtc, isTrue);
            expect(result, equals(DateTime.utc(2023, 2, 28, 23, 30)));
            expect(
              DateTime.utc(2024, 2, 29, 12).addYears(1),
              equals(DateTime.utc(2025, 2, 28, 12)),
            );
          });

          test('the daylight saving days of Europe/Rome keep the time', () {
            // 2023-03-26 has 23 hours, 2023-10-29 has 25 hours
            expect(
              DateTime(2023, 2, 26, 2, 30).addMonths(1),
              equals(DateTime(2023, 3, 26, 2, 30)),
            );
            expect(
              DateTime(2023, 9, 29, 2, 30).addMonths(1),
              equals(DateTime(2023, 10, 29, 2, 30)),
            );
            expect(
              DateTime(2023, 3, 31, 12).subMonths(1),
              equals(DateTime(2023, 2, 28, 12)),
            );
          });

          test('endOfQuarter is not affected by the clamp', () {
            expect(
              DateTime(2023, 1, 31).endOfQuarter,
              equals(DateTime(2023, 3, 31, 23, 59, 59, 999, 999)),
            );
          });
        });
        group('addIsoDuration and subIsoDuration', () {
          final durations = [
            'P1M',
            'P1Y1M',
            'P1M1D',
            'P1D',
            'PT24H',
            'PT2H',
            'P2W',
            '-P1M',
            'PT0.5S',
            'P0D',
            'P1Y2M3W4DT5H6M7.008009S',
          ].map(ISODuration.parse).toList()
            ..add(ISODuration(months: 1, days: -1));
          final dates = [
            DateTime(2023, 1, 31),
            DateTime(2024, 2, 29),
            DateTime(2023, 3, 25, 14, 30),
            DateTime(2023, 3, 26, 1, 30),
            DateTime(2023, 3, 31),
            DateTime(2023, 10, 29, 2, 30),
            DateTime.utc(2023, 3, 25, 14, 30),
          ];

          test('addIsoDuration is the same as addTo', () {
            for (final date in dates) {
              for (final duration in durations) {
                final result = date.addIsoDuration(duration);
                expect(result, equals(duration.addTo(date)));
                expect(result.isUtc, equals(date.isUtc));
              }
            }
          });

          test('subIsoDuration is the same as subtractFrom', () {
            for (final date in dates) {
              for (final duration in durations) {
                final result = date.subIsoDuration(duration);
                expect(result, equals(duration.subtractFrom(date)));
                expect(result.isUtc, equals(date.isUtc));
              }
            }
          });

          test('January 31 + P1M is the end of February', () {
            expect(
              DateTime(2023, 1, 31).addIsoDuration(ISODuration.parse('P1M')),
              equals(DateTime(2023, 2, 28)),
            );
          });

          test('P1D and PT24H differ on a daylight saving day', () {
            final date = DateTime(2023, 3, 25, 14, 30);

            expect(
              date.addIsoDuration(ISODuration.parse('P1D')),
              equals(DateTime(2023, 3, 26, 14, 30)),
            );
            expect(
              date.addIsoDuration(ISODuration.parse('PT24H')),
              equals(DateTime(2023, 3, 26, 15, 30)),
            );
          });

          test('March 31 - P1M is the end of February', () {
            expect(
              DateTime(2023, 3, 31).subIsoDuration(ISODuration.parse('P1M')),
              equals(DateTime(2023, 2, 28)),
            );
          });
        });
        test('addDays should work correctly without DST', () {
          final result = testDate.addDays(5);

          expect(result.day, equals(20));
        });
        test('addDays should work correctly with DST ignored', () {
          final result = testDate.addDays(5, wallClock: true);

          expect(result.day, equals(20));
          expect(result.hour, equals(14));
          expect(result.minute, equals(30));
        });
        test('addHours should work correctly', () {
          final result = testDate.addHours(5);

          expect(result.hour, equals(19));
        });
        test('addHours should work correctly with wallClock', () {
          final result = testDate.addHours(5, wallClock: true);

          expect(result.hour, equals(19));
          expect(result.minute, equals(30));
          expect(result.second, equals(45));

          // Test hour overflow
          final overflowResult = testDate.addHours(10, wallClock: true);
          expect(overflowResult.day, equals(16)); // Should wrap to next day
          expect(overflowResult.hour, equals(0)); // 14 + 10 = 24 -> 0
        });
        test('addMinutes should work correctly', () {
          final result = testDate.addMinutes(45);

          expect(result.minute, equals(15)); // This will overflow to next hour
        });
        test('addMinutes should work correctly with wallClock', () {
          final result = testDate.addMinutes(45, wallClock: true);

          expect(result.hour, equals(15)); // 30 + 45 = 75 -> 15 (next hour)
          expect(result.minute, equals(15)); // 75 % 60 = 15
          expect(result.second, equals(45));

          // Test minute overflow across day boundary
          final overflowResult =
              testDate.addMinutes(600, wallClock: true); // 10 hours
          expect(overflowResult.day, equals(16)); // Should wrap to next day
          expect(overflowResult.hour, equals(0)); // 14 + 10 = 24 -> 0
          expect(overflowResult.minute, equals(30));
        });
        test('addSeconds should work correctly', () {
          final result = testDate.addSeconds(30);

          expect(
            result.second,
            equals(15),
          ); // This will overflow to next minute
        });
        test('addSeconds should work correctly with wallClock', () {
          final result = testDate.addSeconds(30, wallClock: true);

          expect(result.minute, equals(31)); // 45 + 30 = 75 -> 31 (next minute)
          expect(result.second, equals(15)); // 75 % 60 = 15
          expect(result.hour, equals(14));

          // Test second overflow across hour boundary
          final overflowResult = testDate.addSeconds(
            1800,
            wallClock: true,
          ); // 30 minutes
          expect(overflowResult.hour, equals(15)); // Should wrap to next hour
          expect(overflowResult.minute, equals(0)); // 30 + 30 = 60 -> 0
          expect(overflowResult.second, equals(45));
        });
        test('addMilliseconds should work correctly', () {
          final result = testDate.addMilliseconds(500);

          expect(result.millisecond, equals(623));
        });
        test('addMilliseconds should work correctly with wallClock', () {
          final result = testDate.addMilliseconds(500, wallClock: true);

          expect(result.millisecond, equals(623)); // 123 + 500 = 623
          expect(result.second, equals(45));

          // Test millisecond overflow
          final overflowResult =
              testDate.addMilliseconds(1500, wallClock: true);
          expect(
            overflowResult.second,
            equals(46),
          ); // 45 + 1 = 46 (overflow from 1500ms)
          expect(
            overflowResult.millisecond,
            equals(623),
          ); // (123 + 1500) % 1000 = 623
        });
        test('addMicroseconds should work correctly', () {
          final result = testDate.addMicroseconds(300);

          expect(result.microsecond, equals(756));
        });
        test('addMicroseconds should work correctly with wallClock', () {
          final result = testDate.addMicroseconds(300, wallClock: true);

          expect(result.microsecond, equals(756)); // 456 + 300 = 756
          expect(result.millisecond, equals(123));

          // Test microsecond overflow
          final overflowResult =
              testDate.addMicroseconds(1500, wallClock: true);
          expect(
            overflowResult.millisecond,
            equals(124),
          ); // 123 + 1 = 124 (overflow from 1500μs)
          expect(
            overflowResult.microsecond,
            equals(956),
          ); // (456 + 1500) % 1000 = 956
        });
      });
      group('UTC and local dates', () {
        test('should keep a UTC date in UTC', () {
          final date = DateTime.utc(2023, 6, 15, 12);

          expect(date.addYears(1), equals(DateTime.utc(2024, 6, 15, 12)));
          expect(date.addMonths(1), equals(DateTime.utc(2023, 7, 15, 12)));
          expect(date.addDays(1), equals(DateTime.utc(2023, 6, 16, 12)));
          expect(
            date.addDays(1, wallClock: true),
            equals(DateTime.utc(2023, 6, 16, 12)),
          );
          expect(date.addHours(1), equals(DateTime.utc(2023, 6, 15, 13)));
          expect(date.addMinutes(1), equals(DateTime.utc(2023, 6, 15, 12, 1)));
        });

        test('wallClock gives the same result on a UTC date', () {
          // a daylight saving change in Europe, but not in UTC
          final date = DateTime.utc(2023, 3, 26, 1, 30);

          expect(
            date.addDays(1, wallClock: true),
            equals(date.addDays(1)),
          );
          expect(
            date.addHours(1, wallClock: true),
            equals(date.addHours(1)),
          );
          expect(
            date.addHours(2, wallClock: true),
            equals(DateTime.utc(2023, 3, 26, 3, 30)),
          );
          expect(
            date.addMinutes(90, wallClock: true),
            equals(date.addMinutes(90)),
          );
          expect(
            date.subDays(1, wallClock: true),
            equals(date.subDays(1)),
          );
          expect(
            date.subHours(2, wallClock: true),
            equals(date.subHours(2)),
          );
          expect(date.addDays(1, wallClock: true).isUtc, isTrue);
          expect(date.addHours(1, wallClock: true).isUtc, isTrue);
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('addDays adds 24 hours across ${dstName(day)}', () {
            final date = dstDate(day, days: -1, hour: 12);

            expect(
              date.addDays(1).difference(date),
              equals(const Duration(days: 1)),
            );
            expect(
              date.addDays(1, wallClock: true),
              equals(dstDate(day, hour: 12)),
            );
          });

          test('addHours adds exact hours across ${dstName(day)}', () {
            final date = dstDate(day, days: -1, hour: 12);

            expect(
              date.addHours(24).difference(date),
              equals(const Duration(hours: 24)),
            );
            expect(
              date.addHours(24, wallClock: true),
              equals(dstDate(day, hour: 12)),
            );
          });

          test('addMonths and addYears keep the time of ${dstName(day)}', () {
            final date = dstDate(day, hour: 12);
            final (year, month, dayOfMonth) = day;
            // the day is clamped to the last day of the next month
            // (2024-03-31 + 1 month is 2024-04-30)
            final daysInNextMonth = DateTime.utc(year, month + 2, 0).day;
            final expectedDay =
                dayOfMonth < daysInNextMonth ? dayOfMonth : daysInNextMonth;

            expect(
              date.addMonths(1),
              equals(DateTime(year, month + 1, expectedDay, 12)),
            );
            expect(
              date.addYears(1),
              equals(DateTime(year + 1, month, dayOfMonth, 12)),
            );
          });
        }

        group('wallClock examples in Europe/Rome', () {
          // the examples of the wallClock dartdoc, for the time zones with
          // the European daylight saving changes and UTC+1 in winter
          final isCentralEurope = DateTime(2023, 3, 25).timeZoneOffset ==
                  const Duration(hours: 1) &&
              DateTime(2023, 3, 27).timeZoneOffset ==
                  const Duration(hours: 2) &&
              DateTime(2023, 10, 30).timeZoneOffset == const Duration(hours: 1);
          final skip = isCentralEurope ? false : 'needs TZ=Europe/Rome';

          test(
            'addDays across 2023-03-26',
            () {
              final date = DateTime(2023, 3, 25, 14, 30);

              expect(date.addDays(1), equals(DateTime(2023, 3, 26, 15, 30)));
              expect(
                date.addDays(1, wallClock: true),
                equals(DateTime(2023, 3, 26, 14, 30)),
              );
            },
            skip: skip,
          );

          test(
            'addHours across 2023-03-26',
            () {
              final date = DateTime(2023, 3, 26, 1, 30);

              expect(date.addHours(2), equals(DateTime(2023, 3, 26, 4, 30)));
              expect(
                date.addHours(2, wallClock: true),
                equals(DateTime(2023, 3, 26, 3, 30)),
              );
              // 02:30 does not exist and is moved forward to 03:30
              expect(
                date.addHours(1, wallClock: true),
                equals(DateTime(2023, 3, 26, 3, 30)),
              );
            },
            skip: skip,
          );

          test(
            'addDays across 2023-10-29',
            () {
              final date = DateTime(2023, 10, 28, 14, 30);

              expect(
                date.addDays(1),
                equals(DateTime(2023, 10, 29, 13, 30)),
              );
              expect(
                date.addDays(1, wallClock: true),
                equals(DateTime(2023, 10, 29, 14, 30)),
              );
            },
            skip: skip,
          );
        });
      });
    });

    group('subtract', () {
      group('local dates', () {
        test('subYears should work correctly', () {
          final result = testDate.subYears(2);

          expect(result.year, equals(2021));
        });
        test('subMonths should work correctly', () {
          final result = testDate.subMonths(3);

          expect(result.month, equals(3));
        });
        test('subDays should work correctly', () {
          final result = testDate.subDays(5);

          expect(result.day, equals(10));
        });
        test('subHours should work correctly', () {
          final result = testDate.subHours(5);

          expect(result.hour, equals(9));
        });
        test('subMinutes should work correctly', () {
          final result = testDate.subMinutes(15);

          expect(result.minute, equals(15));
        });
        test('subSeconds should work correctly', () {
          final result = testDate.subSeconds(30);

          expect(result.second, equals(15));
        });
        test('subMilliseconds should work correctly', () {
          final result = testDate.subMilliseconds(50);

          expect(result.millisecond, equals(73));
        });
        test('subMicroseconds should work correctly', () {
          final result = testDate.subMicroseconds(200);

          expect(result.microsecond, equals(256));
        });
      });
      group('UTC and local dates', () {
        test('should keep a UTC date in UTC', () {
          final date = DateTime.utc(2023, 6, 15, 12);

          expect(date.subYears(1), equals(DateTime.utc(2022, 6, 15, 12)));
          expect(date.subMonths(1), equals(DateTime.utc(2023, 5, 15, 12)));
          expect(date.subDays(1), equals(DateTime.utc(2023, 6, 14, 12)));
          expect(date.subHours(1), equals(DateTime.utc(2023, 6, 15, 11)));
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('subDays subtracts 24 hours across ${dstName(day)}', () {
            final date = dstDate(day, days: 1, hour: 12);

            expect(
              date.difference(date.subDays(1)),
              equals(const Duration(days: 1)),
            );
            expect(
              date.subDays(1, wallClock: true),
              equals(dstDate(day, hour: 12)),
            );
          });

          test('subHours subtracts exact hours across ${dstName(day)}', () {
            final date = dstDate(day, days: 1, hour: 12);

            expect(
              date.difference(date.subHours(24)),
              equals(const Duration(hours: 24)),
            );
          });
        }
      });
    });

    group('clockTime', () {
      group('local dates', () {
        test('should return ClockTime correctly', () {
          final clockTime = testDate.clockTime;

          expect(clockTime.hour, equals(14));
          expect(clockTime.minute, equals(30));
          expect(clockTime.second, equals(45));
          expect(clockTime.millisecond, equals(123));
          expect(clockTime.microsecond, equals(456));
        });
      });
      group('UTC and local dates', () {
        test('should read the clock time of a UTC date in UTC', () {
          expect(
            DateTime.utc(2023, 6, 15, 9, 30).clockTime,
            equals(ClockTime(9, minute: 30)),
          );
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should read the clock time on ${dstName(day)}', () {
            for (final hour in [12, 23]) {
              expect(
                dstDate(day, hour: hour).clockTime,
                equals(ClockTime(hour)),
              );
            }
          });
        }
      });
    });

    group('weekdays', () {
      group('local dates', () {
        test('isMonday should work correctly', () {
          final monday = DateTime(2023, 6, 12); // Monday
          final tuesday = DateTime(2023, 6, 13); // Tuesday

          expect(monday.isMonday, isTrue);
          expect(tuesday.isMonday, isFalse);
        });
        test('isTuesday should work correctly', () {
          final tuesday = DateTime(2023, 6, 13); // Tuesday
          final wednesday = DateTime(2023, 6, 14); // Wednesday

          expect(tuesday.isTuesday, isTrue);
          expect(wednesday.isTuesday, isFalse);
        });
        test('isWednesday should work correctly', () {
          final wednesday = DateTime(2023, 6, 14); // Wednesday
          final thursday = DateTime(2023, 6, 15); // Thursday

          expect(wednesday.isWednesday, isTrue);
          expect(thursday.isWednesday, isFalse);
        });
        test('isThursday should work correctly', () {
          final thursday = DateTime(2023, 6, 15); // Thursday
          final friday = DateTime(2023, 6, 16); // Friday

          expect(thursday.isThursday, isTrue);
          expect(friday.isThursday, isFalse);
        });
        test('isFriday should work correctly', () {
          final friday = DateTime(2023, 6, 16); // Friday
          final saturday = DateTime(2023, 6, 17); // Saturday

          expect(friday.isFriday, isTrue);
          expect(saturday.isFriday, isFalse);
        });
        test('isSaturday should work correctly', () {
          final saturday = DateTime(2023, 6, 17); // Saturday
          final sunday = DateTime(2023, 6, 18); // Sunday

          expect(saturday.isSaturday, isTrue);
          expect(sunday.isSaturday, isFalse);
        });
        test('isSunday should work correctly', () {
          final sunday = DateTime(2023, 6, 18); // Sunday
          final monday = DateTime(2023, 6, 19); // Monday

          expect(sunday.isSunday, isTrue);
          expect(monday.isSunday, isFalse);
        });
        test('isWeekend should work correctly', () {
          final saturday = DateTime(2023, 6, 17); // Saturday
          final sunday = DateTime(2023, 6, 18); // Sunday
          final monday = DateTime(2023, 6, 19); // Monday
          final friday = DateTime(2023, 6, 16); // Friday

          expect(saturday.isWeekend, isTrue);
          expect(sunday.isWeekend, isTrue);
          expect(monday.isWeekend, isFalse);
          expect(friday.isWeekend, isFalse);
        });
        test('isWeekday should work correctly', () {
          final monday = DateTime(2023, 6, 12); // Monday
          final tuesday = DateTime(2023, 6, 13); // Tuesday
          final wednesday = DateTime(2023, 6, 14); // Wednesday
          final thursday = DateTime(2023, 6, 15); // Thursday
          final friday = DateTime(2023, 6, 16); // Friday
          final saturday = DateTime(2023, 6, 17); // Saturday
          final sunday = DateTime(2023, 6, 18); // Sunday

          expect(monday.isWeekday, isTrue);
          expect(tuesday.isWeekday, isTrue);
          expect(wednesday.isWeekday, isTrue);
          expect(thursday.isWeekday, isTrue);
          expect(friday.isWeekday, isTrue);
          expect(saturday.isWeekday, isFalse);
          expect(sunday.isWeekday, isFalse);
        });
        test('all weekday methods should work with different times', () {
          // Test with different times on the same days
          // to ensure time doesn't affect weekday
          final mondayMorning = DateTime(2023, 6, 12, 8, 30);
          final mondayEvening = DateTime(2023, 6, 12, 22, 45);

          expect(mondayMorning.isMonday, isTrue);
          expect(mondayEvening.isMonday, isTrue);
          expect(mondayMorning.isWeekday, isTrue);
          expect(mondayEvening.isWeekday, isTrue);

          final saturdayMorning = DateTime(2023, 6, 17, 9);
          final saturdayEvening = DateTime(2023, 6, 17, 23, 59);

          expect(saturdayMorning.isSaturday, isTrue);
          expect(saturdayEvening.isSaturday, isTrue);
          expect(saturdayMorning.isWeekend, isTrue);
          expect(saturdayEvening.isWeekend, isTrue);
        });
      });
      group('UTC and local dates', () {
        test('should use the calendar day of a UTC date', () {
          // Saturday 23:00 UTC
          final saturday = DateTime.utc(2023, 6, 17, 23);

          expect(saturday.isSaturday, isTrue);
          expect(saturday.isWeekend, isTrue);
          expect(saturday.isWeekday, isFalse);
        });
      });
      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should match the calendar weekday of ${dstName(day)}', () {
            final (year, month, dayOfMonth) = day;
            final weekday = DateTime.utc(year, month, dayOfMonth).weekday;

            for (final hour in [0, 12, 23]) {
              final date = dstDate(day, hour: hour);

              expect(date.weekday, equals(weekday));
              expect(date.isWeekend, equals(weekday >= DateTime.saturday));
              expect(date.isSunday, equals(weekday == DateTime.sunday));
            }
          });
        }
      });
    });
  });
}

const _micro = Duration(microseconds: 1);

/// the same time of day as [date], [days] calendar days later.
/// Uses the actual time of [date]: where midnight does not exist
/// (Brazil, 2018-11-04), DateTime(..., 0) is already 01:00
DateTime _sameTimeOn(DateTime date, int days) => DateTime(
      date.year,
      date.month,
      date.day + days,
      date.hour,
      date.minute,
    );
