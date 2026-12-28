import 'dart:math';

enum WetMaterial {
  drywallCarpet('Drywall / Carpet + Pad', 1.35),
  woodFraming('Hardwood / Framing Lumber', 1.15),
  plasterMasonry('Plaster / Masonry', 0.90),
  tileConcrete('Tile / Sealed Concrete', 0.60);

  const WetMaterial(this.label, this.porosityFactor);
  final String label;
  final double porosityFactor;
}

class MoldRiskResult {
  const MoldRiskResult({
    required this.score,
    required this.tier,
    required this.dewPointF,
    required this.hoursRemainingIn48hWindow,
    required this.targetRhPercent,
    required this.actions,
  });

  final int score;
  final String tier;
  final double dewPointF;
  final double hoursRemainingIn48hWindow;
  final int targetRhPercent;
  final List<String> actions;
}

/// Estimates indoor mold growth risk (0-100) from elapsed wet hours, temperature,
/// relative humidity, material porosity, and active airflow/dehumidification.
MoldRiskResult calculateMoldRisk({
  required double elapsedHours,
  required double tempF,
  required double relativeHumidity,
  required WetMaterial material,
  bool activeDrying = false,
}) {
  final hrs = elapsedHours.clamp(0.0, 240.0);
  final rh = relativeHumidity.clamp(10.0, 100.0);
  final tempC = (tempF - 32.0) * 5.0 / 9.0;

  // Magnus-Tetens dew point approximation
  const a = 17.27;
  const b = 237.7;
  final alpha = ((a * tempC) / (b + tempC)) + log(rh / 100.0);
  final dewC = (b * alpha) / (a - alpha);
  final dewF = double.parse(((dewC * 9.0 / 5.0) + 32.0).toStringAsFixed(1));

  final timePts = min(45.0, (hrs / 48.0) * 38.0);
  final rhPts = rh <= 50 ? 4.0 : min(35.0, (rh - 50.0) * 0.85);
  final tempPts = (tempF >= 68 && tempF <= 86) ? 14.0 : (tempF >= 55 ? 8.0 : 3.0);
  final raw = (timePts + rhPts + tempPts) * material.porosityFactor * (activeDrying ? 0.78 : 1.0);
  final score = raw.round().clamp(5, 100);

  final tier = score >= 75
      ? 'Critical'
      : score >= 50
          ? 'High'
          : score >= 28
              ? 'Moderate'
              : 'Low';

  final remaining = double.parse(max(0.0, 48.0 - hrs).toStringAsFixed(1));
  final targetRh = rh > 65 ? 45 : 50;

  final actions = <String>[
    if (remaining > 0)
      'EPA 24-48h drying window: approximately ${remaining.toStringAsFixed(1)} hours remaining.'
    else
      'Past the 48-hour EPA drying window — inspect concealed cavities behind baseboards and carpet pad.',
    'Lower indoor relative humidity below $targetRh% using continuous dehumidification and air movers.',
    if (material == WetMaterial.drywallCarpet)
      'Porous drywall and carpet pad hold moisture rapidly; check moisture readings before deciding to salvage.',
    if (dewF >= tempF - 5)
      'Surface condensation risk is elevated (dew point ${dewF.toStringAsFixed(1)}°F close to air temp).',
    'Document wet areas with dated photos and monitor daily humidity readings.',
  ];

  return MoldRiskResult(
    score: score,
    tier: tier,
    dewPointF: dewF,
    hoursRemainingIn48hWindow: remaining,
    targetRhPercent: targetRh,
    actions: actions,
  );
}
