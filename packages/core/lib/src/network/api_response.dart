/// Minimal transport-agnostic HTTP response.
final class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    this.body,
    this.headers = const {},
  });

  /// HTTP status code.
  final int statusCode;

  /// Decoded or raw response body.
  final Object? body;

  /// Response headers.
  final Map<String, String> headers;

  /// Whether the status code is in the `2xx` range.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  @override
  String toString() => 'ApiResponse(statusCode: $statusCode, body: $body)';
}
