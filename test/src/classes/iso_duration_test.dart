import 'dart:math';

import 'package:dart_time/dart_time.dart';
import 'package:test/test.dart';

void main() {
  group('IsoDuration', () {
    group('constructor', () {
      test('should create IsoDuration with all parameters', () {
        final duration = IsoDuration(
          years: 1,
          months: 2,
          weeks: 3,
          days: 4,
          hours: 5,
          minutes: 6,
          seconds: 7,
        );

        expect(duration.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.weeks, equals(3));
        expect(duration.days, equals(4));
        expect(duration.hours, equals(5));
        expect(duration.minutes, equals(6));
        expect(duration.seconds, equals(7));
      });
      test('should create IsoDuration with default values', () {
        final duration = IsoDuration();

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(0));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should create IsoDuration with partial parameters', () {
        final duration = IsoDuration(days: 5, hours: 3);

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(5));
        expect(duration.hours, equals(3));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
    });

    group('IsoDuration.parse', () {
      test('should parse basic period duration', () {
        final duration = IsoDuration.parse('P1Y2M3D');

        expect(duration.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(3));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should parse basic time duration', () {
        final duration = IsoDuration.parse('PT4H5M6S');

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(0));
        expect(duration.hours, equals(4));
        expect(duration.minutes, equals(5));
        expect(duration.seconds, equals(6));
      });
      test('should parse combined period and time duration', () {
        final duration = IsoDuration.parse('P1Y2M3DT4H5M6S');

        expect(duration.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(3));
        expect(duration.hours, equals(4));
        expect(duration.minutes, equals(5));
        expect(duration.seconds, equals(6));
      });
      test('should parse weeks duration', () {
        final duration = IsoDuration.parse('P2W');

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(2));
        expect(duration.days, equals(0));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should parse zero duration', () {
        final duration = IsoDuration.parse('P0D');

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(0));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should reject a duration without components', () {
        // ISO 8601: at least one component must be present
        for (final text in ['P', 'PT', '-P', '+P', '-PT']) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test('should parse negative duration', () {
        final duration = IsoDuration.parse('-P1Y2M3DT4H5M6S');

        expect(duration.years, equals(-1));
        expect(duration.months, equals(-2));
        expect(duration.days, equals(-3));
        expect(duration.weeks, equals(0));
        expect(duration.hours, equals(-4));
        expect(duration.minutes, equals(-5));
        expect(duration.seconds, equals(-6));
      });
      test('should parse positive duration with explicit + sign', () {
        final duration = IsoDuration.parse('+P1Y2M3DT4H5M6S');

        expect(duration.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.days, equals(3));
        expect(duration.weeks, equals(0));
        expect(duration.hours, equals(4));
        expect(duration.minutes, equals(5));
        expect(duration.seconds, equals(6));
      });
      test('should parse negative period-only duration', () {
        final duration = IsoDuration.parse('-P2Y6M');

        expect(duration.years, equals(-2));
        expect(duration.months, equals(-6));
        expect(duration.days, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should parse negative time-only duration', () {
        final duration = IsoDuration.parse('-PT5H30M');

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.days, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.hours, equals(-5));
        expect(duration.minutes, equals(-30));
        expect(duration.seconds, equals(0));
      });
      test('should parse negative weeks duration', () {
        final duration = IsoDuration.parse('-P3W');

        expect(duration.years, equals(0));
        expect(duration.months, equals(0));
        expect(duration.days, equals(0));
        expect(duration.weeks, equals(-3));
        expect(duration.hours, equals(0));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
      test('should throw ArgumentError for invalid format', () {
        expect(() => IsoDuration.parse('invalid'), throwsArgumentError);
        expect(
          () => IsoDuration.parse('1Y2M3D'),
          throwsArgumentError,
        ); // Missing P
        expect(
          () => IsoDuration.parse('P1Y2M3D4H5M6S'),
          throwsArgumentError,
        ); // Missing T
        expect(() => IsoDuration.parse(''), throwsArgumentError);
      });
      test('should throw ArgumentError for signed components', () {
        for (final text in ['P-5D', 'PT-5M', 'P+5D', 'PT-0.5S']) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test('should parse a fraction of seconds', () {
        expect(
          IsoDuration.parse('PT0.5S'),
          equals(IsoDuration(milliseconds: 500)),
        );
        expect(
          IsoDuration.parse('PT1,25S'),
          equals(IsoDuration(seconds: 1, milliseconds: 250)),
        );
        expect(
          IsoDuration.parse('PT20.345678S'),
          equals(
            IsoDuration(seconds: 20, milliseconds: 345, microseconds: 678),
          ),
        );
        expect(
          IsoDuration.parse('PT0.000001S'),
          equals(IsoDuration(microseconds: 1)),
        );
      });
      test('should spread a fraction of hours or minutes', () {
        expect(
          IsoDuration.parse('PT1.5H'),
          equals(IsoDuration(hours: 1, minutes: 30)),
        );
        expect(
          IsoDuration.parse('PT0.0001H'),
          equals(IsoDuration(milliseconds: 360)),
        );
        expect(
          IsoDuration.parse('PT1,25M'),
          equals(IsoDuration(minutes: 1, seconds: 15)),
        );
        expect(
          IsoDuration.parse('PT2H0.5M'),
          equals(IsoDuration(hours: 2, seconds: 30)),
        );
        expect(
          IsoDuration.parse('P1DT1H1M1.5S'),
          equals(
            IsoDuration(
              days: 1,
              hours: 1,
              minutes: 1,
              seconds: 1,
              milliseconds: 500,
            ),
          ),
        );
      });
      test('should apply the sign to the fraction', () {
        expect(
          IsoDuration.parse('-PT1.5S'),
          equals(IsoDuration(seconds: -1, milliseconds: -500)),
        );
        expect(
          IsoDuration.parse('-PT1.5H'),
          equals(IsoDuration(hours: -1, minutes: -30)),
        );
        expect(IsoDuration.parse('-PT0.5S').isNegative, isTrue);
      });
      test('should drop the digits below the microsecond', () {
        expect(
          IsoDuration.parse('PT0.123456789S'),
          equals(IsoDuration(milliseconds: 123, microseconds: 456)),
        );
        expect(
          IsoDuration.parse('PT0.0000009S'),
          equals(IsoDuration()),
        );
      });
      test('should reject a fraction that is not allowed', () {
        for (final text in [
          // not hours, minutes or seconds: their length is not fixed
          'P1.5Y',
          'P1.5M',
          'P1.5W',
          'P1.5D',
          'P1,5D',
          // not on the last component
          'PT1.5H30M',
          'PT1.5H1S',
          'PT1.5M30S',
          // malformed
          'PT.5S',
          'PT1.S',
          'PT1..5S',
          'PT1.5.5S',
          'PT1 5S',
          // more than 9 digits
          'PT0.1234567890S',
        ]) {
          expect(
            () => IsoDuration.parse(text),
            throwsArgumentError,
            reason: text,
          );
          expect(IsoDuration.tryParse(text), isNull, reason: text);
        }
      });
      test('should reject designators without digits', () {
        for (final text in [
          'PY',
          'PM',
          'PW',
          'PD',
          'PTH',
          'PTM',
          'PTS',
          'PDT',
          'PYMWDTHMS',
          'P1YM',
          'PT1HS',
        ]) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test('should reject T without a time component', () {
        for (final text in ['P1DT', 'P1Y2M3DT', '-P1WT']) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test('should reject components out of order or repeated', () {
        for (final text in [
          'P1D1Y',
          'P1W1M',
          'PT1S1H',
          'PT1H2Y',
          'P1Y1Y',
          'PT1S1S',
        ]) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test('should reject malformed signs, case and surrounding text', () {
        for (final text in [
          '--P1D',
          '+-P1D',
          'P+1D',
          'p1d',
          'P1d',
          ' P1D',
          'P1D ',
          'P1D\n',
          'P\uFF11D', // fullwidth digit one
        ]) {
          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        }
      });
      test(
        'should reject components too large for an int',
        () {
          const text = 'P99999999999999999999D';

          expect(() => IsoDuration.parse(text), throwsArgumentError);
          expect(IsoDuration.tryParse(text), isNull);
        },
        // on the web integers are not limited to 64 bits
        testOn: 'vm',
      );
      test('should parse valid durations that skip components', () {
        expect(
          IsoDuration.parse('P1Y2D'),
          equals(IsoDuration(years: 1, days: 2)),
        );
        expect(
          IsoDuration.parse('PT1H2S'),
          equals(IsoDuration(hours: 1, seconds: 2)),
        );
        expect(
          IsoDuration.parse('P1M1W1D'),
          equals(IsoDuration(months: 1, weeks: 1, days: 1)),
        );
      });
      test('should parse values above their carry-over points', () {
        expect(IsoDuration.parse('PT36H'), equals(IsoDuration(hours: 36)));
        expect(IsoDuration.parse('P13M'), equals(IsoDuration(months: 13)));
        expect(
          IsoDuration.parse('PT90M120S'),
          equals(IsoDuration(minutes: 90, seconds: 120)),
        );
      });
      test('should parse a single zero component', () {
        expect(IsoDuration.parse('P0D').isZero, isTrue);
        expect(IsoDuration.parse('PT0S').isZero, isTrue);
        expect(IsoDuration.parse('-PT0S').isZero, isTrue);
      });
      test('should parse duration with only some components', () {
        expect(IsoDuration.parse('P1Y').years, equals(1));
        expect(IsoDuration.parse('P2M').months, equals(2));
        expect(IsoDuration.parse('P3W').weeks, equals(3));
        expect(IsoDuration.parse('P4D').days, equals(4));
        expect(IsoDuration.parse('PT5H').hours, equals(5));
        expect(IsoDuration.parse('PT6M').minutes, equals(6));
        expect(IsoDuration.parse('PT7S').seconds, equals(7));
      });
      test('should handle mixed partial components', () {
        final duration = IsoDuration.parse('P1Y3DT2H');

        expect(duration.years, equals(1));
        expect(duration.months, equals(0));
        expect(duration.weeks, equals(0));
        expect(duration.days, equals(3));
        expect(duration.hours, equals(2));
        expect(duration.minutes, equals(0));
        expect(duration.seconds, equals(0));
      });
    });

    group('IsoDuration.tryParse', () {
      test('should parse valid ISO string', () {
        final duration = IsoDuration.tryParse('P1Y2M3D');

        expect(duration, isNotNull);
        expect(duration!.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.days, equals(3));
      });
      test('should return null for invalid ISO string', () {
        final duration = IsoDuration.tryParse('invalid');

        expect(duration, isNull);
      });
      test('should return null for empty string', () {
        final duration = IsoDuration.tryParse('');

        expect(duration, isNull);
      });
      test('should parse negative duration with tryParse', () {
        final duration = IsoDuration.tryParse('-P1Y2M3D');

        expect(duration, isNotNull);
        expect(duration!.years, equals(-1));
        expect(duration.months, equals(-2));
        expect(duration.days, equals(-3));
      });
      test('should return null for invalid negative format with tryParse', () {
        final duration = IsoDuration.tryParse('-invalid');

        expect(duration, isNull);
      });
    });

    group('IsoDuration.fromJson', () {
      test('should create IsoDuration from JSON', () {
        final json = {
          'years': 1,
          'months': 2,
          'weeks': 3,
          'days': 4,
          'hours': 5,
          'minutes': 6,
          'seconds': 7,
        };
        final duration = IsoDuration.fromJson(json);

        expect(duration.years, equals(1));
        expect(duration.months, equals(2));
        expect(duration.weeks, equals(3));
        expect(duration.days, equals(4));
        expect(duration.hours, equals(5));
        expect(duration.minutes, equals(6));
        expect(duration.seconds, equals(7));
      });
      test('fromJson reads JSON without them', () {
        final duration = IsoDuration.fromJson(const {
          'years': 0,
          'months': 0,
          'weeks': 0,
          'days': 0,
          'hours': 0,
          'minutes': 0,
          'seconds': 7,
        });

        expect(duration, equals(IsoDuration(seconds: 7)));
      });
    });

    group('copyWith', () {
      test('should copy with new values', () {
        final original = IsoDuration(years: 1, months: 2, days: 3);
        final copied = original.copyWith(years: 5, hours: 4);

        expect(copied.years, equals(5));
        expect(copied.months, equals(2));
        expect(copied.weeks, equals(0));
        expect(copied.days, equals(3));
        expect(copied.hours, equals(4));
        expect(copied.minutes, equals(0));
        expect(copied.seconds, equals(0));
      });
      test('should copy with no changes', () {
        final original = IsoDuration(years: 1, months: 2, days: 3);
        final copied = original.copyWith();

        expect(copied, equals(original));
      });
      test('copyWith changes and keeps them', () {
        final original = IsoDuration(milliseconds: 1, microseconds: 2);

        expect(original.copyWith(), equals(original));
        expect(
          original.copyWith(milliseconds: 5),
          equals(IsoDuration(milliseconds: 5, microseconds: 2)),
        );
        expect(
          original.copyWith(microseconds: 5),
          equals(IsoDuration(milliseconds: 1, microseconds: 5)),
        );
      });
    });

    group('toIso', () {
      test('should convert to ISO string with period only', () {
        final duration = IsoDuration(years: 1, months: 2, days: 3);
        final isoString = duration.toIso();

        expect(isoString, equals('P1Y2M3D'));
      });
      test('should convert to ISO string with time only', () {
        final duration = IsoDuration(hours: 4, minutes: 5, seconds: 6);
        final isoString = duration.toIso();

        expect(isoString, equals('PT4H5M6S'));
      });
      test('should convert to ISO string with period and time', () {
        final duration = IsoDuration(
          years: 1,
          months: 2,
          days: 3,
          hours: 4,
          minutes: 5,
          seconds: 6,
        );
        final isoString = duration.toIso();

        expect(isoString, equals('P1Y2M3DT4H5M6S'));
      });
      test('should convert to ISO string with weeks', () {
        final duration = IsoDuration(weeks: 2);
        final isoString = duration.toIso();

        expect(isoString, equals('P2W'));
      });
      test('should convert zero duration to P0D', () {
        final duration = IsoDuration();
        final isoString = duration.toIso();

        expect(isoString, equals('P0D'));
      });
      test('should handle partial durations correctly', () {
        final duration1 = IsoDuration(years: 1);
        final duration2 = IsoDuration(hours: 2);
        final duration3 = IsoDuration(days: 5, minutes: 30);

        expect(duration1.toIso(), equals('P1Y'));
        expect(duration2.toIso(), equals('PT2H'));
        expect(duration3.toIso(), equals('P5DT30M'));
      });
      test('toIso writes them as a fraction of the seconds', () {
        expect(IsoDuration(milliseconds: 500).toIso(), equals('PT0.5S'));
        expect(
          IsoDuration(seconds: 1, milliseconds: 250).toIso(),
          equals('PT1.25S'),
        );
        expect(
          IsoDuration(seconds: 20, milliseconds: 345, microseconds: 678)
              .toIso(),
          equals('PT20.345678S'),
        );
        expect(IsoDuration(microseconds: 1).toIso(), equals('PT0.000001S'));
        expect(
          IsoDuration(hours: 1, microseconds: 10).toIso(),
          equals('PT1H0.00001S'),
        );
        expect(
          IsoDuration(seconds: -1, milliseconds: -500).toIso(),
          equals('-PT1.5S'),
        );
      });
      test('toIso carries milliseconds above a second into the seconds', () {
        expect(
          IsoDuration(seconds: 1, milliseconds: 1500).toIso(),
          equals('PT2.5S'),
        );
      });
      test('toIso and parse roundtrip', () {
        for (final text in [
          'PT0.5S',
          'PT1.25S',
          'PT0.000001S',
          'P1DT2H3M4.567891S',
          '-PT1.5S',
        ]) {
          expect(IsoDuration.parse(text).toIso(), equals(text));
        }
      });
      test('should convert negative duration to ISO string', () {
        final duration = IsoDuration(
          years: -1,
          months: -2,
          days: -3,
          hours: -4,
          minutes: -5,
          seconds: -6,
        );
        final isoString = duration.toIso();

        expect(isoString, equals('-P1Y2M3DT4H5M6S'));
      });
      test('should convert negative period-only duration to ISO string', () {
        final duration = IsoDuration(years: -2, months: -6);
        final isoString = duration.toIso();

        expect(isoString, equals('-P2Y6M'));
      });
      test('should convert negative time-only duration to ISO string', () {
        final duration = IsoDuration(hours: -5, minutes: -30);
        final isoString = duration.toIso();

        expect(isoString, equals('-PT5H30M'));
      });
      test('should convert negative weeks duration to ISO string', () {
        final duration = IsoDuration(weeks: -3);
        final isoString = duration.toIso();

        expect(isoString, equals('-P3W'));
      });
      test('should convert zero duration to ISO string', () {
        final duration = IsoDuration();
        final isoString = duration.toIso();

        expect(isoString, equals('P0D'));
      });
      test('should handle mixed positive and negative components correctly',
          () {
        // According to ISO 8601, if any component is negative,
        // the entire duration is negative
        final duration = IsoDuration(years: 1, months: -2, days: 3);
        final isoString = duration.toIso();

        expect(isoString, equals('-P1Y2M3D'));
      });
      test('should roundtrip parse and toIso correctly', () {
        const originalIso = 'P1Y2M3DT4H5M6S';
        final duration = IsoDuration.parse(originalIso);
        final regeneratedIso = duration.toIso();

        expect(regeneratedIso, equals(originalIso));
      });
      test('should roundtrip with weeks', () {
        const originalIso = 'P2W';
        final duration = IsoDuration.parse(originalIso);
        final regeneratedIso = duration.toIso();

        expect(regeneratedIso, equals(originalIso));
      });
      test('should roundtrip negative parse and toIso correctly', () {
        const originalIso = '-P1Y2M3DT4H5M6S';
        final duration = IsoDuration.parse(originalIso);
        final regeneratedIso = duration.toIso();

        expect(regeneratedIso, equals(originalIso));
      });
    });

    group('toDuration', () {
      test('should convert to Duration correctly', () {
        final isoDuration = IsoDuration(
          weeks: 1,
          days: 2,
          hours: 3,
          minutes: 4,
          seconds: 5,
        );
        final duration = isoDuration.toDuration();

        expect(duration.inDays, equals(9)); // 1 week + 2 days = 9 days
        expect(duration.inHours % 24, equals(3));
        expect(duration.inMinutes % 60, equals(4));
        expect(duration.inSeconds % 60, equals(5));
      });
      test('should ignore years and months in conversion', () {
        final isoDuration = IsoDuration(
          years: 1,
          months: 6,
          days: 10,
          hours: 5,
        );
        final duration = isoDuration.toDuration();

        // Years and months should be ignored, only days and hours counted
        expect(duration.inDays, equals(10));
        expect(duration.inHours % 24, equals(5));
      });
      test('should handle weeks correctly', () {
        final isoDuration = IsoDuration(weeks: 3);
        final duration = isoDuration.toDuration();

        expect(duration.inDays, equals(21)); // 3 weeks = 21 days
      });
      test('toDuration keeps them', () {
        expect(
          IsoDuration(seconds: 1, milliseconds: 2, microseconds: 3)
              .toDuration(),
          equals(
            const Duration(seconds: 1, milliseconds: 2, microseconds: 3),
          ),
        );
        expect(
          IsoDuration.parse('-PT1.5H').toDuration(),
          equals(const Duration(hours: -1, minutes: -30)),
        );
      });
    });

    group('toJson', () {
      test('should convert IsoDuration to JSON', () {
        final duration = IsoDuration(
          years: 1,
          months: 2,
          weeks: 3,
          days: 4,
          hours: 5,
          minutes: 6,
          seconds: 7,
        );
        final json = duration.toJson();

        expect(json['years'], equals(1));
        expect(json['months'], equals(2));
        expect(json['weeks'], equals(3));
        expect(json['days'], equals(4));
        expect(json['hours'], equals(5));
        expect(json['minutes'], equals(6));
        expect(json['seconds'], equals(7));
      });
      test('toJson and fromJson roundtrip', () {
        final duration = IsoDuration(
          seconds: 1,
          milliseconds: 2,
          microseconds: 3,
        );
        final json = duration.toJson();

        expect(json['milliseconds'], equals(2));
        expect(json['microseconds'], equals(3));
        expect(IsoDuration.fromJson(json), equals(duration));
      });
    });

    group('isNegative, isPositive and isZero', () {
      test('isNegative should work correctly', () {
        expect(IsoDuration(years: -1).isNegative, isTrue);
        expect(IsoDuration(months: -1).isNegative, isTrue);
        expect(IsoDuration(weeks: -1).isNegative, isTrue);
        expect(IsoDuration(days: -1).isNegative, isTrue);
        expect(IsoDuration(hours: -1).isNegative, isTrue);
        expect(IsoDuration(minutes: -1).isNegative, isTrue);
        expect(IsoDuration(seconds: -1).isNegative, isTrue);
        expect(IsoDuration(years: 1).isNegative, isFalse);
        expect(IsoDuration().isNegative, isFalse);
      });
      test('isPositive should work correctly', () {
        expect(IsoDuration(years: 1).isPositive, isTrue);
        expect(IsoDuration(months: 1).isPositive, isTrue);
        expect(IsoDuration(weeks: 1).isPositive, isTrue);
        expect(IsoDuration(days: 1).isPositive, isTrue);
        expect(IsoDuration(hours: 1).isPositive, isTrue);
        expect(IsoDuration(minutes: 1).isPositive, isTrue);
        expect(IsoDuration(seconds: 1).isPositive, isTrue);
        expect(IsoDuration(years: -1).isPositive, isFalse);
        expect(IsoDuration().isPositive, isFalse);
      });
      test('isZero should work correctly', () {
        expect(IsoDuration().isZero, isTrue);
        expect(IsoDuration(years: 0, months: 0, days: 0).isZero, isTrue);
        expect(IsoDuration(years: 1).isZero, isFalse);
        expect(IsoDuration(years: -1).isZero, isFalse);
        expect(IsoDuration(seconds: 1).isZero, isFalse);
      });
      test('should handle mixed signs correctly', () {
        final duration = IsoDuration(years: 1, months: -2);
        expect(duration.isNegative, isTrue);
        expect(duration.isPositive, isTrue);
        expect(duration.isZero, isFalse);
      });
      test('isNegative, isPositive and isZero consider them', () {
        expect(IsoDuration(milliseconds: 1).isPositive, isTrue);
        expect(IsoDuration(microseconds: 1).isPositive, isTrue);
        expect(IsoDuration(milliseconds: -1).isNegative, isTrue);
        expect(IsoDuration(microseconds: -1).isNegative, isTrue);
        expect(IsoDuration(milliseconds: 1).isZero, isFalse);
        expect(IsoDuration(microseconds: 1).isZero, isFalse);
      });
    });

    group('equality and hashCode', () {
      test('should be equal when all fields match', () {
        final duration1 = IsoDuration(years: 1, months: 2, days: 3);
        final duration2 = IsoDuration(years: 1, months: 2, days: 3);

        expect(duration1, equals(duration2));
        expect(duration1.hashCode, equals(duration2.hashCode));
      });
      test('should not be equal when fields differ', () {
        final duration1 = IsoDuration(years: 1, months: 2, days: 3);
        final duration2 = IsoDuration(years: 1, months: 2, days: 4);

        expect(duration1, isNot(equals(duration2)));
      });
      test('should handle default values in equality', () {
        final duration1 = IsoDuration(years: 1);
        final duration2 = IsoDuration(
          years: 1,
          months: 0,
          weeks: 0,
          days: 0,
          hours: 0,
          minutes: 0,
          seconds: 0,
        );

        expect(duration1, equals(duration2));
      });
      test('equality and hashCode consider them', () {
        expect(
          IsoDuration(milliseconds: 1),
          isNot(equals(IsoDuration(microseconds: 1000))),
        );
        expect(
          IsoDuration(milliseconds: 1, microseconds: 2),
          equals(IsoDuration(milliseconds: 1, microseconds: 2)),
        );
        expect(
          IsoDuration(milliseconds: 1, microseconds: 2).hashCode,
          equals(IsoDuration(milliseconds: 1, microseconds: 2).hashCode),
        );
      });
    });

    group('toString', () {
      test('should format toString correctly', () {
        final duration = IsoDuration(
          years: 1,
          months: 2,
          weeks: 3,
          days: 4,
          hours: 5,
          minutes: 6,
          seconds: 7,
        );
        final result = duration.toString();

        expect(result, contains('years: 1'));
        expect(result, contains('months: 2'));
        expect(result, contains('weeks: 3'));
        expect(result, contains('days: 4'));
        expect(result, contains('hours: 5'));
        expect(result, contains('minutes: 6'));
        expect(result, contains('seconds: 7'));
      });
      test('toString shows them', () {
        final result = IsoDuration(milliseconds: 2, microseconds: 3).toString();

        expect(result, contains('milliseconds: 2'));
        expect(result, contains('microseconds: 3'));
      });
    });

    group('negate', () {
      final all = IsoDuration(
        years: 1,
        months: 2,
        weeks: 3,
        days: 4,
        hours: 5,
        minutes: 6,
        seconds: 7,
        milliseconds: 8,
        microseconds: 9,
      );

      test('negates all nine components', () {
        expect(
          all.negate(),
          equals(
            IsoDuration(
              years: -1,
              months: -2,
              weeks: -3,
              days: -4,
              hours: -5,
              minutes: -6,
              seconds: -7,
              milliseconds: -8,
              microseconds: -9,
            ),
          ),
        );
      });

      test('a positive duration becomes negative', () {
        final result = IsoDuration.parse('P1M2D').negate();

        expect(result.isNegative, isTrue);
        expect(result.isPositive, isFalse);
        expect(result, equals(IsoDuration(months: -1, days: -2)));
      });

      test('a negative duration becomes positive', () {
        final result = IsoDuration.parse('-PT1.5S').negate();

        expect(result.isPositive, isTrue);
        expect(result.isNegative, isFalse);
        expect(result, equals(IsoDuration.parse('PT1.5S')));
      });

      test('zero stays zero, without -0', () {
        final result = IsoDuration().negate();

        expect(result.isZero, isTrue);
        expect(result, equals(IsoDuration()));
        expect(result.toIso(), equals('P0D'));
        expect(result.toString(), isNot(contains('-')));
        expect(
          result.toString(),
          equals(
            'years: 0, months: 0, weeks: 0, days: 0, hours: 0, minutes: 0,'
            ' seconds: 0, milliseconds: 0, microseconds: 0',
          ),
        );
      });

      test('components equal to zero stay zero, without -0', () {
        final result = IsoDuration(days: 1).negate();

        expect(result.toString(), isNot(contains('-0')));
        expect(result.toIso(), equals('-P1D'));
      });

      test('double negation returns the original', () {
        expect(all.negate().negate(), equals(all));
        expect(
          IsoDuration.parse('-P1Y2M3W4DT5H6M7.008009S').negate().negate(),
          equals(IsoDuration.parse('-P1Y2M3W4DT5H6M7.008009S')),
        );
      });

      test('toIso of the result', () {
        expect(IsoDuration.parse('P1M2D').negate().toIso(), equals('-P1M2D'));
        expect(IsoDuration.parse('-PT1.5S').negate().toIso(), equals('PT1.5S'));
        expect(all.negate().toIso(), equals('-P1Y2M3W4DT5H6M7.008009S'));
        expect(
          all.negate().negate().toIso(),
          equals('P1Y2M3W4DT5H6M7.008009S'),
        );
      });

      test('keeps milliseconds and microseconds', () {
        final result = IsoDuration(milliseconds: 250, microseconds: 1).negate();

        expect(result.milliseconds, equals(-250));
        expect(result.microseconds, equals(-1));
        expect(result.toIso(), equals('-PT0.250001S'));
      });

      test('unary minus equals negate', () {
        expect(-all, equals(all.negate()));
        final negated = -all;
        expect(-negated, equals(all));
        expect(
          -IsoDuration.parse('-PT1.5S'),
          equals(IsoDuration.parse('PT1.5S')),
        );
        expect(-IsoDuration(), equals(IsoDuration()));
      });
    });

    group('operator *', () {
      final all = IsoDuration(
        years: 1,
        months: 2,
        weeks: 3,
        days: 4,
        hours: 5,
        minutes: 6,
        seconds: 7,
        milliseconds: 8,
        microseconds: 9,
      );

      test('by 0 gives zero, without -0', () {
        expect((all * 0).isZero, isTrue);
        expect(all * 0, equals(IsoDuration()));
        expect((all * 0).toIso(), equals('P0D'));
        expect((all.negate() * 0).toString(), isNot(contains('-')));
      });

      test('by 1 gives the same duration', () {
        expect(all * 1, equals(all));
        expect(all.negate() * 1, equals(all.negate()));
      });

      test('by 3 multiplies all nine components', () {
        expect(
          all * 3,
          equals(
            IsoDuration(
              years: 3,
              months: 6,
              weeks: 9,
              days: 12,
              hours: 15,
              minutes: 18,
              seconds: 21,
              milliseconds: 24,
              microseconds: 27,
            ),
          ),
        );
        expect((IsoDuration.parse('P1M2D') * 3).toIso(), equals('P3M6D'));
      });

      test('by -2 gives the negated multiple', () {
        expect(all * -2, equals((all * 2).negate()));
        expect(all * -2, equals(-all * 2));
        expect((all * -2).isNegative, isTrue);
        expect((all * -2).isPositive, isFalse);
        expect(all.negate() * -2, equals(all * 2));
      });

      test('components equal to zero stay zero, without -0', () {
        final result = IsoDuration(days: 1) * -2;

        expect(result, equals(IsoDuration(days: -2)));
        expect(result.toString(), isNot(contains('-0')));
        expect(result.toIso(), equals('-P2D'));
      });

      test('multiplies milliseconds and microseconds', () {
        final result = IsoDuration.parse('PT0.250001S') * 3;

        expect(result.milliseconds, equals(750));
        expect(result.microseconds, equals(3));
        expect(result.toIso(), equals('PT0.750003S'));

        final negative = IsoDuration.parse('PT0.25S') * -2;
        expect(negative.milliseconds, equals(-500));
        expect(negative.toIso(), equals('-PT0.5S'));
      });
    });

    group('addTo and subtractFrom', () {
      test('P1M clamps January 31 to the end of February', () {
        expect(
          IsoDuration.parse('P1M').addTo(DateTime(2023, 1, 31)),
          equals(DateTime(2023, 2, 28)),
        );
      });

      test('P1Y1M is a single clamp of 13 months', () {
        // not 2025-02-28 + 1 month = 2025-03-28
        expect(
          IsoDuration.parse('P1Y1M').addTo(DateTime(2024, 2, 29)),
          equals(DateTime(2025, 3, 29)),
        );
      });

      test('P1M1D adds the months before the days', () {
        expect(
          IsoDuration.parse('P1M1D').addTo(DateTime(2023, 1, 31)),
          equals(DateTime(2023, 3)),
        );
      });

      test('P1D keeps the clock time across a daylight saving change', () {
        // Europe/Rome: 2023-03-26 lasts 23 hours
        expect(
          IsoDuration.parse('P1D').addTo(DateTime(2023, 3, 25, 14, 30)),
          equals(DateTime(2023, 3, 26, 14, 30)),
        );
      });

      test('PT24H adds exact time across a daylight saving change', () {
        expect(
          IsoDuration.parse('PT24H').addTo(DateTime(2023, 3, 25, 14, 30)),
          equals(DateTime(2023, 3, 26, 15, 30)),
        );
      });

      test('PT2H across the gap adds exact time', () {
        // 01:30 + 2 real hours: 02:00 is skipped to 03:00
        expect(
          IsoDuration.parse('PT2H').addTo(DateTime(2023, 3, 26, 1, 30)),
          equals(DateTime(2023, 3, 26, 4, 30)),
        );
      });

      test('P1D landing in the gap is normalized by DateTime', () {
        // 2023-03-26 02:30 does not exist in Europe/Rome
        final result =
            IsoDuration.parse('P1D').addTo(DateTime(2023, 3, 25, 2, 30));

        expect(result, equals(DateTime(2023, 3, 26, 2, 30)));
        expect(result.day, equals(26));
        expect(result.hour, equals(3));
        expect(result.minute, equals(30));
      });

      test('P2W is 14 calendar days', () {
        final date = DateTime(2023, 3, 20, 14, 30);
        final result = IsoDuration.parse('P2W').addTo(date);

        expect(result, equals(DateTime(2023, 4, 3, 14, 30)));
        expect(result, equals(date.addDays(14, wallClock: true)));
      });

      test('-P1M moves back with the clamp', () {
        expect(
          IsoDuration.parse('-P1M').addTo(DateTime(2023, 3, 31)),
          equals(DateTime(2023, 2, 28)),
        );
      });

      test('subtractFrom moves back with the clamp', () {
        expect(
          IsoDuration.parse('P1M').subtractFrom(DateTime(2023, 3, 31)),
          equals(DateTime(2023, 2, 28)),
        );
      });

      test('subtractFrom a negative duration moves forward', () {
        expect(
          IsoDuration.parse('-P1D').subtractFrom(DateTime(2023, 3, 31)),
          equals(DateTime(2023, 4)),
        );
      });

      test('subtractFrom is the same as negate().addTo', () {
        final duration = IsoDuration.parse('P1Y2M3W4DT5H6M7.008009S');
        final date = DateTime(2023, 10, 29, 12, 34, 56);

        expect(
          duration.subtractFrom(date),
          equals(duration.negate().addTo(date)),
        );
      });

      test('a fraction of a second is added', () {
        expect(
          IsoDuration.parse('PT0.5S').addTo(DateTime(2023, 6, 15, 10)),
          equals(DateTime(2023, 6, 15, 10, 0, 0, 500)),
        );
        expect(
          IsoDuration(microseconds: 7).addTo(DateTime(2023, 6, 15, 10)),
          equals(DateTime(2023, 6, 15, 10, 0, 0, 0, 7)),
        );
      });

      test('zero leaves the date unchanged', () {
        final local = DateTime(2023, 1, 31, 10, 20);
        final utc = DateTime.utc(2023, 1, 31, 10, 20);

        expect(IsoDuration().addTo(local), equals(local));
        expect(IsoDuration().subtractFrom(local), equals(local));
        expect(IsoDuration().addTo(utc), equals(utc));
        expect(IsoDuration.parse('P0D').addTo(utc).isUtc, isTrue);
      });

      test('a UTC date stays in UTC', () {
        final result = IsoDuration.parse(
          'P1Y1M1W1DT1H1M1S',
        ).addTo(DateTime.utc(2023, 3, 25, 14, 30));

        expect(result.isUtc, isTrue);
        expect(result, equals(DateTime.utc(2024, 5, 3, 15, 31, 1)));
      });

      test('a UTC date is not shifted by the daylight saving change', () {
        final date = DateTime.utc(2023, 3, 25, 14, 30);

        expect(
          IsoDuration.parse('P1D').addTo(date),
          equals(DateTime.utc(2023, 3, 26, 14, 30)),
        );
        expect(
          IsoDuration.parse('PT24H').addTo(date),
          equals(DateTime.utc(2023, 3, 26, 14, 30)),
        );
      });

      test('components with mixed signs are applied with their own sign', () {
        // 2023-01-31 + 1 month = 2023-02-28, - 1 day = 2023-02-27
        expect(
          IsoDuration(months: 1, days: -1).addTo(DateTime(2023, 1, 31)),
          equals(DateTime(2023, 2, 27)),
        );
        // 1 day forward, 1 hour back
        expect(
          IsoDuration(days: 1, hours: -1).addTo(DateTime(2023, 6, 15, 10)),
          equals(DateTime(2023, 6, 16, 9)),
        );
        // 1 year forward, 12 months back: no change
        expect(
          IsoDuration(years: 1, months: -12).addTo(DateTime(2024, 2, 29)),
          equals(DateTime(2024, 2, 29)),
        );
        expect(
          IsoDuration(months: 1, days: -1).subtractFrom(DateTime(2023, 3, 31)),
          equals(DateTime(2023, 3)),
        );
      });
    });
    group('between', () {
      void expectBetween(DateTime start, DateTime end, String iso) {
        final duration = IsoDuration.between(start, end);
        expect(duration, equals(IsoDuration.parse(iso)));
        expect(duration.weeks, equals(0));
        expect(start.addIsoDuration(duration).isAtSameMomentAs(end), isTrue);
      }

      test('clamps the month to its last day', () {
        expectBetween(DateTime(2023, 1, 31), DateTime(2023, 2, 28), 'P1M');
      });

      test('adds the calendar days after the months', () {
        expectBetween(DateTime(2023, 1, 31), DateTime(2023, 3), 'P1M1D');
      });

      test('a leap day plus one year is clamped to February 28', () {
        expectBetween(DateTime(2024, 2, 29), DateTime(2025, 2, 28), 'P1Y');
      });

      test('years, months, days and time', () {
        expectBetween(
          DateTime(2020, 3, 15, 10),
          DateTime(2023, 5, 20, 12, 30),
          'P3Y2M5DT2H30M',
        );
      });

      test('is negative when end is before start', () {
        expectBetween(DateTime(2023, 3, 31), DateTime(2023, 2, 28), '-P1M');
        expectBetween(
          DateTime(2023, 5, 20, 12, 30),
          DateTime(2020, 3, 15, 10),
          '-P3Y2M5DT2H30M',
        );
      });

      test('corrects the estimates of months and days', () {
        // the estimate of 1 month goes past end
        expectBetween(
          DateTime(2023, 1, 31),
          DateTime(2023, 2, 27),
          'P27D',
        );
        // the estimate of 1 day goes past end
        expectBetween(
          DateTime(2023, 6, 15, 14, 30),
          DateTime(2023, 6, 16, 10),
          'PT19H30M',
        );
        expectBetween(
          DateTime(2023, 6, 16, 10),
          DateTime(2023, 6, 15, 14, 30),
          '-PT19H30M',
        );
        expectBetween(
          DateTime(2023, 3),
          DateTime(2023, 1, 31, 12),
          '-P1MT12H',
        );
      });

      test('a calendar day across the change to summer time is P1D', () {
        // only 23 real hours in Europe/Rome
        final start = DateTime(2023, 3, 25, 14, 30);
        final end = DateTime(2023, 3, 26, 14, 30);
        expect(end.difference(start), equals(const Duration(hours: 23)));
        expectBetween(start, end, 'P1D');
        expectBetween(end, start, '-P1D');
      });

      test('24 real hours across the change to summer time are P1DT1H', () {
        expectBetween(
          DateTime(2023, 3, 25, 14, 30),
          DateTime(2023, 3, 26, 15, 30),
          'P1DT1H',
        );
      });

      test('a calendar day across the change to winter time is P1D', () {
        // 25 real hours in Europe/Rome
        expectBetween(
          DateTime(2023, 10, 28, 14, 30),
          DateTime(2023, 10, 29, 14, 30),
          'P1D',
        );
      });

      test('UTC dates are not shifted by the daylight saving change', () {
        expectBetween(
          DateTime.utc(2023, 3, 25, 14, 30),
          DateTime.utc(2023, 3, 26, 14, 30),
          'P1D',
        );
      });

      test('end is converted to the time zone of start', () {
        // 2023-06-15 12:00 in Europe/Rome is 10:00 UTC
        expectBetween(
          DateTime.utc(2023, 6, 15, 10),
          DateTime(2023, 7, 16, 13),
          'P1M1DT1H',
        );
        expectBetween(
          DateTime(2023, 6, 15, 12),
          DateTime.utc(2023, 7, 16, 11),
          'P1M1DT1H',
        );
        // the same moment
        expect(
          IsoDuration.between(
            DateTime(2023, 6, 15, 12),
            DateTime.utc(2023, 6, 15, 10),
          ).isZero,
          isTrue,
        );
      });

      test('the same moment is zero', () {
        final date = DateTime(2023, 6, 15, 10);
        expect(IsoDuration.between(date, date), equals(IsoDuration()));
        expect(IsoDuration.between(date, date).toIso(), equals('P0D'));
      });

      test('keeps fractions of a second', () {
        expectBetween(
          DateTime(2023, 6, 15, 10),
          DateTime(2023, 6, 15, 10, 0, 1, 500),
          'PT1.5S',
        );
        expectBetween(
          DateTime(2023, 6, 15, 10, 0, 0, 0, 7),
          DateTime(2023, 6, 15, 10),
          '-PT0.000007S',
        );
        expect(
          IsoDuration.between(
            DateTime(2023, 6, 15, 10),
            DateTime(2024, 6, 15, 11, 2, 3, 4, 5),
          ),
          equals(
            IsoDuration(
              years: 1,
              hours: 1,
              minutes: 2,
              seconds: 3,
              milliseconds: 4,
              microseconds: 5,
            ),
          ),
        );
      });

      test('random dates go back to end, with a single sign', () {
        final random = Random(42);
        DateTime randomDate({required bool utc}) {
          // any hour but 2: no wall-clock time in the daylight saving gap
          // or in the repeated hour of Europe/Rome
          final hour = random.nextInt(23);
          final fields = [
            2020 + random.nextInt(7),
            1 + random.nextInt(12),
            1 + random.nextInt(28),
            if (hour >= 2) hour + 1 else hour,
            random.nextInt(60),
            random.nextInt(60),
            random.nextInt(1000),
            random.nextInt(1000),
          ];
          return utc
              ? DateTime.utc(
                  fields[0],
                  fields[1],
                  fields[2],
                  fields[3],
                  fields[4],
                  fields[5],
                  fields[6],
                  fields[7],
                )
              : DateTime(
                  fields[0],
                  fields[1],
                  fields[2],
                  fields[3],
                  fields[4],
                  fields[5],
                  fields[6],
                  fields[7],
                );
        }

        for (var i = 0; i < 500; i++) {
          final utc = i.isOdd;
          final a = randomDate(utc: utc);
          final b = randomDate(utc: utc);
          for (final (start, end) in [(a, b), (b, a)]) {
            final duration = IsoDuration.between(start, end);
            final reason = '$start -> $end: ${duration.toIso()}';

            expect(
              start.addIsoDuration(duration).isAtSameMomentAs(end),
              isTrue,
              reason: reason,
            );
            expect(
              duration.isNegative && duration.isPositive,
              isFalse,
              reason: reason,
            );
            expect(duration.isNegative, equals(end.isBefore(start)));
            expect(duration.weeks, equals(0), reason: reason);
          }
        }
      });
    });
  });
}
