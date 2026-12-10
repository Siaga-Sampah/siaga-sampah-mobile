import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppTextField', () {
    testWidgets('renders label, hint, and forwards text changes', (
      tester,
    ) async {
      final controller = TextEditingController();
      String? changed;
      await pumpApp(
        tester,
        AppTextField(
          label: 'Nama',
          hintText: 'Masukkan nama',
          controller: controller,
          onChanged: (value) => changed = value,
        ),
      );

      expect(find.text('Nama'), findsOneWidget);
      expect(find.text('Masukkan nama'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Budi');

      expect(controller.text, 'Budi');
      expect(changed, 'Budi');
    });

    testWidgets('renders error text', (tester) async {
      await pumpApp(
        tester,
        const AppTextField(label: 'NIK', errorText: 'NIK tidak valid'),
      );

      expect(find.text('NIK tidak valid'), findsOneWidget);
    });
  });

  group('AppSearchField', () {
    testWidgets('renders hint and clear action', (tester) async {
      var cleared = false;
      await pumpApp(
        tester,
        AppSearchField(hintText: 'Cari warga', onClear: () => cleared = true),
      );

      expect(find.text('Cari warga'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));

      expect(cleared, isTrue);
    });

    testWidgets('forwards submitted queries', (tester) async {
      String? submitted;
      await pumpApp(
        tester,
        AppSearchField(onSubmitted: (value) => submitted = value),
      );

      await tester.enterText(find.byType(TextField), 'Budi');
      await tester.testTextInput.receiveAction(TextInputAction.search);

      expect(submitted, 'Budi');
    });
  });

  group('FilterChipBar', () {
    testWidgets('selects a chip and highlights it', (tester) async {
      var selected = 0;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => FilterChipBar(
            options: const ['Semua', 'Lunas', 'Belum'],
            selectedIndex: selected,
            onSelected: (index) => setState(() => selected = index),
          ),
        ),
      );

      await tester.tap(find.text('Lunas'));
      await tester.pump();

      expect(selected, 1);
    });
  });
}
