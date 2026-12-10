import 'api_response.dart';

/// Abstraction for future REST/cloud clients.
///
/// MVP apps use mock repositories; implementations of this interface arrive
/// when the real API is available.
abstract interface class ApiClient {
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? query,
    Map<String, String>? headers,
  });

  Future<ApiResponse> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });

  Future<ApiResponse> put(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });

  Future<ApiResponse> patch(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });

  Future<ApiResponse> delete(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });
}
