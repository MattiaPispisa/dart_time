import 'package:test/test.dart';

/// The tests must run in a local time zone other than UTC.
///
/// In UTC, `DateTime(...)` and `DateTime.utc(...)` are the same, so the
/// tests that mix UTC and local dates pass even when the code is wrong.
///
/// Run the tests with a time zone, for example:
/// `TZ=Europe/Rome dart test`.
void main() {
  test('tests run in a local time zone other than UTC', () {
    const reason = 'The local time zone is UTC. '
        'Run the tests with a non-UTC time zone, '
        'for example: TZ=Europe/Rome dart test';

    // both winter and summer, for time zones that are UTC for half the year
    expect(DateTime(2024).timeZoneOffset, isNot(Duration.zero), reason: reason);
    expect(
      DateTime(2024, 7).timeZoneOffset,
      isNot(Duration.zero),
      reason: reason,
    );
  });
}
