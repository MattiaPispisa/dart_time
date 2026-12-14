import 'package:clock/clock.dart';
import 'package:dart_time/dart_time.dart';
import 'package:test/test.dart';

import '../daylight_saving_days.dart';

void main() {
  group('DateTimeInterval', () {
    final start = DateTime(2023, 6, 1, 10);
    final end = DateTime(2023, 6, 5, 15, 30);
    final utcStart = DateTime.utc(2023, 6, 1, 10);
    final utcEnd = DateTime.utc(2023, 6, 5, 15, 30);

    group('constructor', () {
      group('local dates', () {
        test('should create valid DateTimeInterval', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.start, equals(start));
          expect(range.end, equals(end));
        });

        test('should throw ArgumentError when start is after end', () {
          expect(
            () => DateTimeInterval(start: end, end: start),
            throwsArgumentError,
          );
        });

        test('should allow start equal to end', () {
          final range = DateTimeInterval(start: start, end: start);

          expect(range.start, equals(start));
          expect(range.end, equals(start));
        });
      });

      group('UTC and local dates', () {
        test('should compare start and end as instants', () {
          final range = DateTimeInterval(start: utcStart, end: end.toLocal());

          expect(range.start, equals(utcStart));
          expect(range.end, equals(end));
          expect(
            () => DateTimeInterval(start: utcEnd, end: utcStart.toLocal()),
            throwsArgumentError,
          );
        });

        test('should allow the same instant in different time zones', () {
          final range =
              DateTimeInterval(start: utcStart, end: utcStart.toLocal());

          expect(range.duration, equals(Duration.zero));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should create a range across ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            expect(range.start, equals(dstDate(day, days: -1, hour: 12)));
            expect(range.end, equals(dstDate(day, days: 1, hour: 12)));
          });
        }
      });
    });

    group('DateTimeInterval.day', () {
      group('local dates', () {
        test('should create range for whole day', () {
          final date = DateTime(2023, 6, 15, 14, 30);
          final range = DateTimeInterval.day(date);

          expect(range.start, equals(date.startOfDay));
          expect(range.end, equals(date.endOfDay));
        });

        test('should create range for today', () {
          final now = DateTime(2024, 1, 15, 23, 59, 59, 999, 999);
          withClock(Clock.fixed(now), () {
            final range = DateTimeInterval.today();

            expect(range.start, equals(now.startOfDay));
            expect(range.end, equals(now.endOfDay));
          });
        });

        test('should create range for today from a fixed clock', () {
          withClock(Clock.fixed(DateTime(2024, 1, 15, 10, 30)), () {
            final range = DateTimeInterval.today();

            expect(range.start, equals(DateTime(2024, 1, 15)));
            expect(range.end, equals(DateTime(2024, 1, 15).endOfDay));
          });
        });

        test('should create range for the local day from a UTC clock', () {
          // 23:30 UTC is 00:30 of the next day in Europe/Rome (UTC+1)
          withClock(Clock.fixed(DateTime.utc(2024, 1, 15, 23, 30)), () {
            final range = DateTimeInterval.today();

            expect(range.start.isUtc, isFalse);
            expect(range.start, equals(DateTime(2024, 1, 16)));
            expect(range.end, equals(DateTime(2024, 1, 16).endOfDay));
          });
        });
      });

      group('UTC and local dates', () {
        test('should cover the UTC day of a UTC date', () {
          final range = DateTimeInterval.day(DateTime.utc(2023, 6, 15, 14, 30));

          expect(range.start, equals(DateTime.utc(2023, 6, 15)));
          expect(
            range.end,
            equals(DateTime.utc(2023, 6, 15, 23, 59, 59, 999, 999)),
          );
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should cover the whole day on ${dstName(day)}', () {
            final range = DateTimeInterval.day(dstDate(day, hour: 12));

            expect(range.start, equals(dstDate(day)));
            expect(range.end, equals(dstDate(day, days: 1).subtract(_micro)));
            expect(range.isSingleDay, isTrue);
          });
        }
      });
    });

    group('DateTimeInterval.fromJson', () {
      group('local dates', () {
        test('should create DateTimeInterval from JSON', () {
          final json = {
            'start': '2023-06-01T10:00:00.000',
            'end': '2023-06-05T15:30:00.000',
          };
          final range = DateTimeInterval.fromJson(json);

          expect(range.start, equals(DateTime.parse(json['start']!)));
          expect(range.end, equals(DateTime.parse(json['end']!)));
        });
      });

      group('UTC and local dates', () {
        test('should read UTC dates', () {
          final range = DateTimeInterval.fromJson(const {
            'start': '2023-06-01T10:00:00.000Z',
            'end': '2023-06-05T15:30:00.000',
          });

          expect(range.start, equals(utcStart));
          expect(range.end, equals(end));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should roundtrip a range across ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            expect(DateTimeInterval.fromJson(range.toJson()), equals(range));
          });
        }
      });
    });

    group('copyWith', () {
      group('local dates', () {
        test('should copy with new start', () {
          final range = DateTimeInterval(start: start, end: end);
          final newStart = DateTime(2023, 5, 28);
          final copied = range.copyWith(start: newStart);

          expect(copied.start, equals(newStart));
          expect(copied.end, equals(end));
        });

        test('should copy with new end', () {
          final range = DateTimeInterval(start: start, end: end);
          final newEnd = DateTime(2023, 6, 10);
          final copied = range.copyWith(end: newEnd);

          expect(copied.start, equals(start));
          expect(copied.end, equals(newEnd));
        });

        test('should copy with no changes', () {
          final range = DateTimeInterval(start: start, end: end);
          final copied = range.copyWith();

          expect(copied, equals(range));
        });
      });

      group('UTC and local dates', () {
        test('should copy with a UTC start', () {
          final range = DateTimeInterval(start: start, end: end);
          final copied = range.copyWith(start: utcStart);

          expect(copied.start, equals(utcStart));
          expect(copied.end, equals(end));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should copy with an end after ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, days: -1, hour: 12),
            );
            final copied = range.copyWith(end: dstDate(day, days: 1));

            expect(copied.start, equals(dstDate(day, days: -1)));
            expect(copied.end, equals(dstDate(day, days: 1)));
          });
        }
      });
    });

    group('includes', () {
      group('local dates', () {
        test('should include date within range', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(DateTime(2023, 6, 3, 12)), isTrue);
        });

        test('should include start date', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(start), isTrue);
        });

        test('should include end date', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(end), isTrue);
        });

        test('should not include date before range', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(DateTime(2023, 5, 30)), isFalse);
        });

        test('should not include date after range', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(DateTime(2023, 6, 10)), isFalse);
        });
      });

      group('UTC and local dates', () {
        test('should compare the date with the range as instants', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.includes(start.toUtc()), isTrue);
          expect(range.includes(end.toUtc()), isTrue);
          expect(range.includes(DateTime(2023, 6, 3, 12).toUtc()), isTrue);
          expect(range.includes(start.toUtc().subtract(_micro)), isFalse);
          expect(range.includes(end.toUtc().add(_micro)), isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should include the dates of ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            for (final hour in [0, 3, 12, 23]) {
              expect(
                range.includes(dstDate(day, hour: hour)),
                isTrue,
                reason: '$hour',
              );
            }
            expect(range.includes(dstDate(day, days: 1, hour: 13)), isFalse);
            expect(range.includes(dstDate(day, days: -1, hour: 11)), isFalse);
          });
        }
      });
    });

    group('cross', () {
      group('local dates', () {
        test('should detect cross when ranges overlap at start', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 8),
          );

          expect(range1.cross(range2), isTrue);
          expect(range2.cross(range1), isTrue);
        });

        test('should detect cross when ranges overlap at end', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6, 5),
            end: DateTime(2023, 6, 10),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 7),
          );

          expect(range1.cross(range2), isTrue);
          expect(range2.cross(range1), isTrue);
        });

        test('should not detect cross when ranges do not overlap', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6, 10),
            end: DateTime(2023, 6, 15),
          );

          expect(range1.cross(range2), isFalse);
          expect(range2.cross(range1), isFalse);
        });

        test('should detect cross when ranges are identical', () {
          final range1 = DateTimeInterval(start: start, end: end);
          final range2 = DateTimeInterval(start: start, end: end);

          expect(range1.cross(range2), isTrue);
        });

        test('should detect cross when one range contains the other', () {
          final inner = DateTimeInterval(
            start: DateTime(2023, 6, 10),
            end: DateTime(2023, 6, 12),
          );
          final outer = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 30),
          );

          expect(outer.cross(inner), isTrue);
          expect(inner.cross(outer), isTrue);
        });
      });

      group('UTC and local dates', () {
        test('should compare UTC and local ranges as instants', () {
          final local = DateTimeInterval(start: start, end: end);
          final touching = DateTimeInterval(
            start: end.toUtc(),
            end: end.toUtc().add(const Duration(hours: 1)),
          );
          final after = DateTimeInterval(
            start: end.toUtc().add(_micro),
            end: end.toUtc().add(const Duration(hours: 1)),
          );

          expect(local.cross(touching), isTrue);
          expect(touching.cross(local), isTrue);
          expect(local.cross(after), isFalse);
          expect(after.cross(local), isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should detect ranges that meet across ${dstName(day)}', () {
            final before = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, hour: 12),
            );
            final after = DateTimeInterval(
              start: dstDate(day, hour: 12),
              end: dstDate(day, days: 1),
            );
            final later = DateTimeInterval(
              start: dstDate(day, hour: 13),
              end: dstDate(day, days: 1),
            );

            expect(before.cross(after), isTrue);
            expect(before.cross(later), isFalse);
          });
        }
      });
    });

    group('merge', () {
      group('local dates', () {
        test('should merge ranges', () {
          final range1 = DateTimeInterval(
            start: DateTimeHelper.named(year: 2023, month: 6, day: 1),
            end: DateTimeHelper.named(year: 2023, month: 6, day: 7),
          );
          final range2 = DateTimeInterval(
            start: DateTimeHelper.named(year: 2023, month: 5, day: 30),
            end: DateTimeHelper.named(year: 2023, month: 6, day: 3),
          );
          final merged = range1.merge(range2);
          expect(
            merged,
            equals(
              DateTimeInterval(
                start: DateTimeHelper.named(year: 2023, month: 5, day: 30),
                end: DateTimeHelper.named(year: 2023, month: 6, day: 7),
              ),
            ),
          );
        });
      });

      group('UTC and local dates', () {
        test('should keep the earliest start and the latest end', () {
          final local = DateTimeInterval(start: start, end: end);
          final utc = DateTimeInterval(
            start: start.toUtc().subtract(const Duration(hours: 1)),
            end: end.toUtc().subtract(const Duration(hours: 1)),
          );
          final merged = local.merge(utc);

          expect(merged.start, equals(utc.start));
          expect(merged.end, equals(local.end));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should merge ranges across ${dstName(day)}', () {
            final before = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, hour: 12),
            );
            final after = DateTimeInterval(
              start: dstDate(day, hour: 6),
              end: dstDate(day, days: 1),
            );

            expect(
              before.merge(after),
              equals(
                DateTimeInterval(
                  start: dstDate(day, days: -1),
                  end: dstDate(day, days: 1),
                ),
              ),
            );
          });
        }
      });
    });

    group('contains', () {
      group('local dates', () {
        test('should contain smaller range within', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 10),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 7),
          );

          expect(range1.contains(range2), isTrue);
          expect(range2.contains(range1), isFalse);
        });

        test('should not contain overlapping range', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 8),
          );

          expect(range1.contains(range2), isFalse);
          expect(range2.contains(range1), isFalse);
        });

        test('should contain identical range', () {
          final range1 = DateTimeInterval(start: start, end: end);
          final range2 = DateTimeInterval(start: start, end: end);

          expect(range1.contains(range2), isTrue);
        });

        test('should not contain non-overlapping range', () {
          final range1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final range2 = DateTimeInterval(
            start: DateTime(2023, 6, 10),
            end: DateTime(2023, 6, 15),
          );

          expect(range1.contains(range2), isFalse);
        });
      });

      group('UTC and local dates', () {
        test('should contain the same range in UTC', () {
          final local = DateTimeInterval(start: start, end: end);
          final utc = DateTimeInterval(start: start.toUtc(), end: end.toUtc());

          expect(local.contains(utc), isTrue);
          expect(utc.contains(local), isTrue);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should contain the day of ${dstName(day)}', () {
            final around = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, days: 1),
            );

            expect(around.contains(DateTimeInterval.day(dstDate(day))), isTrue);
            expect(
              DateTimeInterval.day(dstDate(day)).contains(around),
              isFalse,
            );
          });
        }
      });
    });

    group('duration', () {
      group('local dates', () {
        test('should calculate correct duration', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.duration, equals(end.difference(start)));
        });

        test('should handle zero duration', () {
          final range = DateTimeInterval(start: start, end: start);

          expect(range.duration, equals(Duration.zero));
        });
      });

      group('UTC and local dates', () {
        test('should measure the time between the instants', () {
          final range = DateTimeInterval(
            start: utcStart,
            end: utcStart.add(const Duration(hours: 5)).toLocal(),
          );

          expect(range.duration, equals(const Duration(hours: 5)));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should measure the real length of ${dstName(day)}', () {
            final start = dstDate(day);
            final end = dstDate(day, days: 1);
            final range = DateTimeInterval(start: start, end: end);
            // wall clock time between the dates, minus the change of the
            // time zone offset
            final wallClock = _wallClock(end).difference(_wallClock(start));
            final offsetChange = end.timeZoneOffset - start.timeZoneOffset;

            expect(range.duration, equals(wallClock - offsetChange));
          });
        }
      });
    });

    group('step', () {
      group('local dates', () {
        test('should generate correct steps', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final steps = range.step(const Duration(days: 2)).toList();

          expect(steps.length, equals(3));
          expect(steps[0], equals(DateTime(2023, 6)));
          expect(steps[1], equals(DateTime(2023, 6, 3)));
          expect(steps[2], equals(DateTime(2023, 6, 5)));
        });

        test('should handle step larger than range', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 2),
          );
          final steps = range.step(const Duration(days: 5)).toList();

          expect(steps.length, equals(1));
          expect(steps[0], equals(DateTime(2023, 6)));
        });

        test('should throw ArgumentError for zero step', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(() => range.step(Duration.zero), throwsArgumentError);
        });

        test('should throw ArgumentError for negative step', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(
            () => range.step(const Duration(days: -1)),
            throwsArgumentError,
          );
        });

        test('should not exceed end date', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3, 12),
          );
          final steps = range.step(const Duration(days: 1)).toList();

          expect(steps.length, equals(3));
          expect(
            steps.last.isBefore(range.end) ||
                steps.last.isAtSameMomentAs(range.end),
            isTrue,
          );
        });
      });

      group('UTC and local dates', () {
        test('should step from a UTC start in UTC', () {
          final range = DateTimeInterval(
            start: DateTime.utc(2023, 6),
            end: DateTime.utc(2023, 6, 3).toLocal(),
          );
          final steps = range.step(const Duration(days: 1)).toList();

          expect(
            steps,
            equals([
              DateTime.utc(2023, 6),
              DateTime.utc(2023, 6, 2),
              DateTime.utc(2023, 6, 3),
            ]),
          );
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should step by exact durations across ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day),
              end: dstDate(day, days: 1),
            );
            final steps = range.step(const Duration(hours: 1)).toList();

            expect(steps.length, equals(range.duration.inHours + 1));
            for (var i = 1; i < steps.length; i++) {
              expect(
                steps[i].difference(steps[i - 1]),
                equals(const Duration(hours: 1)),
              );
            }
          });
        }
      });
    });

    group('dates', () {
      group('local dates', () {
        test('should generate all dates in range', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3),
          );
          final dates = range.dates.toList();

          expect(dates.length, equals(3));
          expect(dates[0], equals(DateTime(2023, 6)));
          expect(dates[1], equals(DateTime(2023, 6, 2)));
          expect(dates[2], equals(DateTime(2023, 6, 3)));
        });

        test('should handle single day range', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6),
          );
          final dates = range.dates.toList();

          expect(dates.length, equals(1));
          expect(dates[0], equals(DateTime(2023, 6)));
        });
      });

      group('UTC and local dates', () {
        test('should return the UTC days of a UTC start', () {
          final range = DateTimeInterval(
            start: DateTime.utc(2023, 6, 1, 10),
            end: DateTime.utc(2023, 6, 3, 10).toLocal(),
          );

          expect(
            range.dates.toList(),
            equals([
              DateTime.utc(2023, 6, 1, 10),
              DateTime.utc(2023, 6, 2, 10),
              DateTime.utc(2023, 6, 3, 10),
            ]),
          );
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should return each calendar day once on ${dstName(day)}', () {
            final range = DateTimeInterval(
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

          test('should keep the time of start on ${dstName(day)}', () {
            final range = DateTimeInterval(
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
        }
      });
    });

    group('calendarStep', () {
      group('local dates', () {
        test('monthly from January 31 does not accumulate the clamp', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 1, 31),
            end: DateTime(2023, 12, 31),
          );

          expect(
            range.calendarStep(IsoDuration(months: 1)).toList(),
            equals([
              DateTime(2023, 1, 31),
              DateTime(2023, 2, 28),
              DateTime(2023, 3, 31),
              DateTime(2023, 4, 30),
              DateTime(2023, 5, 31),
              DateTime(2023, 6, 30),
              DateTime(2023, 7, 31),
              DateTime(2023, 8, 31),
              DateTime(2023, 9, 30),
              DateTime(2023, 10, 31),
              DateTime(2023, 11, 30),
              DateTime(2023, 12, 31),
            ]),
          );
        });

        test('P1D gives the same dates as dates', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6, 1, 10),
            end: DateTime(2023, 6, 5, 15, 30),
          );
          final dates = range.calendarStep(IsoDuration(days: 1)).toList();

          expect(dates, equals(range.dates.toList()));
          expect(dates.length, equals(5));
        });

        test('P1DT12H adds a calendar day and 12 hours', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 6),
          );

          expect(
            range.calendarStep(IsoDuration(days: 1, hours: 12)).toList(),
            equals([
              DateTime(2023, 6),
              DateTime(2023, 6, 2, 12),
              DateTime(2023, 6, 4),
              DateTime(2023, 6, 5, 12),
            ]),
          );
        });

        test('stops at the last date before end', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 20),
          );

          expect(
            range.calendarStep(IsoDuration(weeks: 1)).toList(),
            equals([
              DateTime(2023, 6),
              DateTime(2023, 6, 8),
              DateTime(2023, 6, 15),
            ]),
          );
        });

        test('is lazy', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(9999, 12, 31),
          );

          expect(
            range.calendarStep(IsoDuration(days: 1)).take(2).toList(),
            equals([DateTime(2023, 6), DateTime(2023, 6, 2)]),
          );
        });

        group('bounds', () {
          final from = DateTime(2023, 6);
          final to = DateTime(2023, 6, 3);
          final step = IsoDuration(days: 1);

          test('[) skips end', () {
            final range = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.closedOpen,
            );

            expect(
              range.calendarStep(step).toList(),
              equals([DateTime(2023, 6), DateTime(2023, 6, 2)]),
            );
          });

          test('(] skips start', () {
            final range = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.openClosed,
            );

            expect(
              range.calendarStep(step).toList(),
              equals([DateTime(2023, 6, 2), DateTime(2023, 6, 3)]),
            );
          });

          test('() skips start and end', () {
            final range = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.open,
            );

            expect(
              range.calendarStep(step).toList(),
              equals([DateTime(2023, 6, 2)]),
            );
          });

          test('[) keeps a date before an end not on the grid', () {
            final range = DateTimeInterval(
              start: from,
              end: DateTime(2023, 6, 3, 1),
              bounds: IntervalBounds.closedOpen,
            );

            expect(range.calendarStep(step).toList().length, equals(3));
          });

          test('an empty range gives no date', () {
            for (final bounds in [
              IntervalBounds.closedOpen,
              IntervalBounds.openClosed,
              IntervalBounds.open,
            ]) {
              final range = DateTimeInterval(
                start: from,
                end: from,
                bounds: bounds,
              );

              expect(range.isEmpty, isTrue);
              expect(range.calendarStep(step), isEmpty);
            }
          });

          test('[a, a] gives a single date', () {
            final range = DateTimeInterval(start: from, end: from);

            expect(range.calendarStep(step).toList(), equals([from]));
          });
        });

        group('invalid step', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3),
          );

          test('zero throws ArgumentError', () {
            expect(
              () => range.calendarStep(IsoDuration()),
              throwsArgumentError,
            );
          });

          test('negative throws ArgumentError', () {
            expect(
              () => range.calendarStep(IsoDuration(days: -1)),
              throwsArgumentError,
            );
            expect(
              () => range.calendarStep(IsoDuration.parse('-P1M')),
              throwsArgumentError,
            );
          });

          test('mixed signs throw ArgumentError', () {
            expect(
              () => range.calendarStep(IsoDuration(months: 1, days: -1)),
              throwsArgumentError,
            );
          });

          test('throws before the iteration', () {
            expect(
              () => range.calendarStep(IsoDuration()),
              throwsA(
                isA<ArgumentError>().having((e) => e.name, 'name', 'step'),
              ),
            );
          });
        });
      });

      group('UTC and local dates', () {
        test('a UTC start gives UTC dates', () {
          final range = DateTimeInterval(
            start: DateTime.utc(2023, 1, 31, 10),
            end: DateTime.utc(2023, 4, 30, 10).toLocal(),
          );
          final dates = range.calendarStep(IsoDuration(months: 1)).toList();

          expect(
            dates,
            equals([
              DateTime.utc(2023, 1, 31, 10),
              DateTime.utc(2023, 2, 28, 10),
              DateTime.utc(2023, 3, 31, 10),
              DateTime.utc(2023, 4, 30, 10),
            ]),
          );
          expect(dates.every((date) => date.isUtc), isTrue);
        });

        test('a UTC end excluded at the same instant is skipped', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6, 1, 12),
            end: DateTime(2023, 6, 3, 12).toUtc(),
            bounds: IntervalBounds.closedOpen,
          );

          expect(
            range.calendarStep(IsoDuration(days: 1)).toList(),
            equals([DateTime(2023, 6, 1, 12), DateTime(2023, 6, 2, 12)]),
          );
        });
      });

      group('daylight saving changes', () {
        test('weekly P1W keeps 14:30 across both changes in Rome', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 3, 20, 14, 30),
            end: DateTime(2023, 11, 6, 14, 30),
          );
          final dates = range.calendarStep(IsoDuration(weeks: 1)).toList();

          expect(dates.first, equals(DateTime(2023, 3, 20, 14, 30)));
          expect(dates.last, equals(DateTime(2023, 11, 6, 14, 30)));
          // 33 weeks from 2023-03-20 to 2023-11-06
          expect(dates.length, equals(34));
          for (final date in dates) {
            expect(date.hour, equals(14));
            expect(date.minute, equals(30));
            expect(date.weekday, equals(DateTime.monday));
          }
          expect(dates, contains(DateTime(2023, 3, 27, 14, 30)));
          expect(dates, contains(DateTime(2023, 10, 30, 14, 30)));
        });

        for (final day in kDaylightSavingDays) {
          test('P1D keeps the time of start on ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 10),
              end: dstDate(day, days: 1, hour: 10),
            );

            expect(
              range.calendarStep(IsoDuration(days: 1)).toList(),
              equals([
                for (var days = -1; days <= 1; days++)
                  dstDate(day, days: days, hour: 10),
              ]),
            );
          });
        }
      });
    });

    group('isSingleDay and isMultiDay', () {
      group('local dates', () {
        test('should be multi-day for a range over several days', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );

          expect(range.isMultiDay, isTrue);
          expect(range.isSingleDay, isFalse);
        });

        test('should be single day for a range within a day', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6, 1, 10),
            end: DateTime(2023, 6, 1, 15),
          );

          expect(range.isMultiDay, isFalse);
          expect(range.isSingleDay, isTrue);
        });
      });

      group('UTC and local dates', () {
        test('should compare a UTC start and a local end in the same zone', () {
          final range = DateTimeInterval(
            start: DateTime.utc(2024, 6, 15, 8),
            end: DateTime.utc(2024, 6, 15, 18).toLocal(),
          );

          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should be single day within ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day),
              end: dstDate(day, hour: 23, minute: 59),
            );

            expect(range.isSingleDay, isTrue);
            expect(range.isMultiDay, isFalse);
          });

          test('should be multi-day across ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, hour: 23),
              end: dstDate(day, days: 1, minute: 30),
            );

            expect(range.isSingleDay, isFalse);
            expect(range.isMultiDay, isTrue);
          });
        }
      });

      group('bounds', () {
        final midnight = DateTime(2023, 6);
        final nextMidnight = DateTime(2023, 6, 2);

        test('should be single day for [00:00, next 00:00)', () {
          final range = DateTimeInterval(
            start: midnight,
            end: nextMidnight,
            bounds: IntervalBounds.closedOpen,
          );

          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
        });

        test('should be multi-day for [00:00, next 00:00]', () {
          final range = DateTimeInterval(start: midnight, end: nextMidnight);

          expect(range.isSingleDay, isFalse);
          expect(range.isMultiDay, isTrue);
        });

        test('should be single day for (previous 23:59:59.999999, 23:00]', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: DateTime(2023, 6, 1, 23),
            bounds: IntervalBounds.openClosed,
          );

          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
          expect(
            range.copyWith(bounds: IntervalBounds.closed).isMultiDay,
            isTrue,
          );
        });

        test('should exclude both ends of an open range', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: nextMidnight,
            bounds: IntervalBounds.open,
          );

          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
          expect(
            range.copyWith(bounds: IntervalBounds.closedOpen).isMultiDay,
            isTrue,
          );
          expect(
            range.copyWith(bounds: IntervalBounds.openClosed).isMultiDay,
            isTrue,
          );
        });

        test('should be single day for an empty range', () {
          final range = DateTimeInterval(
            start: midnight,
            end: midnight,
            bounds: IntervalBounds.open,
          );

          expect(range.isEmpty, isTrue);
          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
        });

        test('should respect the bounds with UTC dates', () {
          final range = DateTimeInterval(
            start: DateTime.utc(2023, 6),
            end: DateTime.utc(2023, 6, 2),
            bounds: IntervalBounds.closedOpen,
          );

          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
          expect(
            range.copyWith(bounds: IntervalBounds.closed).isMultiDay,
            isTrue,
          );
        });

        test('should be multi-day for an open range over several days', () {
          final range = DateTimeInterval(
            start: midnight,
            end: DateTime(2023, 6, 5),
            bounds: IntervalBounds.open,
          );

          expect(range.isMultiDay, isTrue);
          expect(range.isSingleDay, isFalse);
        });

        test('should be single day for a range with no microsecond', () {
          // (23:59:59.999999, 00:00) includes no date at µs resolution
          final range = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: midnight,
            bounds: IntervalBounds.open,
          );

          expect(range.isEmpty, isFalse);
          expect(range.isSingleDay, isTrue);
          expect(range.isMultiDay, isFalse);
        });
      });
    });

    group('extend', () {
      group('local dates', () {
        test('should extend range with before duration', () {
          final range = DateTimeInterval(start: start, end: end);
          final extended = range.extend(before: const Duration(days: 2));

          expect(
            extended.start,
            equals(start.subtract(const Duration(days: 2))),
          );
          expect(extended.end, equals(end));
        });

        test('should extend range with after duration', () {
          final range = DateTimeInterval(start: start, end: end);
          final extended = range.extend(after: const Duration(days: 3));

          expect(extended.start, equals(start));
          expect(extended.end, equals(end.add(const Duration(days: 3))));
        });

        test('should extend range with both durations', () {
          final range = DateTimeInterval(start: start, end: end);
          final extended = range.extend(
            before: const Duration(days: 1),
            after: const Duration(days: 2),
          );

          expect(
            extended.start,
            equals(start.subtract(const Duration(days: 1))),
          );
          expect(extended.end, equals(end.add(const Duration(days: 2))));
        });

        test('should handle no extension', () {
          final range = DateTimeInterval(start: start, end: end);

          expect(range.extend(), equals(range));
        });
      });

      group('UTC and local dates', () {
        test('should keep the time zone of start and end', () {
          final range = DateTimeInterval(start: utcStart, end: end);
          final extended = range.extend(
            before: const Duration(hours: 1),
            after: const Duration(hours: 1),
          );

          expect(extended.start, equals(DateTime.utc(2023, 6, 1, 9)));
          expect(extended.end, equals(DateTime(2023, 6, 5, 16, 30)));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should extend by exact durations across ${dstName(day)}', () {
            final range = DateTimeInterval(
              start: dstDate(day, hour: 12),
              end: dstDate(day, hour: 12),
            );
            final extended = range.extend(
              before: const Duration(days: 1),
              after: const Duration(days: 1),
            );

            expect(
              range.start.difference(extended.start),
              equals(const Duration(days: 1)),
            );
            expect(
              extended.end.difference(range.end),
              equals(const Duration(days: 1)),
            );
          });
        }
      });
    });

    group('toJson', () {
      group('local dates', () {
        test('should convert DateTimeInterval to JSON', () {
          final range = DateTimeInterval(start: start, end: end);
          final json = range.toJson();

          expect(json['start'], equals(start.toIso8601String()));
          expect(json['end'], equals(end.toIso8601String()));
        });
      });

      group('UTC and local dates', () {
        test('should write UTC dates with Z', () {
          final json = DateTimeInterval(start: utcStart, end: end).toJson();

          expect(json['start'], equals('2023-06-01T10:00:00.000Z'));
          expect(json['end'], equals('2023-06-05T15:30:00.000'));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should write the local times of ${dstName(day)}', () {
            final json = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            ).toJson();

            expect(
              json['start'],
              equals(dstDate(day, days: -1, hour: 12).toIso8601String()),
            );
            expect(
              json['end'],
              equals(dstDate(day, days: 1, hour: 12).toIso8601String()),
            );
          });
        }
      });
    });

    group('equality and hashCode', () {
      group('local dates', () {
        test('should be equal when start and end match', () {
          final range1 = DateTimeInterval(start: start, end: end);
          final range2 = DateTimeInterval(start: start, end: end);

          expect(range1, equals(range2));
          expect(range1.hashCode, equals(range2.hashCode));
        });

        test('should not be equal when start differs', () {
          final range1 = DateTimeInterval(start: start, end: end);
          final range2 = DateTimeInterval(
            start: start.add(const Duration(days: 1)),
            end: end,
          );

          expect(range1, isNot(equals(range2)));
        });

        test('should not be equal when end differs', () {
          final range1 = DateTimeInterval(start: start, end: end);
          final range2 = DateTimeInterval(
            start: start,
            end: end.add(const Duration(days: 1)),
          );

          expect(range1, isNot(equals(range2)));
        });
      });

      group('UTC and local dates', () {
        test('should not be equal to the same instants in UTC', () {
          // DateTime equality also compares isUtc
          final local = DateTimeInterval(start: start, end: end);
          final utc = DateTimeInterval(start: start.toUtc(), end: end.toUtc());

          expect(local, isNot(equals(utc)));
          expect(local.contains(utc) && utc.contains(local), isTrue);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should be equal for the same range on ${dstName(day)}', () {
            DateTimeInterval range() => DateTimeInterval(
                  start: dstDate(day, days: -1, hour: 12),
                  end: dstDate(day, days: 1, hour: 12),
                );

            expect(range(), equals(range()));
            expect(range().hashCode, equals(range().hashCode));
          });
        }
      });
    });

    group('toString', () {
      group('local dates', () {
        test('should format toString correctly', () {
          final range = DateTimeInterval(start: start, end: end);
          final result = range.toString();

          expect(
            result,
            equals('[2023-06-01T10:00:00.000, 2023-06-05T15:30:00.000]'),
          );
        });

        test('should use the math notation for each bounds', () {
          final range = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 7),
          );
          const dates = '2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000';

          expect(
            range.copyWith(bounds: IntervalBounds.closedOpen).toString(),
            equals('[$dates)'),
          );
          expect(
            range.copyWith(bounds: IntervalBounds.openClosed).toString(),
            equals('($dates]'),
          );
          expect(
            range.copyWith(bounds: IntervalBounds.open).toString(),
            equals('($dates)'),
          );
        });
      });

      group('UTC and local dates', () {
        test('should show UTC dates with Z', () {
          final result = DateTimeInterval(start: utcStart, end: end).toString();

          expect(result, contains('2023-06-01T10:00:00.000Z'));
          expect(result, contains('2023-06-05T15:30:00.000'));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should show the local times of ${dstName(day)}', () {
            final range = DateTimeInterval.day(dstDate(day));

            expect(
              range.toString(),
              contains(dstDate(day).toIso8601String()),
            );
          });
        }
      });
    });

    group('bounds', () {
      final a = DateTime(2023, 6);
      final b = DateTime(2023, 6, 5);
      final c = DateTime(2023, 6, 9);

      DateTimeInterval range(
        DateTime start,
        DateTime end, [
        IntervalBounds bounds = IntervalBounds.closed,
      ]) =>
          DateTimeInterval(start: start, end: end, bounds: bounds);

      group('IntervalBounds', () {
        test('should tell whether the start and the end are included', () {
          expect(IntervalBounds.closed.startInclusive, isTrue);
          expect(IntervalBounds.closed.endInclusive, isTrue);
          expect(IntervalBounds.closedOpen.startInclusive, isTrue);
          expect(IntervalBounds.closedOpen.endInclusive, isFalse);
          expect(IntervalBounds.openClosed.startInclusive, isFalse);
          expect(IntervalBounds.openClosed.endInclusive, isTrue);
          expect(IntervalBounds.open.startInclusive, isFalse);
          expect(IntervalBounds.open.endInclusive, isFalse);
        });
      });

      group('constructor', () {
        test('should be closed by default', () {
          final closed = DateTimeInterval(start: a, end: b);

          expect(closed.bounds, IntervalBounds.closed);
          expect(closed.startInclusive, isTrue);
          expect(closed.endInclusive, isTrue);
        });

        test('should expose the inclusion of the bounds', () {
          final openClosed = range(a, b, IntervalBounds.openClosed);

          expect(openClosed.bounds, IntervalBounds.openClosed);
          expect(openClosed.startInclusive, isFalse);
          expect(openClosed.endInclusive, isTrue);
        });

        test('should allow the same instant with any bounds', () {
          for (final bounds in IntervalBounds.values) {
            expect(() => range(a, a, bounds), returnsNormally);
          }
        });

        test('should throw when start is after end, with any bounds', () {
          for (final bounds in IntervalBounds.values) {
            expect(() => range(b, a, bounds), throwsArgumentError);
          }
        });
      });

      group('isEmpty', () {
        test('should be empty only for the same instant not closed', () {
          expect(range(a, a).isEmpty, isFalse);
          expect(range(a, a, IntervalBounds.closedOpen).isEmpty, isTrue);
          expect(range(a, a, IntervalBounds.openClosed).isEmpty, isTrue);
          expect(range(a, a, IntervalBounds.open).isEmpty, isTrue);
        });

        test('should not be empty when start is before end', () {
          for (final bounds in IntervalBounds.values) {
            expect(range(a, b, bounds).isEmpty, isFalse);
          }
        });

        test('should compare UTC and local dates as instants', () {
          expect(
            range(a, a.toUtc(), IntervalBounds.closedOpen).isEmpty,
            isTrue,
          );
          expect(range(a.toUtc(), a).isEmpty, isFalse);
        });
      });

      group('includes', () {
        final inside = DateTime(2023, 6, 3);
        final before = a.subtract(_micro);
        final after = b.add(_micro);

        test('closed [] should include start, end and inside', () {
          final r = range(a, b);

          expect(r.includes(a), isTrue);
          expect(r.includes(b), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(before), isFalse);
          expect(r.includes(after), isFalse);
        });

        test('closedOpen [) should include start and inside, not end', () {
          final r = range(a, b, IntervalBounds.closedOpen);

          expect(r.includes(a), isTrue);
          expect(r.includes(b), isFalse);
          expect(r.includes(b.subtract(_micro)), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(before), isFalse);
        });

        test('openClosed (] should include end and inside, not start', () {
          final r = range(a, b, IntervalBounds.openClosed);

          expect(r.includes(a), isFalse);
          expect(r.includes(a.add(_micro)), isTrue);
          expect(r.includes(b), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(after), isFalse);
        });

        test('open () should include inside, not start and end', () {
          final r = range(a, b, IntervalBounds.open);

          expect(r.includes(a), isFalse);
          expect(r.includes(b), isFalse);
          expect(r.includes(inside), isTrue);
          expect(r.includes(a.add(_micro)), isTrue);
          expect(r.includes(b.subtract(_micro)), isTrue);
        });

        test('an empty range should include nothing', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            final empty = range(a, a, bounds);

            expect(empty.includes(a), isFalse);
            expect(empty.includes(before), isFalse);
            expect(empty.includes(a.add(_micro)), isFalse);
          }
        });

        test('a closed range of one instant should include it', () {
          expect(range(a, a).includes(a), isTrue);
        });

        test('should compare UTC and local dates as instants', () {
          final r = range(a, b, IntervalBounds.closedOpen);

          expect(r.includes(a.toUtc()), isTrue);
          expect(r.includes(b.toUtc()), isFalse);
          expect(
            range(a.toUtc(), b.toUtc(), IntervalBounds.openClosed).includes(a),
            isFalse,
          );
        });

        for (final day in kDaylightSavingDays) {
          test('should respect the bounds across ${dstName(day)}', () {
            final r = range(
              dstDate(day, days: -1, hour: 12),
              dstDate(day, days: 1, hour: 12),
              IntervalBounds.open,
            );

            expect(r.includes(dstDate(day, hour: 12)), isTrue);
            expect(r.includes(dstDate(day, days: -1, hour: 12)), isFalse);
            expect(r.includes(dstDate(day, days: 1, hour: 12)), isFalse);
          });
        }
      });

      group('cross', () {
        void expectCross(
          DateTimeInterval x,
          DateTimeInterval y,
          Matcher matcher,
        ) {
          expect(x.cross(y), matcher);
          expect(y.cross(x), matcher);
        }

        test('[a, b) should not cross the adjacent [b, c]', () {
          expectCross(
            range(a, b, IntervalBounds.closedOpen),
            range(b, c),
            isFalse,
          );
        });

        test('[a, b] should cross the adjacent [b, c] at b', () {
          expectCross(range(a, b), range(b, c), isTrue);
        });

        test('[a, b] should not cross the adjacent (b, c]', () {
          expectCross(
            range(a, b),
            range(b, c, IntervalBounds.openClosed),
            isFalse,
          );
        });

        test('(a, b) should not cross the adjacent (b, c)', () {
          expectCross(
            range(a, b, IntervalBounds.open),
            range(b, c, IntervalBounds.open),
            isFalse,
          );
        });

        test('should cross when the ranges overlap, with any bounds', () {
          for (final x in IntervalBounds.values) {
            for (final y in IntervalBounds.values) {
              expectCross(range(a, c, x), range(b, c, y), isTrue);
            }
          }
        });

        test('a one-instant range should cross on a shared start', () {
          expectCross(range(a, a), range(a, b), isTrue);
          expectCross(
            range(a, a),
            range(a, b, IntervalBounds.openClosed),
            isFalse,
          );
        });

        test('a one-instant range should cross on a shared end', () {
          expectCross(range(b, b), range(a, b), isTrue);
          expectCross(
            range(b, b),
            range(a, b, IntervalBounds.closedOpen),
            isFalse,
          );
        });

        test('should cross ranges with the same start and end', () {
          expectCross(
            range(a, b, IntervalBounds.open),
            range(a, b),
            isTrue,
          );
        });

        test('an empty range should cross nothing', () {
          final empty = range(b, b, IntervalBounds.closedOpen);

          expectCross(empty, range(a, c), isFalse);
          expectCross(empty, empty, isFalse);
          expectCross(range(a, c), range(b, b, IntervalBounds.open), isFalse);
        });

        test('should compare UTC and local dates as instants', () {
          expectCross(
            range(a, b, IntervalBounds.closedOpen),
            range(b.toUtc(), c.toUtc()),
            isFalse,
          );
          expectCross(range(a, b), range(b.toUtc(), c.toUtc()), isTrue);
        });

        for (final day in kDaylightSavingDays) {
          test('should not cross adjacent half-open days of ${dstName(day)}',
              () {
            final first = range(
              dstDate(day, hour: 12),
              dstDate(day, days: 1, hour: 12),
              IntervalBounds.closedOpen,
            );
            final second = range(
              dstDate(day, days: 1, hour: 12),
              dstDate(day, days: 2, hour: 12),
              IntervalBounds.closedOpen,
            );

            expectCross(first, second, isFalse);
          });
        }
      });

      group('contains', () {
        test('should respect the inclusion of equal endpoints', () {
          final closed = range(a, b);
          final closedOpen = range(a, b, IntervalBounds.closedOpen);
          final openClosed = range(a, b, IntervalBounds.openClosed);
          final open = range(a, b, IntervalBounds.open);

          for (final other in [closed, closedOpen, openClosed, open]) {
            expect(closed.contains(other), isTrue);
            expect(other.contains(open), isTrue);
            expect(other.contains(other), isTrue);
          }

          expect(open.contains(closed), isFalse);
          expect(open.contains(closedOpen), isFalse);
          expect(open.contains(openClosed), isFalse);
          expect(closedOpen.contains(closed), isFalse);
          expect(closedOpen.contains(openClosed), isFalse);
          expect(openClosed.contains(closed), isFalse);
          expect(openClosed.contains(closedOpen), isFalse);
        });

        test('should contain a smaller range with any bounds', () {
          for (final x in IntervalBounds.values) {
            for (final y in IntervalBounds.values) {
              expect(
                range(a, c, x).contains(range(b, b.add(_micro), y)),
                isTrue,
              );
            }
          }
        });

        test('should not contain a range that goes past it', () {
          expect(
            range(a, b, IntervalBounds.open).contains(range(a, c)),
            isFalse,
          );
          expect(
            range(b, c, IntervalBounds.open).contains(range(a, c)),
            isFalse,
          );
        });

        test('should contain an empty range, even outside it', () {
          final outside = c.add(const Duration(days: 10));

          expect(
            range(a, b).contains(range(outside, outside, IntervalBounds.open)),
            isTrue,
          );
          expect(
            range(a, a, IntervalBounds.closedOpen)
                .contains(range(b, b, IntervalBounds.openClosed)),
            isTrue,
          );
        });

        test('an empty range should contain only empty ranges', () {
          final empty = range(a, a, IntervalBounds.closedOpen);

          expect(empty.contains(range(a, a)), isFalse);
          expect(empty.contains(range(a, b)), isFalse);
        });

        test('should compare UTC and local dates as instants', () {
          final local = range(a, b, IntervalBounds.closedOpen);

          expect(
            local.contains(
              range(a.toUtc(), b.toUtc(), IntervalBounds.closedOpen),
            ),
            isTrue,
          );
          expect(local.contains(range(a.toUtc(), b.toUtc())), isFalse);
        });
      });

      group('step', () {
        final nine = DateTime(2023, 6, 1, 9);
        final noon = DateTime(2023, 6, 1, 12);
        const hour = Duration(hours: 1);

        test('closed [] should include start and end', () {
          expect(
            range(nine, noon).step(hour).map((d) => d.hour),
            [9, 10, 11, 12],
          );
        });

        test('closedOpen [) should stop before end', () {
          expect(
            range(nine, noon, IntervalBounds.closedOpen)
                .step(hour)
                .map((d) => d.hour),
            [9, 10, 11],
          );
        });

        test('openClosed (] should skip start', () {
          expect(
            range(nine, noon, IntervalBounds.openClosed)
                .step(hour)
                .map((d) => d.hour),
            [10, 11, 12],
          );
        });

        test('open () should skip start and stop before end', () {
          expect(
            range(nine, noon, IntervalBounds.open)
                .step(hour)
                .map((d) => d.hour),
            [10, 11],
          );
        });

        test('an excluded end should not cut a date before it', () {
          final halfPast = DateTime(2023, 6, 1, 11, 30);

          expect(
            range(nine, halfPast, IntervalBounds.open)
                .step(hour)
                .map((d) => d.hour),
            [10, 11],
          );
        });

        test('an empty range should give no date', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            expect(range(nine, nine, bounds).step(hour), isEmpty);
          }
          expect(range(nine, nine).step(hour), [nine]);
        });

        test('should keep UTC dates and compare the end as an instant', () {
          final dates = range(
            nine.toUtc(),
            noon,
            IntervalBounds.closedOpen,
          ).step(hour).toList();

          expect(dates, hasLength(3));
          expect(dates.every((d) => d.isUtc), isTrue);
          expect(dates.first.isAtSameMomentAs(nine), isTrue);
        });

        for (final day in kDaylightSavingDays) {
          test('should step by exact time across ${dstName(day)}', () {
            final start = dstDate(day, days: -1, hour: 12);
            final end = start.add(const Duration(hours: 48));
            final dates = range(start, end, IntervalBounds.open)
                .step(const Duration(hours: 24))
                .toList();

            expect(dates, hasLength(1));
            expect(
              dates.single.isAtSameMomentAs(
                start.add(const Duration(hours: 24)),
              ),
              isTrue,
            );
          });
        }
      });

      group('dates', () {
        final june1 = DateTime(2023, 6);
        final june4 = DateTime(2023, 6, 4);

        test('closedOpen [) should stop before end', () {
          expect(
            range(june1, june4, IntervalBounds.closedOpen)
                .dates
                .map((d) => d.day),
            [1, 2, 3],
          );
        });

        test('openClosed (] should skip start', () {
          expect(
            range(june1, june4, IntervalBounds.openClosed)
                .dates
                .map((d) => d.day),
            [2, 3, 4],
          );
        });

        test('open () should skip start and stop before end', () {
          expect(
            range(june1, june4, IntervalBounds.open).dates.map((d) => d.day),
            [2, 3],
          );
        });

        test('an excluded end should not cut a date before it', () {
          expect(
            range(june1, DateTime(2023, 6, 4, 12), IntervalBounds.open)
                .dates
                .map((d) => d.day),
            [2, 3, 4],
          );
        });

        test('an empty range should give no date', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            expect(range(june1, june1, bounds).dates, isEmpty);
          }
        });

        test('should keep UTC dates and compare the end as an instant', () {
          final utcJune1 = DateTime.utc(2023, 6);
          final dates = range(
            utcJune1,
            DateTime.utc(2023, 6, 4).toLocal(),
            IntervalBounds.closedOpen,
          ).dates.toList();

          expect(dates, [
            DateTime.utc(2023, 6),
            DateTime.utc(2023, 6, 2),
            DateTime.utc(2023, 6, 3),
          ]);
        });

        for (final day in kDaylightSavingDays) {
          test('should move by calendar days across ${dstName(day)}', () {
            final dates = range(
              dstDate(day, days: -1, hour: 12),
              dstDate(day, days: 2, hour: 12),
              IntervalBounds.open,
            ).dates.toList();

            expect(dates, [
              dstDate(day, hour: 12),
              dstDate(day, days: 1, hour: 12),
            ]);
          });
        }
      });

      group('merge', () {
        test('should keep the bounds of the earliest start and latest end', () {
          expect(
            range(a, b, IntervalBounds.closedOpen)
                .merge(range(b, c, IntervalBounds.openClosed)),
            range(a, c),
          );
          expect(
            range(a, b, IntervalBounds.openClosed)
                .merge(range(b, c, IntervalBounds.closedOpen)),
            range(a, c, IntervalBounds.open),
          );
          expect(
            range(b, c).merge(range(a, b, IntervalBounds.open)),
            range(a, c, IntervalBounds.openClosed),
          );
        });

        test('on the same instant, a bound is included if either is', () {
          expect(
            range(a, b, IntervalBounds.open)
                .merge(range(a, b, IntervalBounds.closedOpen)),
            range(a, b, IntervalBounds.closedOpen),
          );
          expect(
            range(a, b, IntervalBounds.open)
                .merge(range(a, b, IntervalBounds.openClosed)),
            range(a, b, IntervalBounds.openClosed),
          );
          expect(
            range(a, b, IntervalBounds.open)
                .merge(range(a, b, IntervalBounds.open)),
            range(a, b, IntervalBounds.open),
          );
        });

        test('should return the other range if one is empty', () {
          final x = range(a, b, IntervalBounds.open);
          final empty = range(c, c, IntervalBounds.closedOpen);
          final otherEmpty = range(a, a, IntervalBounds.open);

          expect(identical(x.merge(empty), x), isTrue);
          expect(identical(empty.merge(x), x), isTrue);
          expect(identical(empty.merge(otherEmpty), empty), isTrue);
        });

        test('should compare UTC and local dates as instants', () {
          final merged = range(a, b, IntervalBounds.open)
              .merge(range(a.toUtc(), b.toUtc(), IntervalBounds.closedOpen));

          expect(merged.bounds, IntervalBounds.closedOpen);
          expect(merged.start.isAtSameMomentAs(a), isTrue);
          expect(merged.end.isAtSameMomentAs(b), isTrue);
        });
      });

      group('copyWith and extend', () {
        test('copyWith should keep the bounds', () {
          final copy = range(a, b, IntervalBounds.open).copyWith(end: c);

          expect(copy, range(a, c, IntervalBounds.open));
        });

        test('copyWith should change the bounds', () {
          final copy = range(a, b).copyWith(bounds: IntervalBounds.closedOpen);

          expect(copy, range(a, b, IntervalBounds.closedOpen));
        });

        test('copyWith should keep UTC dates', () {
          final copy = range(a.toUtc(), b.toUtc())
              .copyWith(bounds: IntervalBounds.openClosed);

          expect(copy.start.isUtc && copy.end.isUtc, isTrue);
          expect(copy.bounds, IntervalBounds.openClosed);
        });

        test('extend should keep the bounds', () {
          final extended = range(a, a, IntervalBounds.closedOpen)
              .extend(after: const Duration(days: 4));

          expect(extended, range(a, b, IntervalBounds.closedOpen));
          expect(extended.isEmpty, isFalse);
        });
      });

      group('duration and days', () {
        test('duration should not depend on the bounds', () {
          final open = range(a, b, IntervalBounds.open);

          expect(open.duration, range(a, b).duration);
          expect(range(a, a, IntervalBounds.open).duration, Duration.zero);
        });
      });

      group('JSON', () {
        test('toJson should write the bounds name', () {
          expect(
            range(a, b, IntervalBounds.closedOpen).toJson(),
            {
              'start': '2023-06-01T00:00:00.000',
              'end': '2023-06-05T00:00:00.000',
              'bounds': 'closedOpen',
            },
          );
          expect(range(a, b).toJson()['bounds'], 'closed');
        });

        test('should round trip every bounds', () {
          for (final bounds in IntervalBounds.values) {
            final r = range(a, b, bounds);

            expect(DateTimeInterval.fromJson(r.toJson()), r);
          }
        });

        test('should round trip UTC dates and empty ranges', () {
          final utc = range(a.toUtc(), b, IntervalBounds.openClosed);
          final empty = range(a, a, IntervalBounds.open);

          expect(DateTimeInterval.fromJson(utc.toJson()), utc);
          expect(DateTimeInterval.fromJson(empty.toJson()), empty);
          expect(DateTimeInterval.fromJson(empty.toJson()).isEmpty, isTrue);
        });

        test('should read JSON without bounds as closed', () {
          final r = DateTimeInterval.fromJson(const {
            'start': '2023-06-01T00:00:00.000',
            'end': '2023-06-05T00:00:00.000',
          });

          expect(r, range(a, b));
          expect(r.bounds, IntervalBounds.closed);
        });

        test('should throw an ArgumentError for unknown bounds', () {
          expect(
            () => DateTimeInterval.fromJson(const {
              'start': '2023-06-01T00:00:00.000',
              'end': '2023-06-05T00:00:00.000',
              'bounds': 'halfOpen',
            }),
            throwsArgumentError,
          );
        });
      });

      group('equality and hashCode', () {
        test('should compare the bounds', () {
          expect(
            range(a, b, IntervalBounds.open),
            equals(range(a, b, IntervalBounds.open)),
          );
          expect(
            range(a, b, IntervalBounds.open).hashCode,
            range(a, b, IntervalBounds.open).hashCode,
          );
          expect(
            range(a, b, IntervalBounds.open),
            isNot(equals(range(a, b, IntervalBounds.closedOpen))),
          );
          expect(range(a, b), isNot(equals(range(a, b, IntervalBounds.open))));
        });

        test('should not be equal to the same instants in UTC', () {
          expect(
            range(a, b, IntervalBounds.open),
            isNot(equals(range(a.toUtc(), b.toUtc(), IntervalBounds.open))),
          );
        });
      });
    });
  });
}

const _micro = Duration(microseconds: 1);

/// the wall clock time of [date], as a UTC date with the same fields
DateTime _wallClock(DateTime date) => DateTime.utc(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
      date.millisecond,
      date.microsecond,
    );
