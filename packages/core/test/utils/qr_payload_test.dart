import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('QrPayload', () {
    final id = Uuid.v4();

    test('round-trips every payload type', () {
      for (final type in QrPayloadType.values) {
        final payload = QrPayload(type: type, id: id);
        final parsed = QrPayload.parse(payload.encode());

        expect(parsed, payload);
        expect(parsed.type, type);
        expect(parsed.id, id);
      }
    });

    test('normalizes the id to lowercase', () {
      final payload = QrPayload(type: QrPayloadType.area, id: id.toUpperCase());

      expect(payload.id, id);
    });

    test('rejects invalid payloads', () {
      expect(() => QrPayload.parse('area'), throwsFormatException);
      expect(() => QrPayload.parse('area:'), throwsFormatException);
      expect(() => QrPayload.parse('unknown:$id'), throwsFormatException);
      expect(() => QrPayload.parse('area:not-a-uuid'), throwsFormatException);
      expect(
        () => QrPayload(type: QrPayloadType.area, id: 'not-a-uuid'),
        throwsFormatException,
      );
    });

    test('parses the leader login QR type', () {
      final parsed = QrPayload.parse('leader:$id');

      expect(parsed.type, QrPayloadType.leader);
      expect(parsed.id, id);
      expect(parsed.encode(), 'leader:$id');
    });

    test('tryParse returns null instead of throwing', () {
      expect(QrPayload.tryParse('invalid'), isNull);
      expect(QrPayload.tryParse('area:$id')?.type, QrPayloadType.area);
    });
  });
}
