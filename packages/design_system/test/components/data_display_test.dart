import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppAvatar', () {
    testWidgets('renders initials from the name', (tester) async {
      await pumpApp(tester, const AppAvatar(name: 'Budi Santoso'));
      expect(find.text('BS'), findsOneWidget);

      await pumpApp(tester, const AppAvatar(name: 'Siti Aminah'));
      expect(find.text('SA'), findsOneWidget);

      await pumpApp(tester, const AppAvatar(name: 'Admin'));
      expect(find.text('A'), findsOneWidget);

      await pumpApp(tester, const AppAvatar(name: '   '));
      expect(find.text('?'), findsOneWidget);
    });
  });

  group('AppInfoRow', () {
    testWidgets('renders label, value, and trailing widget', (tester) async {
      await pumpApp(
        tester,
        const AppInfoRow(
          label: 'Nama lengkap',
          value: 'Budi Santoso',
          icon: Icons.person_outline,
          trailing: Icon(Icons.chevron_right),
        ),
      );

      expect(find.text('Nama lengkap'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });
  });

  group('SectionHeader', () {
    testWidgets('renders title, subtitle, and trailing action', (tester) async {
      await pumpApp(
        tester,
        const SectionHeader(
          title: 'Data tiap RT',
          subtitle: '6 RT terdaftar',
          trailing: Text('Lihat semua'),
        ),
      );

      expect(find.text('Data tiap RT'), findsOneWidget);
      expect(find.text('6 RT terdaftar'), findsOneWidget);
      expect(find.text('Lihat semua'), findsOneWidget);
    });
  });
}
