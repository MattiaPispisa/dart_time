import 'package:test/test.dart';

import 'src/daylight_saving_days.dart';

/// The tests must run in a local time zone other than UTC,
/// with daylight saving time.
///
/// In UTC, `DateTime(...)` and `DateTime.utc(...)` are the same, so the
/// tests that mix UTC and local dates pass even when the code is wrong.
/// Without daylight saving time every day lasts 24 hours, so the tests on
/// daylight saving changes pass even when the code is wrong.
///
/// Run the tests with a time zone, for example:
/// `TZ=Europe/Rome dart test`.
void main() {
  group('test environment', () {
    group('local time zone', () {
      test('tests run in a local time zone other than UTC', () {
        const reason = 'The local time zone is UTC. '
            'Run the tests with a non-UTC time zone, '
            'for example: TZ=Europe/Rome dart test';

        // both winter and summer, for time zones that are UTC for half the year
        expect(
          DateTime(2024).timeZoneOffset,
          isNot(Duration.zero),
          reason: reason,
        );
        expect(
          DateTime(2024, 7).timeZoneOffset,
          isNot(Duration.zero),
          reason: reason,
        );
      });

      test('tests run in a local time zone with daylight saving time', () {
        final hasDaylightSaving = kDaylightSavingDays.any((day) {
          final length = dstDate(day, days: 1).difference(dstDate(day));
          return length != const Duration(days: 1);
        });

        expect(
          hasDaylightSaving,
          isTrue,
          reason:
              'The local time zone has no daylight saving change on the days '
              'of kDaylightSavingDays. Run the tests with one of their time '
              'zones, for example: TZ=Europe/Rome dart test',
        );
      });
    });
  });
}
