import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppCard', () {
    testWidgets('renders its child', (tester) async {
      await pumpApp(tester, const AppCard(child: Text('Isi kartu')));

      expect(find.text('Isi kartu'), findsOneWidget);
    });

    testWidgets('handles taps when onTap is provided', (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        AppCard(onTap: () => tapped = true, child: const Text('Detail')),
      );

      await tester.tap(find.text('Detail'));

      expect(tapped, isTrue);
    });
  });
}
