import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test_utils.dart';

void main() {
  group('StatusPill', () {
    testWidgets('renders every tone with its text label', (tester) async {
      for (final tone in StatusTone.values) {
        await pumpApp(tester, StatusPill(label: tone.name, tone: tone));
        expect(find.text(tone.name), findsOneWidget);
      }
    });

    testWidgets('renders an optional icon', (tester) async {
      await pumpApp(
        tester,
        const StatusPill(
          label: 'Lunas',
          tone: StatusTone.success,
          icon: Icons.check,
        ),
      );

      expect(find.text('Lunas'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });

  group('KpiSummaryBanner', () {
    testWidgets('renders all metrics', (tester) async {
      await pumpApp(
        tester,
        const KpiSummaryBanner(
          metrics: [
            KpiMetric(value: '6', label: 'Jumlah RT'),
            KpiMetric(value: '6', label: 'Ketua RT Aktif'),
            KpiMetric(value: '192 KK', label: 'Total Warga'),
          ],
        ),
      );

      expect(find.text('6'), findsNWidgets(2));
      expect(find.text('192 KK'), findsOneWidget);
      expect(find.text('Jumlah RT'), findsOneWidget);
      expect(find.text('Total Warga'), findsOneWidget);
    });
  });
}
