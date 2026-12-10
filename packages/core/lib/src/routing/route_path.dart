/// Pure path helpers used by per-app `go_router` configurations.
abstract final class RoutePath {
  /// Normalizes a location to a leading-slash, single-slash, no-trailing-slash
  /// path. Query strings and fragments are stripped.
  static String normalize(String path) {
    var value = path.trim();
    final queryIndex = value.indexOf('?');
    if (queryIndex >= 0) value = value.substring(0, queryIndex);
    final fragmentIndex = value.indexOf('#');
    if (fragmentIndex >= 0) value = value.substring(0, fragmentIndex);

    value = value.replaceAll(RegExp(r'/+'), '/');
    if (value.isEmpty) return '/';
    if (!value.startsWith('/')) value = '/$value';
    if (value.length > 1 && value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  /// Joins path segments and normalizes the result.
  static String join(String base, [String? segment]) {
    final parts = <String>[
      base,
      ?segment,
    ].where((part) => part.trim().isNotEmpty);
    return normalize(parts.join('/'));
  }

  /// Segment-aware prefix check (`/warga` matches `/warga/1`, not `/wargax`).
  static bool startsWithPath(String location, String path) {
    final normalizedLocation = normalize(location);
    final normalizedPath = normalize(path);
    if (normalizedPath == '/') return true;
    return normalizedLocation == normalizedPath ||
        normalizedLocation.startsWith('$normalizedPath/');
  }
}
