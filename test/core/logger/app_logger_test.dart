import 'package:boilerplate/core/logger/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

class _Secretive {
  @override
  String toString() => 'password=hunter2';
}

void main() {
  test('redacts credentials and personal data by key', () {
    final sanitized = AppLogger.sanitizeValue({
      'path': '/auth/login',
      'statusCode': 200,
      'Authorization': 'Bearer abc',
      'refresh_token': 'xyz',
      'username': 'emilys',
      'email': 'synthetic@example.com',
      'nested': {'accessToken': 'abc', 'page': 1},
    });

    expect(sanitized, {
      'path': '/auth/login',
      'statusCode': 200,
      'Authorization': '<redacted>',
      'refresh_token': '<redacted>',
      'username': '<redacted>',
      'email': '<redacted>',
      'nested': {'accessToken': '<redacted>', 'page': 1},
    });
  });

  test('never prints arbitrary objects via toString', () {
    final sanitized = AppLogger.sanitizeValue({'value': _Secretive()});
    expect(sanitized.toString(), isNot(contains('hunter2')));
  });

  test('mask and tokenState never reveal any part of the value', () {
    expect(AppLogger.mask('emilys'), '<redacted>');
    expect(AppLogger.tokenState('abcdef'), 'available');
    expect(AppLogger.tokenState(null), 'missing');
  });
}
