import 'exception_code.dart';

/// Base class for every typed application error.
///
/// Repositories must throw an [AppException] subclass instead of leaking
/// platform, database, or HTTP exceptions to the domain and presentation
/// layers.
abstract class AppException implements Exception {
  const AppException({
    required this.code,
    required this.message,
    this.cause,
    this.stackTrace,
  });

  /// Stable machine-readable error code.
  final String code;

  /// Human-readable message (English in code, may be mapped to Indonesian UI).
  final String message;

  /// Original error, when wrapping a lower-level failure.
  final Object? cause;

  /// Original stack trace, when available.
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType($code): $message';
}

/// A field or form failed validation.
final class ValidationException extends AppException {
  const ValidationException(
    String message, {
    this.fieldErrors = const {},
    super.cause,
    super.stackTrace,
  }) : super(code: ExceptionCode.validation, message: message);

  /// Per-field validation messages keyed by field name.
  final Map<String, String> fieldErrors;
}

/// Authentication failed or the session is not authorized.
final class AuthException extends AppException {
  const AuthException(
    String message, {
    this.isUnauthorized = false,
    super.cause,
    super.stackTrace,
  }) : super(
         code: isUnauthorized ? ExceptionCode.unauthorized : ExceptionCode.auth,
         message: message,
       );

  /// Whether the failure is an expired/invalid session (HTTP 401 style).
  final bool isUnauthorized;
}

/// A daily or per-entity quota has been reached.
final class QuotaExceededException extends AppException {
  const QuotaExceededException(
    String message, {
    required this.limit,
    required this.used,
    super.cause,
    super.stackTrace,
  }) : super(code: ExceptionCode.quotaExceeded, message: message);

  /// Maximum allowed count.
  final int limit;

  /// Count already consumed.
  final int used;
}

/// The requested entity does not exist.
final class NotFoundException extends AppException {
  const NotFoundException(String message, {super.cause, super.stackTrace})
    : super(code: ExceptionCode.notFound, message: message);
}

/// The operation conflicts with the current state.
final class ConflictException extends AppException {
  const ConflictException(String message, {super.cause, super.stackTrace})
    : super(code: ExceptionCode.conflict, message: message);
}

/// A network request failed.
final class NetworkException extends AppException {
  const NetworkException(
    String message, {
    this.statusCode,
    this.isTimeout = false,
    super.cause,
    super.stackTrace,
  }) : super(
         code: isTimeout ? ExceptionCode.timeout : ExceptionCode.network,
         message: message,
       );

  /// HTTP status code when the failure came from a response.
  final int? statusCode;

  /// Whether the failure was a timeout.
  final bool isTimeout;
}

/// A platform permission (camera, storage, notification) was denied.
final class PermissionException extends AppException {
  const PermissionException(String message, {super.cause, super.stackTrace})
    : super(code: ExceptionCode.permissionDenied, message: message);
}

/// Any other unexpected failure.
final class UnexpectedException extends AppException {
  const UnexpectedException(String message, {super.cause, super.stackTrace})
    : super(code: ExceptionCode.unexpected, message: message);
}
