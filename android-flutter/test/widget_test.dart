import 'package:flutter_test/flutter_test.dart';
import 'package:mold_growth_risk/calculator.dart';
import 'package:mold_growth_risk/main.dart';

void main() {
  test('high humidity delayed porous exposure yields Critical risk', () {
    final res = calculateMoldRisk(
      elapsedHours: 60,
      tempF: 80,
      relativeHumidity: 84,
      material: WetMaterial.drywallCarpet,
      activeDrying: false,
    );
    expect(res.score, greaterThanOrEqualTo(75));
    expect(res.tier, 'Critical');
    expect(res.hoursRemainingIn48hWindow, 0.0);
  });

  test('fresh spill on tile with active drying yields Low risk', () {
    final res = calculateMoldRisk(
      elapsedHours: 4,
      tempF: 70,
      relativeHumidity: 48,
      material: WetMaterial.tileConcrete,
      activeDrying: true,
    );
    expect(res.score, lessThan(28));
    expect(res.tier, 'Low');
    expect(res.hoursRemainingIn48hWindow, 44.0);
  });

  testWidgets('renders calculator UI and responds to preset tap', (tester) async {
    await tester.pumpWidget(const MoldGrowthRiskApp());
    expect(find.text('Mold Growth Risk Calculator'), findsOneWidget);
    await tester.tap(find.text('Delayed Flood (60h)'));
    await tester.pump();
    expect(find.textContaining('Critical'), findsOneWidget);
  });
}
