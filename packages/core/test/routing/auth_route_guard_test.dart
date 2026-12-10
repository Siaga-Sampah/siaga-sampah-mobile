import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('AuthRouteGuard', () {
    RouteGuard guard({required bool authenticated}) => AuthRouteGuard(
      isAuthenticated: () => authenticated,
      loginPath: '/login',
      homePath: '/home',
      publicPaths: {'/splash'},
    );

    test('redirects unauthenticated users away from private paths', () {
      expect(guard(authenticated: false).redirect('/dashboard'), '/login');
    });

    test('allows the login and public paths when unauthenticated', () {
      expect(guard(authenticated: false).redirect('/login'), isNull);
      expect(guard(authenticated: false).redirect('/splash'), isNull);
    });

    test('redirects authenticated users from login to home', () {
      expect(guard(authenticated: true).redirect('/login'), '/home');
    });

    test('allows authenticated users on private paths', () {
      expect(guard(authenticated: true).redirect('/warga/1'), isNull);
    });

    test('ignores query strings when matching', () {
      expect(
        guard(authenticated: false).redirect('/dashboard?tab=2'),
        '/login',
      );
    });
  });
}
