import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('AppHeader', () {
    testWidgets('renders greeting, title, role, and notification badge', (
      tester,
    ) async {
      var tapped = false;
      await pumpApp(
        tester,
        AppHeader(
          greeting: 'Selamat pagi, Budi',
          title: 'Dashboard',
          roleLabel: 'Warga',
          notificationCount: 3,
          onNotificationTap: () => tapped = true,
        ),
      );

      expect(find.text('Selamat pagi, Budi'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Warga'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(tapped, isTrue);
    });
  });

  group('AppBottomNavigationBar', () {
    testWidgets('renders destinations and reports selection', (tester) async {
      var index = 0;
      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) => AppBottomNavigationBar(
            items: const [
              AppBottomNavItem(label: 'Dashboard', icon: Icons.home_outlined),
              AppBottomNavItem(label: 'Task', icon: Icons.task_outlined),
              AppBottomNavItem(label: 'Scan QRIS', icon: Icons.qr_code_scanner),
              AppBottomNavItem(
                label: 'Analytic',
                icon: Icons.analytics_outlined,
              ),
            ],
            currentIndex: index,
            onSelected: (value) => setState(() => index = value),
          ),
        ),
      );

      expect(find.text('Dashboard'), findsOneWidget);
      await tester.tap(find.text('Task'));
      await tester.pumpAndSettle();

      expect(index, 1);
    });
  });

  group('StepProgressIndicator', () {
    testWidgets('renders steps and numbers', (tester) async {
      await pumpApp(
        tester,
        const StepProgressIndicator(
          steps: ['Diajukan', 'Ditinjau', 'Terjadwal', 'Selesai'],
          currentStep: 2,
        ),
      );

      for (final label in ['Diajukan', 'Ditinjau', 'Terjadwal', 'Selesai']) {
        expect(find.text(label), findsOneWidget);
      }
      for (final number in ['1', '2', '3', '4']) {
        expect(find.text(number), findsOneWidget);
      }
    });
  });

  group('RoleBadge', () {
    testWidgets('renders the role label', (tester) async {
      await pumpApp(tester, const RoleBadge(label: 'Ketua RT'));

      expect(find.text('Ketua RT'), findsOneWidget);
    });
  });
}
