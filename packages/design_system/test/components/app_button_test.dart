import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppButton', () {
    testWidgets('renders a label and handles taps', (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        AppButton(label: 'Simpan', onPressed: () => tapped = true),
      );

      expect(find.text('Simpan'), findsOneWidget);
      await tester.tap(find.text('Simpan'));

      expect(tapped, isTrue);
    });

    testWidgets('shows a loading indicator and disables taps', (tester) async {
      var tapped = false;
      await pumpApp(
        tester,
        AppButton(
          label: 'Simpan',
          isLoading: true,
          onPressed: () => tapped = true,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton));

      expect(tapped, isFalse);
    });

    testWidgets('renders each visual variant', (tester) async {
      await pumpApp(
        tester,
        Column(
          children: const [
            AppButton(label: 'Primary'),
            AppButton(label: 'Secondary', variant: AppButtonVariant.secondary),
            AppButton(label: 'Ghost', variant: AppButtonVariant.ghost),
            AppButton(label: 'Danger', variant: AppButtonVariant.danger),
          ],
        ),
      );

      expect(find.byType(ElevatedButton), findsNWidgets(2));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('renders an optional icon', (tester) async {
      await pumpApp(tester, const AppButton(label: 'Tambah', icon: Icons.add));

      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}
