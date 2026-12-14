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
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.start, equals(start));
          expect(interval.end, equals(end));
        });

        test('should throw ArgumentError when start is after end', () {
          expect(
            () => DateTimeInterval(start: end, end: start),
            throwsArgumentError,
          );
        });

        test('should allow start equal to end', () {
          final interval = DateTimeInterval(start: start, end: start);

          expect(interval.start, equals(start));
          expect(interval.end, equals(start));
        });
      });

      group('UTC and local dates', () {
        test('should compare start and end as instants', () {
          final interval =
              DateTimeInterval(start: utcStart, end: end.toLocal());

          expect(interval.start, equals(utcStart));
          expect(interval.end, equals(end));
          expect(
            () => DateTimeInterval(start: utcEnd, end: utcStart.toLocal()),
            throwsArgumentError,
          );
        });

        test('should allow the same instant in different time zones', () {
          final interval =
              DateTimeInterval(start: utcStart, end: utcStart.toLocal());

          expect(interval.duration, equals(Duration.zero));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should create an interval across ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            expect(interval.start, equals(dstDate(day, days: -1, hour: 12)));
            expect(interval.end, equals(dstDate(day, days: 1, hour: 12)));
          });
        }
      });
    });

    group('DateTimeInterval.day', () {
      group('local dates', () {
        test('should create interval for whole day', () {
          final date = DateTime(2023, 6, 15, 14, 30);
          final interval = DateTimeInterval.day(date);

          expect(interval.start, equals(date.startOfDay));
          expect(interval.end, equals(date.endOfDay));
        });

        test('should create interval for today', () {
          final now = DateTime(2024, 1, 15, 23, 59, 59, 999, 999);
          withClock(Clock.fixed(now), () {
            final interval = DateTimeInterval.today();

            expect(interval.start, equals(now.startOfDay));
            expect(interval.end, equals(now.endOfDay));
          });
        });

        test('should create interval for today from a fixed clock', () {
          withClock(Clock.fixed(DateTime(2024, 1, 15, 10, 30)), () {
            final interval = DateTimeInterval.today();

            expect(interval.start, equals(DateTime(2024, 1, 15)));
            expect(interval.end, equals(DateTime(2024, 1, 15).endOfDay));
          });
        });

        test('should create interval for the local day from a UTC clock', () {
          // 23:30 UTC is 00:30 of the next day in Europe/Rome (UTC+1)
          withClock(Clock.fixed(DateTime.utc(2024, 1, 15, 23, 30)), () {
            final interval = DateTimeInterval.today();

            expect(interval.start.isUtc, isFalse);
            expect(interval.start, equals(DateTime(2024, 1, 16)));
            expect(interval.end, equals(DateTime(2024, 1, 16).endOfDay));
          });
        });
      });

      group('UTC and local dates', () {
        test('should cover the UTC day of a UTC date', () {
          final interval =
              DateTimeInterval.day(DateTime.utc(2023, 6, 15, 14, 30));

          expect(interval.start, equals(DateTime.utc(2023, 6, 15)));
          expect(
            interval.end,
            equals(DateTime.utc(2023, 6, 15, 23, 59, 59, 999, 999)),
          );
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should cover the whole day on ${dstName(day)}', () {
            final interval = DateTimeInterval.day(dstDate(day, hour: 12));

            expect(interval.start, equals(dstDate(day)));
            expect(
              interval.end,
              equals(dstDate(day, days: 1).subtract(_micro)),
            );
            expect(interval.isSingleDay, isTrue);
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
          final interval = DateTimeInterval.fromJson(json);

          expect(interval.start, equals(DateTime.parse(json['start']!)));
          expect(interval.end, equals(DateTime.parse(json['end']!)));
        });
      });

      group('UTC and local dates', () {
        test('should read UTC dates', () {
          final interval = DateTimeInterval.fromJson(const {
            'start': '2023-06-01T10:00:00.000Z',
            'end': '2023-06-05T15:30:00.000',
          });

          expect(interval.start, equals(utcStart));
          expect(interval.end, equals(end));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should roundtrip an interval across ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            expect(
              DateTimeInterval.fromJson(interval.toJson()),
              equals(interval),
            );
          });
        }
      });
    });

    group('copyWith', () {
      group('local dates', () {
        test('should copy with new start', () {
          final interval = DateTimeInterval(start: start, end: end);
          final newStart = DateTime(2023, 5, 28);
          final copied = interval.copyWith(start: newStart);

          expect(copied.start, equals(newStart));
          expect(copied.end, equals(end));
        });

        test('should copy with new end', () {
          final interval = DateTimeInterval(start: start, end: end);
          final newEnd = DateTime(2023, 6, 10);
          final copied = interval.copyWith(end: newEnd);

          expect(copied.start, equals(start));
          expect(copied.end, equals(newEnd));
        });

        test('should copy with no changes', () {
          final interval = DateTimeInterval(start: start, end: end);
          final copied = interval.copyWith();

          expect(copied, equals(interval));
        });
      });

      group('UTC and local dates', () {
        test('should copy with a UTC start', () {
          final interval = DateTimeInterval(start: start, end: end);
          final copied = interval.copyWith(start: utcStart);

          expect(copied.start, equals(utcStart));
          expect(copied.end, equals(end));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should copy with an end after ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, days: -1, hour: 12),
            );
            final copied = interval.copyWith(end: dstDate(day, days: 1));

            expect(copied.start, equals(dstDate(day, days: -1)));
            expect(copied.end, equals(dstDate(day, days: 1)));
          });
        }
      });
    });

    group('includes', () {
      group('local dates', () {
        test('should include date within interval', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(DateTime(2023, 6, 3, 12)), isTrue);
        });

        test('should include start date', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(start), isTrue);
        });

        test('should include end date', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(end), isTrue);
        });

        test('should not include date before interval', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(DateTime(2023, 5, 30)), isFalse);
        });

        test('should not include date after interval', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(DateTime(2023, 6, 10)), isFalse);
        });
      });

      group('UTC and local dates', () {
        test('should compare the date with the interval as instants', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.includes(start.toUtc()), isTrue);
          expect(interval.includes(end.toUtc()), isTrue);
          expect(interval.includes(DateTime(2023, 6, 3, 12).toUtc()), isTrue);
          expect(interval.includes(start.toUtc().subtract(_micro)), isFalse);
          expect(interval.includes(end.toUtc().add(_micro)), isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should include the dates of ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 12),
              end: dstDate(day, days: 1, hour: 12),
            );

            for (final hour in [0, 3, 12, 23]) {
              expect(
                interval.includes(dstDate(day, hour: hour)),
                isTrue,
                reason: '$hour',
              );
            }
            expect(interval.includes(dstDate(day, days: 1, hour: 13)), isFalse);
            expect(
              interval.includes(dstDate(day, days: -1, hour: 11)),
              isFalse,
            );
          });
        }
      });
    });

    group('cross', () {
      group('local dates', () {
        test('should detect cross when intervals overlap at start', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 8),
          );

          expect(interval1.cross(interval2), isTrue);
          expect(interval2.cross(interval1), isTrue);
        });

        test('should detect cross when intervals overlap at end', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6, 5),
            end: DateTime(2023, 6, 10),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 7),
          );

          expect(interval1.cross(interval2), isTrue);
          expect(interval2.cross(interval1), isTrue);
        });

        test('should not detect cross when intervals do not overlap', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6, 10),
            end: DateTime(2023, 6, 15),
          );

          expect(interval1.cross(interval2), isFalse);
          expect(interval2.cross(interval1), isFalse);
        });

        test('should detect cross when intervals are identical', () {
          final interval1 = DateTimeInterval(start: start, end: end);
          final interval2 = DateTimeInterval(start: start, end: end);

          expect(interval1.cross(interval2), isTrue);
        });

        test('should detect cross when one interval contains the other', () {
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
        test('should compare UTC and local intervals as instants', () {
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
          test('should detect intervals that meet across ${dstName(day)}', () {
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
        test('should merge intervals', () {
          final interval1 = DateTimeInterval(
            start: DateTimeHelper.named(year: 2023, month: 6, day: 1),
            end: DateTimeHelper.named(year: 2023, month: 6, day: 7),
          );
          final interval2 = DateTimeInterval(
            start: DateTimeHelper.named(year: 2023, month: 5, day: 30),
            end: DateTimeHelper.named(year: 2023, month: 6, day: 3),
          );
          final merged = interval1.merge(interval2);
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
          test('should merge intervals across ${dstName(day)}', () {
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
        test('should contain smaller interval within', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 10),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 7),
          );

          expect(interval1.contains(interval2), isTrue);
          expect(interval2.contains(interval1), isFalse);
        });

        test('should not contain overlapping interval', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6, 3),
            end: DateTime(2023, 6, 8),
          );

          expect(interval1.contains(interval2), isFalse);
          expect(interval2.contains(interval1), isFalse);
        });

        test('should contain identical interval', () {
          final interval1 = DateTimeInterval(start: start, end: end);
          final interval2 = DateTimeInterval(start: start, end: end);

          expect(interval1.contains(interval2), isTrue);
        });

        test('should not contain non-overlapping interval', () {
          final interval1 = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final interval2 = DateTimeInterval(
            start: DateTime(2023, 6, 10),
            end: DateTime(2023, 6, 15),
          );

          expect(interval1.contains(interval2), isFalse);
        });
      });

      group('UTC and local dates', () {
        test('should contain the same interval in UTC', () {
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
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.duration, equals(end.difference(start)));
        });

        test('should handle zero duration', () {
          final interval = DateTimeInterval(start: start, end: start);

          expect(interval.duration, equals(Duration.zero));
        });
      });

      group('UTC and local dates', () {
        test('should measure the time between the instants', () {
          final interval = DateTimeInterval(
            start: utcStart,
            end: utcStart.add(const Duration(hours: 5)).toLocal(),
          );

          expect(interval.duration, equals(const Duration(hours: 5)));
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should measure the real length of ${dstName(day)}', () {
            final start = dstDate(day);
            final end = dstDate(day, days: 1);
            final interval = DateTimeInterval(start: start, end: end);
            // wall clock time between the dates, minus the change of the
            // time zone offset
            final wallClock = _wallClock(end).difference(_wallClock(start));
            final offsetChange = end.timeZoneOffset - start.timeZoneOffset;

            expect(interval.duration, equals(wallClock - offsetChange));
          });
        }
      });
    });

    group('step', () {
      group('local dates', () {
        test('should generate correct steps', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );
          final steps = interval.step(const Duration(days: 2)).toList();

          expect(steps.length, equals(3));
          expect(steps[0], equals(DateTime(2023, 6)));
          expect(steps[1], equals(DateTime(2023, 6, 3)));
          expect(steps[2], equals(DateTime(2023, 6, 5)));
        });

        test('should handle step larger than interval', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 2),
          );
          final steps = interval.step(const Duration(days: 5)).toList();

          expect(steps.length, equals(1));
          expect(steps[0], equals(DateTime(2023, 6)));
        });

        test('should throw ArgumentError for zero step', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(() => interval.step(Duration.zero), throwsArgumentError);
        });

        test('should throw ArgumentError for negative step', () {
          final interval = DateTimeInterval(start: start, end: end);

          expect(
            () => interval.step(const Duration(days: -1)),
            throwsArgumentError,
          );
        });

        test('should not exceed end date', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3, 12),
          );
          final steps = interval.step(const Duration(days: 1)).toList();

          expect(steps.length, equals(3));
          expect(
            steps.last.isBefore(interval.end) ||
                steps.last.isAtSameMomentAs(interval.end),
            isTrue,
          );
        });
      });

      group('UTC and local dates', () {
        test('should step from a UTC start in UTC', () {
          final interval = DateTimeInterval(
            start: DateTime.utc(2023, 6),
            end: DateTime.utc(2023, 6, 3).toLocal(),
          );
          final steps = interval.step(const Duration(days: 1)).toList();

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
            final interval = DateTimeInterval(
              start: dstDate(day),
              end: dstDate(day, days: 1),
            );
            final steps = interval.step(const Duration(hours: 1)).toList();

            expect(steps.length, equals(interval.duration.inHours + 1));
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
        test('should generate all dates in interval', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3),
          );
          final dates = interval.dates.toList();

          expect(dates.length, equals(3));
          expect(dates[0], equals(DateTime(2023, 6)));
          expect(dates[1], equals(DateTime(2023, 6, 2)));
          expect(dates[2], equals(DateTime(2023, 6, 3)));
        });

        test('should handle single day interval', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6),
          );
          final dates = interval.dates.toList();

          expect(dates.length, equals(1));
          expect(dates[0], equals(DateTime(2023, 6)));
        });
      });

      group('UTC and local dates', () {
        test('should return the UTC days of a UTC start', () {
          final interval = DateTimeInterval(
            start: DateTime.utc(2023, 6, 1, 10),
            end: DateTime.utc(2023, 6, 3, 10).toLocal(),
          );

          expect(
            interval.dates.toList(),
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
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1),
              end: dstDate(day, days: 2),
            );

            expect(
              interval.dates.toList(),
              equals([
                for (var days = -1; days <= 2; days++) dstDate(day, days: days),
              ]),
            );
          });

          test('should keep the time of start on ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 10),
              end: dstDate(day, days: 1, hour: 10),
            );

            expect(
              interval.dates.toList(),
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
          final interval = DateTimeInterval(
            start: DateTime(2023, 1, 31),
            end: DateTime(2023, 12, 31),
          );

          expect(
            interval.calendarStep(IsoDuration(months: 1)).toList(),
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
          final interval = DateTimeInterval(
            start: DateTime(2023, 6, 1, 10),
            end: DateTime(2023, 6, 5, 15, 30),
          );
          final dates = interval.calendarStep(IsoDuration(days: 1)).toList();

          expect(dates, equals(interval.dates.toList()));
          expect(dates.length, equals(5));
        });

        test('P1DT12H adds a calendar day and 12 hours', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 6),
          );

          expect(
            interval.calendarStep(IsoDuration(days: 1, hours: 12)).toList(),
            equals([
              DateTime(2023, 6),
              DateTime(2023, 6, 2, 12),
              DateTime(2023, 6, 4),
              DateTime(2023, 6, 5, 12),
            ]),
          );
        });

        test('stops at the last date before end', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 20),
          );

          expect(
            interval.calendarStep(IsoDuration(weeks: 1)).toList(),
            equals([
              DateTime(2023, 6),
              DateTime(2023, 6, 8),
              DateTime(2023, 6, 15),
            ]),
          );
        });

        test('is lazy', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(9999, 12, 31),
          );

          expect(
            interval.calendarStep(IsoDuration(days: 1)).take(2).toList(),
            equals([DateTime(2023, 6), DateTime(2023, 6, 2)]),
          );
        });

        group('bounds', () {
          final from = DateTime(2023, 6);
          final to = DateTime(2023, 6, 3);
          final step = IsoDuration(days: 1);

          test('[) skips end', () {
            final interval = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.closedOpen,
            );

            expect(
              interval.calendarStep(step).toList(),
              equals([DateTime(2023, 6), DateTime(2023, 6, 2)]),
            );
          });

          test('(] skips start', () {
            final interval = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.openClosed,
            );

            expect(
              interval.calendarStep(step).toList(),
              equals([DateTime(2023, 6, 2), DateTime(2023, 6, 3)]),
            );
          });

          test('() skips start and end', () {
            final interval = DateTimeInterval(
              start: from,
              end: to,
              bounds: IntervalBounds.open,
            );

            expect(
              interval.calendarStep(step).toList(),
              equals([DateTime(2023, 6, 2)]),
            );
          });

          test('[) keeps a date before an end not on the grid', () {
            final interval = DateTimeInterval(
              start: from,
              end: DateTime(2023, 6, 3, 1),
              bounds: IntervalBounds.closedOpen,
            );

            expect(interval.calendarStep(step).toList().length, equals(3));
          });

          test('an empty interval gives no date', () {
            for (final bounds in [
              IntervalBounds.closedOpen,
              IntervalBounds.openClosed,
              IntervalBounds.open,
            ]) {
              final interval = DateTimeInterval(
                start: from,
                end: from,
                bounds: bounds,
              );

              expect(interval.isEmpty, isTrue);
              expect(interval.calendarStep(step), isEmpty);
            }
          });

          test('[a, a] gives a single date', () {
            final interval = DateTimeInterval(start: from, end: from);

            expect(interval.calendarStep(step).toList(), equals([from]));
          });
        });

        group('invalid step', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 3),
          );

          test('zero throws ArgumentError', () {
            expect(
              () => interval.calendarStep(IsoDuration()),
              throwsArgumentError,
            );
          });

          test('negative throws ArgumentError', () {
            expect(
              () => interval.calendarStep(IsoDuration(days: -1)),
              throwsArgumentError,
            );
            expect(
              () => interval.calendarStep(IsoDuration.parse('-P1M')),
              throwsArgumentError,
            );
          });

          test('mixed signs throw ArgumentError', () {
            expect(
              () => interval.calendarStep(IsoDuration(months: 1, days: -1)),
              throwsArgumentError,
            );
          });

          test('throws before the iteration', () {
            expect(
              () => interval.calendarStep(IsoDuration()),
              throwsA(
                isA<ArgumentError>().having((e) => e.name, 'name', 'step'),
              ),
            );
          });
        });
      });

      group('UTC and local dates', () {
        test('a UTC start gives UTC dates', () {
          final interval = DateTimeInterval(
            start: DateTime.utc(2023, 1, 31, 10),
            end: DateTime.utc(2023, 4, 30, 10).toLocal(),
          );
          final dates = interval.calendarStep(IsoDuration(months: 1)).toList();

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
          final interval = DateTimeInterval(
            start: DateTime(2023, 6, 1, 12),
            end: DateTime(2023, 6, 3, 12).toUtc(),
            bounds: IntervalBounds.closedOpen,
          );

          expect(
            interval.calendarStep(IsoDuration(days: 1)).toList(),
            equals([DateTime(2023, 6, 1, 12), DateTime(2023, 6, 2, 12)]),
          );
        });
      });

      group('daylight saving changes', () {
        test('weekly P1W keeps 14:30 across both changes in Rome', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 3, 20, 14, 30),
            end: DateTime(2023, 11, 6, 14, 30),
          );
          final dates = interval.calendarStep(IsoDuration(weeks: 1)).toList();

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
            final interval = DateTimeInterval(
              start: dstDate(day, days: -1, hour: 10),
              end: dstDate(day, days: 1, hour: 10),
            );

            expect(
              interval.calendarStep(IsoDuration(days: 1)).toList(),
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
        test('should be multi-day for an interval over several days', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 5),
          );

          expect(interval.isMultiDay, isTrue);
          expect(interval.isSingleDay, isFalse);
        });

        test('should be single day for an interval within a day', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6, 1, 10),
            end: DateTime(2023, 6, 1, 15),
          );

          expect(interval.isMultiDay, isFalse);
          expect(interval.isSingleDay, isTrue);
        });
      });

      group('UTC and local dates', () {
        test('should compare a UTC start and a local end in the same zone', () {
          final interval = DateTimeInterval(
            start: DateTime.utc(2024, 6, 15, 8),
            end: DateTime.utc(2024, 6, 15, 18).toLocal(),
          );

          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
        });
      });

      group('daylight saving changes', () {
        for (final day in kDaylightSavingDays) {
          test('should be single day within ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day),
              end: dstDate(day, hour: 23, minute: 59),
            );

            expect(interval.isSingleDay, isTrue);
            expect(interval.isMultiDay, isFalse);
          });

          test('should be multi-day across ${dstName(day)}', () {
            final interval = DateTimeInterval(
              start: dstDate(day, hour: 23),
              end: dstDate(day, days: 1, minute: 30),
            );

            expect(interval.isSingleDay, isFalse);
            expect(interval.isMultiDay, isTrue);
          });
        }
      });

      group('bounds', () {
        final midnight = DateTime(2023, 6);
        final nextMidnight = DateTime(2023, 6, 2);

        test('should be single day for [00:00, next 00:00)', () {
          final interval = DateTimeInterval(
            start: midnight,
            end: nextMidnight,
            bounds: IntervalBounds.closedOpen,
          );

          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
        });

        test('should be multi-day for [00:00, next 00:00]', () {
          final interval = DateTimeInterval(start: midnight, end: nextMidnight);

          expect(interval.isSingleDay, isFalse);
          expect(interval.isMultiDay, isTrue);
        });

        test('should be single day for (previous 23:59:59.999999, 23:00]', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: DateTime(2023, 6, 1, 23),
            bounds: IntervalBounds.openClosed,
          );

          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
          expect(
            interval.copyWith(bounds: IntervalBounds.closed).isMultiDay,
            isTrue,
          );
        });

        test('should exclude both ends of an open interval', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: nextMidnight,
            bounds: IntervalBounds.open,
          );

          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
          expect(
            interval.copyWith(bounds: IntervalBounds.closedOpen).isMultiDay,
            isTrue,
          );
          expect(
            interval.copyWith(bounds: IntervalBounds.openClosed).isMultiDay,
            isTrue,
          );
        });

        test('should be single day for an empty interval', () {
          final interval = DateTimeInterval(
            start: midnight,
            end: midnight,
            bounds: IntervalBounds.open,
          );

          expect(interval.isEmpty, isTrue);
          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
        });

        test('should respect the bounds with UTC dates', () {
          final interval = DateTimeInterval(
            start: DateTime.utc(2023, 6),
            end: DateTime.utc(2023, 6, 2),
            bounds: IntervalBounds.closedOpen,
          );

          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
          expect(
            interval.copyWith(bounds: IntervalBounds.closed).isMultiDay,
            isTrue,
          );
        });

        test('should be multi-day for an open interval over several days', () {
          final interval = DateTimeInterval(
            start: midnight,
            end: DateTime(2023, 6, 5),
            bounds: IntervalBounds.open,
          );

          expect(interval.isMultiDay, isTrue);
          expect(interval.isSingleDay, isFalse);
        });

        test('should be single day for an interval with no microsecond', () {
          // (23:59:59.999999, 00:00) includes no date at µs resolution
          final interval = DateTimeInterval(
            start: DateTime(2023, 5, 31, 23, 59, 59, 999, 999),
            end: midnight,
            bounds: IntervalBounds.open,
          );

          expect(interval.isEmpty, isFalse);
          expect(interval.isSingleDay, isTrue);
          expect(interval.isMultiDay, isFalse);
        });
      });
    });

    group('extend', () {
      group('local dates', () {
        test('should extend interval with before duration', () {
          final interval = DateTimeInterval(start: start, end: end);
          final extended = interval.extend(before: const Duration(days: 2));

          expect(
            extended.start,
            equals(start.subtract(const Duration(days: 2))),
          );
          expect(extended.end, equals(end));
        });

        test('should extend interval with after duration', () {
          final interval = DateTimeInterval(start: start, end: end);
          final extended = interval.extend(after: const Duration(days: 3));

          expect(extended.start, equals(start));
          expect(extended.end, equals(end.add(const Duration(days: 3))));
        });

        test('should extend interval with both durations', () {
          final interval = DateTimeInterval(start: start, end: end);
          final extended = interval.extend(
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
          final interval = DateTimeInterval(start: start, end: end);

          expect(interval.extend(), equals(interval));
        });
      });

      group('UTC and local dates', () {
        test('should keep the time zone of start and end', () {
          final interval = DateTimeInterval(start: utcStart, end: end);
          final extended = interval.extend(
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
            final interval = DateTimeInterval(
              start: dstDate(day, hour: 12),
              end: dstDate(day, hour: 12),
            );
            final extended = interval.extend(
              before: const Duration(days: 1),
              after: const Duration(days: 1),
            );

            expect(
              interval.start.difference(extended.start),
              equals(const Duration(days: 1)),
            );
            expect(
              extended.end.difference(interval.end),
              equals(const Duration(days: 1)),
            );
          });
        }
      });
    });

    group('toJson', () {
      group('local dates', () {
        test('should convert DateTimeInterval to JSON', () {
          final interval = DateTimeInterval(start: start, end: end);
          final json = interval.toJson();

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
          final interval1 = DateTimeInterval(start: start, end: end);
          final interval2 = DateTimeInterval(start: start, end: end);

          expect(interval1, equals(interval2));
          expect(interval1.hashCode, equals(interval2.hashCode));
        });

        test('should not be equal when start differs', () {
          final interval1 = DateTimeInterval(start: start, end: end);
          final interval2 = DateTimeInterval(
            start: start.add(const Duration(days: 1)),
            end: end,
          );

          expect(interval1, isNot(equals(interval2)));
        });

        test('should not be equal when end differs', () {
          final interval1 = DateTimeInterval(start: start, end: end);
          final interval2 = DateTimeInterval(
            start: start,
            end: end.add(const Duration(days: 1)),
          );

          expect(interval1, isNot(equals(interval2)));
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
          test('should be equal for the same interval on ${dstName(day)}', () {
            DateTimeInterval interval() => DateTimeInterval(
                  start: dstDate(day, days: -1, hour: 12),
                  end: dstDate(day, days: 1, hour: 12),
                );

            expect(interval(), equals(interval()));
            expect(interval().hashCode, equals(interval().hashCode));
          });
        }
      });
    });

    group('toString', () {
      group('local dates', () {
        test('should format toString correctly', () {
          final interval = DateTimeInterval(start: start, end: end);
          final result = interval.toString();

          expect(
            result,
            equals('[2023-06-01T10:00:00.000, 2023-06-05T15:30:00.000]'),
          );
        });

        test('should use the math notation for each bounds', () {
          final interval = DateTimeInterval(
            start: DateTime(2023, 6),
            end: DateTime(2023, 6, 7),
          );
          const dates = '2023-06-01T00:00:00.000, 2023-06-07T00:00:00.000';

          expect(
            interval.copyWith(bounds: IntervalBounds.closedOpen).toString(),
            equals('[$dates)'),
          );
          expect(
            interval.copyWith(bounds: IntervalBounds.openClosed).toString(),
            equals('($dates]'),
          );
          expect(
            interval.copyWith(bounds: IntervalBounds.open).toString(),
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
            final interval = DateTimeInterval.day(dstDate(day));

            expect(
              interval.toString(),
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

      DateTimeInterval interval(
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
          final openClosed = interval(a, b, IntervalBounds.openClosed);

          expect(openClosed.bounds, IntervalBounds.openClosed);
          expect(openClosed.startInclusive, isFalse);
          expect(openClosed.endInclusive, isTrue);
        });

        test('should allow the same instant with any bounds', () {
          for (final bounds in IntervalBounds.values) {
            expect(() => interval(a, a, bounds), returnsNormally);
          }
        });

        test('should throw when start is after end, with any bounds', () {
          for (final bounds in IntervalBounds.values) {
            expect(() => interval(b, a, bounds), throwsArgumentError);
          }
        });
      });

      group('isEmpty', () {
        test('should be empty only for the same instant not closed', () {
          expect(interval(a, a).isEmpty, isFalse);
          expect(interval(a, a, IntervalBounds.closedOpen).isEmpty, isTrue);
          expect(interval(a, a, IntervalBounds.openClosed).isEmpty, isTrue);
          expect(interval(a, a, IntervalBounds.open).isEmpty, isTrue);
        });

        test('should not be empty when start is before end', () {
          for (final bounds in IntervalBounds.values) {
            expect(interval(a, b, bounds).isEmpty, isFalse);
          }
        });

        test('should compare UTC and local dates as instants', () {
          expect(
            interval(a, a.toUtc(), IntervalBounds.closedOpen).isEmpty,
            isTrue,
          );
          expect(interval(a.toUtc(), a).isEmpty, isFalse);
        });
      });

      group('includes', () {
        final inside = DateTime(2023, 6, 3);
        final before = a.subtract(_micro);
        final after = b.add(_micro);

        test('closed [] should include start, end and inside', () {
          final r = interval(a, b);

          expect(r.includes(a), isTrue);
          expect(r.includes(b), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(before), isFalse);
          expect(r.includes(after), isFalse);
        });

        test('closedOpen [) should include start and inside, not end', () {
          final r = interval(a, b, IntervalBounds.closedOpen);

          expect(r.includes(a), isTrue);
          expect(r.includes(b), isFalse);
          expect(r.includes(b.subtract(_micro)), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(before), isFalse);
        });

        test('openClosed (] should include end and inside, not start', () {
          final r = interval(a, b, IntervalBounds.openClosed);

          expect(r.includes(a), isFalse);
          expect(r.includes(a.add(_micro)), isTrue);
          expect(r.includes(b), isTrue);
          expect(r.includes(inside), isTrue);
          expect(r.includes(after), isFalse);
        });

        test('open () should include inside, not start and end', () {
          final r = interval(a, b, IntervalBounds.open);

          expect(r.includes(a), isFalse);
          expect(r.includes(b), isFalse);
          expect(r.includes(inside), isTrue);
          expect(r.includes(a.add(_micro)), isTrue);
          expect(r.includes(b.subtract(_micro)), isTrue);
        });

        test('an empty interval should include nothing', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            final empty = interval(a, a, bounds);

            expect(empty.includes(a), isFalse);
            expect(empty.includes(before), isFalse);
            expect(empty.includes(a.add(_micro)), isFalse);
          }
        });

        test('a closed interval of one instant should include it', () {
          expect(interval(a, a).includes(a), isTrue);
        });

        test('should compare UTC and local dates as instants', () {
          final r = interval(a, b, IntervalBounds.closedOpen);

          expect(r.includes(a.toUtc()), isTrue);
          expect(r.includes(b.toUtc()), isFalse);
          expect(
            interval(a.toUtc(), b.toUtc(), IntervalBounds.openClosed)
                .includes(a),
            isFalse,
          );
        });

        for (final day in kDaylightSavingDays) {
          test('should respect the bounds across ${dstName(day)}', () {
            final r = interval(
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
            interval(a, b, IntervalBounds.closedOpen),
            interval(b, c),
            isFalse,
          );
        });

        test('[a, b] should cross the adjacent [b, c] at b', () {
          expectCross(interval(a, b), interval(b, c), isTrue);
        });

        test('[a, b] should not cross the adjacent (b, c]', () {
          expectCross(
            interval(a, b),
            interval(b, c, IntervalBounds.openClosed),
            isFalse,
          );
        });

        test('(a, b) should not cross the adjacent (b, c)', () {
          expectCross(
            interval(a, b, IntervalBounds.open),
            interval(b, c, IntervalBounds.open),
            isFalse,
          );
        });

        test('should cross when the intervals overlap, with any bounds', () {
          for (final x in IntervalBounds.values) {
            for (final y in IntervalBounds.values) {
              expectCross(interval(a, c, x), interval(b, c, y), isTrue);
            }
          }
        });

        test('a one-instant interval should cross on a shared start', () {
          expectCross(interval(a, a), interval(a, b), isTrue);
          expectCross(
            interval(a, a),
            interval(a, b, IntervalBounds.openClosed),
            isFalse,
          );
        });

        test('a one-instant interval should cross on a shared end', () {
          expectCross(interval(b, b), interval(a, b), isTrue);
          expectCross(
            interval(b, b),
            interval(a, b, IntervalBounds.closedOpen),
            isFalse,
          );
        });

        test('should cross intervals with the same start and end', () {
          expectCross(
            interval(a, b, IntervalBounds.open),
            interval(a, b),
            isTrue,
          );
        });

        test('an empty interval should cross nothing', () {
          final empty = interval(b, b, IntervalBounds.closedOpen);

          expectCross(empty, interval(a, c), isFalse);
          expectCross(empty, empty, isFalse);
          expectCross(
            interval(a, c),
            interval(b, b, IntervalBounds.open),
            isFalse,
          );
        });

        test('should compare UTC and local dates as instants', () {
          expectCross(
            interval(a, b, IntervalBounds.closedOpen),
            interval(b.toUtc(), c.toUtc()),
            isFalse,
          );
          expectCross(interval(a, b), interval(b.toUtc(), c.toUtc()), isTrue);
        });

        for (final day in kDaylightSavingDays) {
          test('should not cross adjacent half-open days of ${dstName(day)}',
              () {
            final first = interval(
              dstDate(day, hour: 12),
              dstDate(day, days: 1, hour: 12),
              IntervalBounds.closedOpen,
            );
            final second = interval(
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
          final closed = interval(a, b);
          final closedOpen = interval(a, b, IntervalBounds.closedOpen);
          final openClosed = interval(a, b, IntervalBounds.openClosed);
          final open = interval(a, b, IntervalBounds.open);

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

        test('should contain a smaller interval with any bounds', () {
          for (final x in IntervalBounds.values) {
            for (final y in IntervalBounds.values) {
              expect(
                interval(a, c, x).contains(interval(b, b.add(_micro), y)),
                isTrue,
              );
            }
          }
        });

        test('should not contain an interval that goes past it', () {
          expect(
            interval(a, b, IntervalBounds.open).contains(interval(a, c)),
            isFalse,
          );
          expect(
            interval(b, c, IntervalBounds.open).contains(interval(a, c)),
            isFalse,
          );
        });

        test('should contain an empty interval, even outside it', () {
          final outside = c.add(const Duration(days: 10));

          expect(
            interval(a, b)
                .contains(interval(outside, outside, IntervalBounds.open)),
            isTrue,
          );
          expect(
            interval(a, a, IntervalBounds.closedOpen)
                .contains(interval(b, b, IntervalBounds.openClosed)),
            isTrue,
          );
        });

        test('an empty interval should contain only empty intervals', () {
          final empty = interval(a, a, IntervalBounds.closedOpen);

          expect(empty.contains(interval(a, a)), isFalse);
          expect(empty.contains(interval(a, b)), isFalse);
        });

        test('should compare UTC and local dates as instants', () {
          final local = interval(a, b, IntervalBounds.closedOpen);

          expect(
            local.contains(
              interval(a.toUtc(), b.toUtc(), IntervalBounds.closedOpen),
            ),
            isTrue,
          );
          expect(local.contains(interval(a.toUtc(), b.toUtc())), isFalse);
        });
      });

      group('step', () {
        final nine = DateTime(2023, 6, 1, 9);
        final noon = DateTime(2023, 6, 1, 12);
        const hour = Duration(hours: 1);

        test('closed [] should include start and end', () {
          expect(
            interval(nine, noon).step(hour).map((d) => d.hour),
            [9, 10, 11, 12],
          );
        });

        test('closedOpen [) should stop before end', () {
          expect(
            interval(nine, noon, IntervalBounds.closedOpen)
                .step(hour)
                .map((d) => d.hour),
            [9, 10, 11],
          );
        });

        test('openClosed (] should skip start', () {
          expect(
            interval(nine, noon, IntervalBounds.openClosed)
                .step(hour)
                .map((d) => d.hour),
            [10, 11, 12],
          );
        });

        test('open () should skip start and stop before end', () {
          expect(
            interval(nine, noon, IntervalBounds.open)
                .step(hour)
                .map((d) => d.hour),
            [10, 11],
          );
        });

        test('an excluded end should not cut a date before it', () {
          final halfPast = DateTime(2023, 6, 1, 11, 30);

          expect(
            interval(nine, halfPast, IntervalBounds.open)
                .step(hour)
                .map((d) => d.hour),
            [10, 11],
          );
        });

        test('an empty interval should give no date', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            expect(interval(nine, nine, bounds).step(hour), isEmpty);
          }
          expect(interval(nine, nine).step(hour), [nine]);
        });

        test('should keep UTC dates and compare the end as an instant', () {
          final dates = interval(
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
            final dates = interval(start, end, IntervalBounds.open)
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
            interval(june1, june4, IntervalBounds.closedOpen)
                .dates
                .map((d) => d.day),
            [1, 2, 3],
          );
        });

        test('openClosed (] should skip start', () {
          expect(
            interval(june1, june4, IntervalBounds.openClosed)
                .dates
                .map((d) => d.day),
            [2, 3, 4],
          );
        });

        test('open () should skip start and stop before end', () {
          expect(
            interval(june1, june4, IntervalBounds.open).dates.map((d) => d.day),
            [2, 3],
          );
        });

        test('an excluded end should not cut a date before it', () {
          expect(
            interval(june1, DateTime(2023, 6, 4, 12), IntervalBounds.open)
                .dates
                .map((d) => d.day),
            [2, 3, 4],
          );
        });

        test('an empty interval should give no date', () {
          for (final bounds in [
            IntervalBounds.closedOpen,
            IntervalBounds.openClosed,
            IntervalBounds.open,
          ]) {
            expect(interval(june1, june1, bounds).dates, isEmpty);
          }
        });

        test('should keep UTC dates and compare the end as an instant', () {
          final utcJune1 = DateTime.utc(2023, 6);
          final dates = interval(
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
            final dates = interval(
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
            interval(a, b, IntervalBounds.closedOpen)
                .merge(interval(b, c, IntervalBounds.openClosed)),
            interval(a, c),
          );
          expect(
            interval(a, b, IntervalBounds.openClosed)
                .merge(interval(b, c, IntervalBounds.closedOpen)),
            interval(a, c, IntervalBounds.open),
          );
          expect(
            interval(b, c).merge(interval(a, b, IntervalBounds.open)),
            interval(a, c, IntervalBounds.openClosed),
          );
        });

        test('on the same instant, a bound is included if either is', () {
          expect(
            interval(a, b, IntervalBounds.open)
                .merge(interval(a, b, IntervalBounds.closedOpen)),
            interval(a, b, IntervalBounds.closedOpen),
          );
          expect(
            interval(a, b, IntervalBounds.open)
                .merge(interval(a, b, IntervalBounds.openClosed)),
            interval(a, b, IntervalBounds.openClosed),
          );
          expect(
            interval(a, b, IntervalBounds.open)
                .merge(interval(a, b, IntervalBounds.open)),
            interval(a, b, IntervalBounds.open),
          );
        });

        test('should return the other interval if one is empty', () {
          final x = interval(a, b, IntervalBounds.open);
          final empty = interval(c, c, IntervalBounds.closedOpen);
          final otherEmpty = interval(a, a, IntervalBounds.open);

          expect(identical(x.merge(empty), x), isTrue);
          expect(identical(empty.merge(x), x), isTrue);
          expect(identical(empty.merge(otherEmpty), empty), isTrue);
        });

        test('should compare UTC and local dates as instants', () {
          final merged = interval(a, b, IntervalBounds.open)
              .merge(interval(a.toUtc(), b.toUtc(), IntervalBounds.closedOpen));

          expect(merged.bounds, IntervalBounds.closedOpen);
          expect(merged.start.isAtSameMomentAs(a), isTrue);
          expect(merged.end.isAtSameMomentAs(b), isTrue);
        });
      });

      group('copyWith and extend', () {
        test('copyWith should keep the bounds', () {
          final copy = interval(a, b, IntervalBounds.open).copyWith(end: c);

          expect(copy, interval(a, c, IntervalBounds.open));
        });

        test('copyWith should change the bounds', () {
          final copy =
              interval(a, b).copyWith(bounds: IntervalBounds.closedOpen);

          expect(copy, interval(a, b, IntervalBounds.closedOpen));
        });

        test('copyWith should keep UTC dates', () {
          final copy = interval(a.toUtc(), b.toUtc())
              .copyWith(bounds: IntervalBounds.openClosed);

          expect(copy.start.isUtc && copy.end.isUtc, isTrue);
          expect(copy.bounds, IntervalBounds.openClosed);
        });

        test('extend should keep the bounds', () {
          final extended = interval(a, a, IntervalBounds.closedOpen)
              .extend(after: const Duration(days: 4));

          expect(extended, interval(a, b, IntervalBounds.closedOpen));
          expect(extended.isEmpty, isFalse);
        });
      });

      group('duration and days', () {
        test('duration should not depend on the bounds', () {
          final open = interval(a, b, IntervalBounds.open);

          expect(open.duration, interval(a, b).duration);
          expect(interval(a, a, IntervalBounds.open).duration, Duration.zero);
        });
      });

      group('JSON', () {
        test('toJson should write the bounds name', () {
          expect(
            interval(a, b, IntervalBounds.closedOpen).toJson(),
            {
              'start': '2023-06-01T00:00:00.000',
              'end': '2023-06-05T00:00:00.000',
              'bounds': 'closedOpen',
            },
          );
          expect(interval(a, b).toJson()['bounds'], 'closed');
        });

        test('should round trip every bounds', () {
          for (final bounds in IntervalBounds.values) {
            final r = interval(a, b, bounds);

            expect(DateTimeInterval.fromJson(r.toJson()), r);
          }
        });

        test('should round trip UTC dates and empty intervals', () {
          final utc = interval(a.toUtc(), b, IntervalBounds.openClosed);
          final empty = interval(a, a, IntervalBounds.open);

          expect(DateTimeInterval.fromJson(utc.toJson()), utc);
          expect(DateTimeInterval.fromJson(empty.toJson()), empty);
          expect(DateTimeInterval.fromJson(empty.toJson()).isEmpty, isTrue);
        });

        test('should read JSON without bounds as closed', () {
          final r = DateTimeInterval.fromJson(const {
            'start': '2023-06-01T00:00:00.000',
            'end': '2023-06-05T00:00:00.000',
          });

          expect(r, interval(a, b));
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
            interval(a, b, IntervalBounds.open),
            equals(interval(a, b, IntervalBounds.open)),
          );
          expect(
            interval(a, b, IntervalBounds.open).hashCode,
            interval(a, b, IntervalBounds.open).hashCode,
          );
          expect(
            interval(a, b, IntervalBounds.open),
            isNot(equals(interval(a, b, IntervalBounds.closedOpen))),
          );
          expect(
            interval(a, b),
            isNot(equals(interval(a, b, IntervalBounds.open))),
          );
        });

        test('should not be equal to the same instants in UTC', () {
          expect(
            interval(a, b, IntervalBounds.open),
            isNot(equals(interval(a.toUtc(), b.toUtc(), IntervalBounds.open))),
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
