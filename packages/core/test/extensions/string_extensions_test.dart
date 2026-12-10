import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('StringExtensions', () {
    test('isBlank and isNotBlank', () {
      expect(''.isBlank, isTrue);
      expect('   '.isBlank, isTrue);
      expect('Budi'.isBlank, isFalse);
      expect('Budi'.isNotBlank, isTrue);
    });

    test('nullIfBlank', () {
      expect('  '.nullIfBlank, isNull);
      expect('Budi'.nullIfBlank, 'Budi');
    });

    test('orDash', () {
      expect(''.orDash, '-');
      expect('Budi'.orDash, 'Budi');
    });

    test('capitalized only changes the first character', () {
      expect('budi santoso'.capitalized, 'Budi santoso');
      expect(''.capitalized, '');
    });
  });
}
