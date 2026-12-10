import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('Uuid', () {
    test('v4 generates valid, versioned UUIDs', () {
      final uuid = Uuid.v4();

      expect(Uuid.isValid(uuid), isTrue);
      expect(uuid[14], '4');
      expect('89ab'.contains(uuid[19]), isTrue);
    });

    test('v4 generates unique values', () {
      final values = {for (var i = 0; i < 200; i++) Uuid.v4()};

      expect(values, hasLength(200));
    });

    test('isValid rejects malformed values', () {
      expect(Uuid.isValid(null), isFalse);
      expect(Uuid.isValid('not-a-uuid'), isFalse);
      expect(Uuid.isValid(''), isFalse);
    });

    test('normalize lowercases valid values', () {
      const value = '0F8FAD5B-D9CB-469F-A165-70867728950E';

      expect(Uuid.normalize(value), value.toLowerCase());
      expect(Uuid.normalize('invalid'), isNull);
    });
  });
}
