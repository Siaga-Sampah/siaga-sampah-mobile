import 'uuid.dart';

/// Kinds of UUID payload encoded in Siaga Sampah QR codes.
enum QrPayloadType {
  area('area'),
  leader('leader'),
  collector('collector'),
  resident('resident'),
  operation('operation');

  const QrPayloadType(this.wireValue);

  /// Stable prefix used inside the QR payload.
  final String wireValue;

  static QrPayloadType? fromWire(String value) {
    for (final type in values) {
      if (type.wireValue == value) return type;
    }
    return null;
  }
}

/// Parsed QR payload in the form `<type>:<uuid>`.
///
/// Examples: `area:0f8f...`, `leader:...`, `collector:...`,
/// `resident:...`, `operation:...`.
final class QrPayload {
  QrPayload({required this.type, required String id}) : id = id.toLowerCase() {
    if (!Uuid.isValid(this.id)) {
      throw FormatException('Invalid QR payload id: $id');
    }
  }

  final QrPayloadType type;
  final String id;

  /// Encodes back to the QR string representation.
  String encode() => '${type.wireValue}:$id';

  /// Parses a raw QR string.
  ///
  /// Throws [FormatException] for malformed payloads or unknown types.
  static QrPayload parse(String raw) {
    final value = raw.trim();
    final separator = value.indexOf(':');
    if (separator <= 0 || separator == value.length - 1) {
      throw const FormatException('Invalid QR payload format.');
    }
    final type = QrPayloadType.fromWire(value.substring(0, separator));
    if (type == null) {
      throw FormatException(
        'Unknown QR payload type: ${value.substring(0, separator)}',
      );
    }
    return QrPayload(type: type, id: value.substring(separator + 1));
  }

  /// Returns `null` instead of throwing when the payload is invalid.
  static QrPayload? tryParse(String raw) {
    try {
      return parse(raw);
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() => encode();

  @override
  bool operator ==(Object other) =>
      other is QrPayload && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}
