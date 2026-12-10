import 'route_path.dart';

/// Contract for navigation guards used by per-app routers.
abstract interface class RouteGuard {
  /// Returns a redirect location, or `null` to allow navigation.
  String? redirect(String location);
}

/// Redirects unauthenticated users to the login path and authenticated users
/// away from the login path.
///
/// Apps may compose this with role-specific guards (for example, Resident
/// profile completion) by implementing [RouteGuard] themselves.
final class AuthRouteGuard implements RouteGuard {
  AuthRouteGuard({
    required this.isAuthenticated,
    required this.loginPath,
    required this.homePath,
    Set<String> publicPaths = const {},
  }) : publicPaths = Set.unmodifiable(publicPaths);

  /// Evaluated on every navigation.
  final bool Function() isAuthenticated;

  /// Login location, always treated as public.
  final String loginPath;

  /// Destination after a successful login.
  final String homePath;

  /// Additional public locations (splash, onboarding, etc.).
  final Set<String> publicPaths;

  @override
  String? redirect(String location) {
    final normalizedLocation = RoutePath.normalize(location);
    final normalizedLogin = RoutePath.normalize(loginPath);
    final normalizedHome = RoutePath.normalize(homePath);

    final isPublic =
        RoutePath.startsWithPath(normalizedLocation, normalizedLogin) ||
        publicPaths.any(
          (path) => RoutePath.startsWithPath(normalizedLocation, path),
        );

    if (!isAuthenticated() && !isPublic) return normalizedLogin;
    if (isAuthenticated() &&
        RoutePath.startsWithPath(normalizedLocation, normalizedLogin)) {
      return normalizedHome;
    }
    return null;
  }
}
