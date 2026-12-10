import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('AppException', () {
    test('ValidationException carries code and field errors', () {
      const exception = ValidationException(
        'Invalid form',
        fieldErrors: {'nik': 'NIK harus 16 digit'},
      );

      expect(exception, isA<AppException>());
      expect(exception.code, ExceptionCode.validation);
      expect(exception.fieldErrors['nik'], 'NIK harus 16 digit');
      expect(exception.toString(), contains('validation_error'));
    });

    test('QuotaExceededException exposes limit and used count', () {
      const exception = QuotaExceededException(
        'Daily quota full',
        limit: 5,
        used: 5,
      );

      expect(exception.code, ExceptionCode.quotaExceeded);
      expect(exception.limit, 5);
      expect(exception.used, 5);
    });

    test('AuthException uses unauthorized code when flagged', () {
      const exception = AuthException('Session expired', isUnauthorized: true);

      expect(exception.code, ExceptionCode.unauthorized);
      expect(exception.isUnauthorized, isTrue);
    });

    test('NetworkException uses timeout code when flagged', () {
      const exception = NetworkException('Timed out', isTimeout: true);

      expect(exception.code, ExceptionCode.timeout);
      expect(exception.isTimeout, isTrue);
    });

    test('UnexpectedException preserves cause', () {
      final cause = StateError('boom');
      final exception = UnexpectedException('Unexpected', cause: cause);

      expect(exception.code, ExceptionCode.unexpected);
      expect(exception.cause, same(cause));
    });
  });
}
