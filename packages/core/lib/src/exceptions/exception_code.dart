/// Stable machine-readable codes attached to application exceptions.
///
/// Codes are part of the contract between the data, domain, and presentation
/// layers, so they must not change without a migration note.
abstract final class ExceptionCode {
  static const String validation = 'validation_error';
  static const String auth = 'auth_error';
  static const String unauthorized = 'unauthorized';
  static const String quotaExceeded = 'quota_exceeded';
  static const String notFound = 'not_found';
  static const String conflict = 'conflict';
  static const String network = 'network_error';
  static const String timeout = 'network_timeout';
  static const String permissionDenied = 'permission_denied';
  static const String unexpected = 'unexpected_error';
}
