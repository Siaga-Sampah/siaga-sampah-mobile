import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('ApiResponse', () {
    test('isSuccess only for 2xx', () {
      expect(const ApiResponse(statusCode: 200).isSuccess, isTrue);
      expect(const ApiResponse(statusCode: 299).isSuccess, isTrue);
      expect(const ApiResponse(statusCode: 300).isSuccess, isFalse);
      expect(const ApiResponse(statusCode: 404).isSuccess, isFalse);
    });
  });

  group('ApiConfig', () {
    test('resolves relative paths against the base URL', () {
      const config = ApiConfig(baseUrl: 'https://api.example.com/v1');

      expect(
        config.resolve('areas').toString(),
        'https://api.example.com/v1/areas',
      );
      expect(
        config.resolve('/areas/').toString(),
        'https://api.example.com/v1/areas',
      );
    });

    test('keeps query parameters', () {
      const config = ApiConfig(baseUrl: 'https://api.example.com/v1/');
      final uri = config.resolve(
        'dues',
        queryParameters: {'month': '11', 'year': '2026'},
      );

      expect(uri.path, '/v1/dues');
      expect(uri.queryParameters, {'month': '11', 'year': '2026'});
    });
  });
}
