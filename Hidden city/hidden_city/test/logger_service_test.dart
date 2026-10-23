import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/services/logger_service.dart';

void main() {
  test('redacts bearer tokens including tab separators', () {
    expect(AppLogger.sanitize('Authorization: Bearer\tabc.def'),
        'Authorization: Bearer [REDACTED]');
  });

  test('redacts secrets without exposing values containing equals signs', () {
    expect(AppLogger.sanitize('password: abc=def; token=xyz'),
        'password:[REDACTED]; token=[REDACTED]');
  });

  test('redacts quoted JSON secrets and values containing spaces', () {
    expect(
      AppLogger.sanitize('{"password": "my secret", "api_key": "abc"}'),
      '{"password": [REDACTED], "api_key": [REDACTED]}',
    );
  });

  test('preserves ordinary messages', () {
    expect(AppLogger.sanitize('User signed in successfully.'),
        'User signed in successfully.');
  });
}
