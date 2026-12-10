/// Base URL, timeout, and URI resolution for API clients.
final class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.timeout = const Duration(seconds: 30),
  });

  /// Root API URL, e.g. `https://api.example.com/v1`.
  final String baseUrl;

  /// Per-request timeout.
  final Duration timeout;

  /// Resolves a relative [path] against [baseUrl].
  Uri resolve(String path, {Map<String, String>? queryParameters}) {
    final base = Uri.parse(baseUrl);
    final segments = <String>[
      ...base.pathSegments.where((segment) => segment.isNotEmpty),
      ...path.split('/').where((segment) => segment.isNotEmpty),
    ];
    return base.replace(
      pathSegments: segments,
      queryParameters: queryParameters,
    );
  }
}
