import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  group('RoutePath', () {
    test('normalize', () {
      expect(RoutePath.normalize(''), '/');
      expect(RoutePath.normalize('warga//detail/'), '/warga/detail');
      expect(RoutePath.normalize('/warga?tab=1#top'), '/warga');
      expect(RoutePath.normalize('/'), '/');
    });

    test('join', () {
      expect(RoutePath.join('/warga/', 'detail'), '/warga/detail');
      expect(RoutePath.join('/', 'warga'), '/warga');
      expect(RoutePath.join('/warga', null), '/warga');
    });

    test('startsWithPath is segment aware', () {
      expect(RoutePath.startsWithPath('/warga/1', '/warga'), isTrue);
      expect(RoutePath.startsWithPath('/warga', '/warga'), isTrue);
      expect(RoutePath.startsWithPath('/wargax', '/warga'), isFalse);
      expect(RoutePath.startsWithPath('/anything', '/'), isTrue);
    });
  });
}
