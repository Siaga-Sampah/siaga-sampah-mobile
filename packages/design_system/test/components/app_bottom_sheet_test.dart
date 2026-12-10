import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppBottomSheet', () {
    testWidgets('renders title, child, and close action', (tester) async {
      var closed = false;
      await pumpApp(
        tester,
        AppBottomSheet(
          title: 'Filter',
          onClose: () => closed = true,
          child: const Text('Konten filter'),
        ),
      );

      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('Konten filter'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      expect(closed, isTrue);
    });

    testWidgets('show opens and closes a modal sheet', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => AppButton(
            label: 'Buka',
            onPressed: () => AppBottomSheet.show<void>(
              context: context,
              title: 'Detail',
              child: const Text('Isi sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Isi sheet'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Isi sheet'), findsNothing);
    });
  });
}
