import 'package:dart_time/dart_time.dart';
import 'package:test/test.dart';

import '../daylight_saving_days.dart';

void main() {
  group('ClockTimeInterval', () {
    final startTime = ClockTime(9, minute: 0);
    final endTime = ClockTime(17, minute: 30);
    final dayShift = ClockTimeInterval(start: ClockTime(9), end: ClockTime(17));
    final nightShift =
        ClockTimeInterval(start: ClockTime(22), end: ClockTime(6));

    group('constructor', () {
      test('should create valid ClockTimeInterval', () {
        final range = ClockTimeInterval(start: startTime, end: endTime);

        expect(range.start, equals(startTime));
        expect(range.end, equals(endTime));
      });

      test('should allow start time after end time (overnight range)', () {
        final range = ClockTimeInterval(
          start: ClockTime(22),
          end: ClockTime(6),
        );

        expect(range.start.hour, equals(22));
        expect(range.end.hour, equals(6));
      });
    });

    group('effectiveRange', () {
      group('local dates', () {
        test('should return same day range for regular working hours', () {
          final date = DateTime(2023, 6, 15);

          final effectiveRange = dayShift.effectiveRange(date);

          expect(effectiveRange.start, equals(DateTime(2023, 6, 15, 9)));
          expect(effectiveRange.end, equals(DateTime(2023, 6, 15, 17)));
        });

        test('should return overnight range for night shifts', () {
          final date = DateTime(2023, 6, 15);

          final effectiveRange = nightShift.effectiveRange(date);

          expect(effectiveRange.start, equals(DateTime(2023, 6, 15, 22)));
          expect(effectiveRange.end, equals(DateTime(2023, 6, 16, 6)));
        });

        test('should handle edge case: midnight start and end', () {
          final range = ClockTimeInterval(
            start: ClockTime(0),
            end: ClockTime(23, minute: 59),
          );
          final date = DateTime(2023, 6, 15);

          final effectiveRange = range.effectiveRange(date);

          expect(effectiveRange.start, equals(DateTime(2023, 6, 15)));
          expect(effectiveRange.end, equals(DateTime(2023, 6, 15, 23, 59)));
        });

        test('should handle equal start and end times', () {
          final range = ClockTimeInterval(
            start: ClockTime(12),
            end: ClockTime(12),
          );
          final date = DateTime(2023, 6, 15);

          final effectiveRange = range.effectiveRange(date);

          expect(effectiveRange.start, equals(DateTime(2023, 6, 15, 12)));
          expect(effectiveRange.end, equals(DateTime(2023, 6, 15, 12)));
        });
      });

      group('UTC and local dates', () {
        test('should read the clock times in the time zone of the date', () {
          final utcRange = dayShift.effectiveRange(DateTime.utc(2023, 6, 15));
          final localRange = dayShift.effectiveRange(DateTime(2023, 6, 15));

          expect(utcRange.start, equals(DateTime.utc(2023, 6, 15, 9)));
          expect(utcRange.end, equals(DateTime.utc(2023, 6, 15, 17)));
          expect(localRange.start, equals(DateTime(2023, 6, 15, 9)));
          expect(localRange.end, equals(DateTime(2023, 6, 15, 17)));
        });

        test('should end an overnight range on the next UTC day', () {
          final range = nightShift.effectiveRange(DateTime.utc(2023, 6, 15));

          expect(range.start, equals(DateTime.utc(2023, 6, 15, 22)));
          expect(range.end, equals(DateTime.utc(2023, 6, 16, 6)));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should end a night shift at its end time on ${dstName(day)}',
              () {
            for (final days in [-1, 0]) {
              final range = nightShift.effectiveRange(dstDate(day, days: days));

              expect(range.start, equals(dstDate(day, days: days, hour: 22)));
              expect(range.end, equals(dstDate(day, days: days + 1, hour: 6)));
            }
          });

          test('should keep a day shift on the day on ${dstName(day)}', () {
            final range = dayShift.effectiveRange(dstDate(day));

            expect(range.start, equals(dstDate(day, hour: 9)));
            expect(range.end, equals(dstDate(day, hour: 17)));
          });
        }
      });

      test('should end a night shift at 02:30 after 2023-03-26', () {
        final range = ClockTimeInterval(
          start: ClockTime(22),
          end: ClockTime(2, minute: 30),
        ).effectiveRange(DateTime(2023, 3, 26));

        expect(range.start, equals(DateTime(2023, 3, 26, 22)));
        expect(range.end, equals(DateTime(2023, 3, 27, 2, 30)));
      });
    });

    group('includes', () {
      group('local dates', () {
        test('should include DateTime within same-day range', () {
          final date = DateTime(2023, 6, 15, 12, 30);

          expect(dayShift.includes(date), isTrue);
        });

        test('should not include DateTime outside same-day range', () {
          final earlyDate = DateTime(2023, 6, 15, 7, 30);
          final lateDate = DateTime(2023, 6, 15, 19, 30);

          expect(dayShift.includes(earlyDate), isFalse);
          expect(dayShift.includes(lateDate), isFalse);
        });

        test('should include start time', () {
          expect(dayShift.includes(DateTime(2023, 6, 15, 9)), isTrue);
        });

        test('should include end time', () {
          expect(dayShift.includes(DateTime(2023, 6, 15, 17)), isTrue);
        });

        test('should handle same start and end time', () {
          final range = ClockTimeInterval(
            start: ClockTime(12),
            end: ClockTime(12),
          );

          expect(range.includes(DateTime(2023, 6, 15, 12)), isTrue);
        });

        test('should handle minute precision', () {
          final range = ClockTimeInterval(
            start: ClockTime(9, minute: 30),
            end: ClockTime(17, minute: 45),
          );
          final beforeStart = DateTime(2023, 6, 15, 9, 29);
          final atStart = DateTime(2023, 6, 15, 9, 30);
          final afterEnd = DateTime(2023, 6, 15, 17, 46);
          final atEnd = DateTime(2023, 6, 15, 17, 45);

          expect(range.includes(beforeStart), isFalse);
          expect(range.includes(atStart), isTrue);
          expect(range.includes(afterEnd), isFalse);
          expect(range.includes(atEnd), isTrue);
        });

        test('should handle overnight range correctly', () {
          final nightDate = DateTime(2023, 6, 15, 23, 30);
          final earlyMorningDate = DateTime(2023, 6, 15, 4, 30);
          final dayDate = DateTime(2023, 6, 15, 12, 30);

          expect(nightShift.includes(nightDate), isTrue);
          expect(nightShift.includes(earlyMorningDate), isTrue);
          expect(nightShift.includes(dayDate), isFalse);
        });

        test('should handle edge cases for overnight range', () {
          final startTimeDate = DateTime(2023, 6, 15, 22);
          final endTimeDate = DateTime(2023, 6, 15, 6);
          final beforeStartDate = DateTime(2023, 6, 15, 21, 59);
          final afterEndDate = DateTime(2023, 6, 15, 6, 1);

          expect(nightShift.includes(startTimeDate), isTrue);
          expect(nightShift.includes(endTimeDate), isTrue);
          expect(nightShift.includes(beforeStartDate), isFalse);
          expect(nightShift.includes(afterEndDate), isFalse);
        });

        test('should handle midnight correctly in overnight range', () {
          expect(nightShift.includes(DateTime(2023, 6, 15)), isTrue);
        });

        test('should handle overnight range crossing multiple days logic', () {
          final range = ClockTimeInterval(
            start: ClockTime(23),
            end: ClockTime(1),
          );

          // Test date where the time is after start (23:00)
          expect(range.includes(DateTime(2023, 6, 15, 23, 30)), isTrue);

          // Test date where the time is before end (01:00)
          expect(range.includes(DateTime(2023, 6, 15, 0, 30)), isTrue);

          // Test date where the time is between end and start
          expect(range.includes(DateTime(2023, 6, 15, 12)), isFalse);
        });
      });

      group('UTC and local dates', () {
        test('should read the clock time in the time zone of the date', () {
          expect(dayShift.includes(DateTime.utc(2023, 6, 15, 12)), isTrue);
          expect(dayShift.includes(DateTime.utc(2023, 6, 15, 20)), isFalse);
          expect(nightShift.includes(DateTime.utc(2023, 6, 15, 23)), isTrue);
          expect(nightShift.includes(DateTime.utc(2023, 6, 15, 4)), isTrue);
          expect(nightShift.includes(DateTime.utc(2023, 6, 15, 12)), isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should include a night shift across ${dstName(day)}', () {
            expect(nightShift.includes(dstDate(day, hour: 5)), isTrue);
            expect(nightShift.includes(dstDate(day, hour: 7)), isFalse);
            expect(
              nightShift.includes(dstDate(day, days: -1, hour: 23)),
              isTrue,
            );
            expect(nightShift.includes(dstDate(day, hour: 21)), isFalse);
            expect(nightShift.includes(dstDate(day, hour: 23)), isTrue);
          });

          test('should include a day shift on ${dstName(day)}', () {
            expect(dayShift.includes(dstDate(day, hour: 12)), isTrue);
            expect(dayShift.includes(dstDate(day, hour: 20)), isFalse);
          });
        }

        test('should end a night shift at 02:30 after 2023-03-26', () {
          final range = ClockTimeInterval(
            start: ClockTime(22),
            end: ClockTime(2, minute: 30),
          );

          expect(range.includes(DateTime(2023, 3, 26, 23)), isTrue);
          expect(range.includes(DateTime(2023, 3, 27, 3)), isFalse);
        });
        test('should start a night shift at 02:30 before 2023-03-27', () {
          final range = ClockTimeInterval(
            start: ClockTime(2, minute: 30),
            end: ClockTime(1),
          );

          // 2023-03-26 02:30 does not exist and is read as 03:30
          expect(range.includes(DateTime(2023, 3, 27, 0, 30)), isTrue);
          expect(range.includes(DateTime(2023, 3, 26, 3, 15)), isFalse);
        });
      });
    });

    group('toString', () {
      test('should format toString correctly', () {
        final range = ClockTimeInterval(start: startTime, end: endTime);
        final result = range.toString();

        expect(result, contains('start:'));
        expect(result, contains('end:'));
        expect(result, contains(startTime.toString()));
        expect(result, contains(endTime.toString()));
      });
    });

    group('equality and hashCode', () {
      test('should be equal when start and end match', () {
        final range1 = ClockTimeInterval(start: startTime, end: endTime);
        final range2 = ClockTimeInterval(start: startTime, end: endTime);

        expect(range1, equals(range2));
        expect(range1.hashCode, equals(range2.hashCode));
      });

      test('should not be equal when start differs', () {
        final range1 = ClockTimeInterval(start: startTime, end: endTime);
        final range2 = ClockTimeInterval(start: ClockTime(10), end: endTime);

        expect(range1, isNot(equals(range2)));
      });

      test('should not be equal when end differs', () {
        final range1 = ClockTimeInterval(start: startTime, end: endTime);
        final range2 = ClockTimeInterval(start: startTime, end: ClockTime(18));

        expect(range1, isNot(equals(range2)));
      });
    });
  });
}
