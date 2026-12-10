import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('feedback views', () {
    testWidgets('AppLoadingView renders indicator and message', (tester) async {
      await pumpApp(tester, const AppLoadingView(message: 'Memuat data...'));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat data...'), findsOneWidget);
    });

    testWidgets('AppEmptyView renders content and action', (tester) async {
      await pumpApp(
        tester,
        AppEmptyView(
          title: 'Belum ada data',
          message: 'Data akan muncul setelah warga mendaftar.',
          icon: Icons.people_outline,
          action: AppButton(label: 'Tambah', onPressed: () {}),
        ),
      );

      expect(find.text('Belum ada data'), findsOneWidget);
      expect(
        find.text('Data akan muncul setelah warga mendaftar.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.people_outline), findsOneWidget);
      expect(find.text('Tambah'), findsOneWidget);
    });

    testWidgets('AppErrorView renders retry action', (tester) async {
      var retried = false;
      await pumpApp(
        tester,
        AppErrorView(
          message: 'Gagal memuat data.',
          onRetry: () => retried = true,
        ),
      );

      expect(find.text('Terjadi kesalahan'), findsOneWidget);
      expect(find.text('Gagal memuat data.'), findsOneWidget);

      await tester.tap(find.text('Coba lagi'));
      expect(retried, isTrue);
    });
  });
}
