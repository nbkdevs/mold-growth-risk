import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator.dart';

void main() => runApp(const MoldGrowthRiskApp());

class MoldGrowthRiskApp extends StatelessWidget {
  const MoldGrowthRiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mold Growth Risk Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD97706)),
        useMaterial3: true,
      ),
      home: const MoldRiskHome(),
    );
  }
}

class MoldRiskHome extends StatefulWidget {
  const MoldRiskHome({super.key});

  @override
  State<MoldRiskHome> createState() => _MoldRiskHomeState();
}

class _MoldRiskHomeState extends State<MoldRiskHome> {
  double _hours = 28;
  double _tempF = 76;
  double _rh = 74;
  WetMaterial _material = WetMaterial.drywallCarpet;
  bool _activeDrying = false;

  void _applyPreset(double h, double t, double r, WetMaterial m, bool d) {
    setState(() {
      _hours = h;
      _tempF = t;
      _rh = r;
      _material = m;
      _activeDrying = d;
    });
  }

  Color _tierColor(String tier) {
    switch (tier) {
      case 'Critical':
        return const Color(0xFFB91C1C);
      case 'High':
        return const Color(0xFFD97706);
      case 'Moderate':
        return const Color(0xFF0369A1);
      default:
        return const Color(0xFF15803D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = calculateMoldRisk(
      elapsedHours: _hours,
      tempF: _tempF,
      relativeHumidity: _rh,
      material: _material,
      activeDrying: _activeDrying,
    );
    final tierColor = _tierColor(res.tier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mold Growth Risk Calculator'),
        backgroundColor: const Color(0xFF1C2536),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('Fresh Spill (6h)'),
                onPressed: () => _applyPreset(6, 72, 55, WetMaterial.tileConcrete, true),
              ),
              ActionChip(
                label: const Text('Overnight Leak (28h)'),
                onPressed: () => _applyPreset(28, 76, 74, WetMaterial.drywallCarpet, false),
              ),
              ActionChip(
                label: const Text('Delayed Flood (60h)'),
                onPressed: () => _applyPreset(60, 80, 84, WetMaterial.drywallCarpet, false),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: tierColor.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: tierColor, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Risk Tier: ${res.tier}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: tierColor)),
                      Text('${res.score} / 100', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: tierColor)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: res.score / 100.0, color: tierColor, backgroundColor: Colors.black12, minHeight: 8),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _metric('Dew Point', '${res.dewPointF}°F'),
                      _metric('48h Window Left', '${res.hoursRemainingIn48hWindow}h'),
                      _metric('Target RH', '<${res.targetRhPercent}%'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Exposure Conditions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  Text('Hours Since Water Exposure: ${_hours.round()} hrs'),
                  Slider(value: _hours, min: 0, max: 120, divisions: 120, onChanged: (v) => setState(() => _hours = v)),
                  Text('Indoor Temperature: ${_tempF.round()}°F'),
                  Slider(value: _tempF, min: 45, max: 95, divisions: 50, onChanged: (v) => setState(() => _tempF = v)),
                  Text('Relative Humidity: ${_rh.round()}%'),
                  Slider(value: _rh, min: 25, max: 98, divisions: 73, onChanged: (v) => setState(() => _rh = v)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<WetMaterial>(
                    key: ValueKey(_material),
                    initialValue: _material,
                    decoration: const InputDecoration(labelText: 'Primary Wet Material', border: OutlineInputBorder()),
                    items: WetMaterial.values.map((m) => DropdownMenuItem(value: m, child: Text(m.label))).toList(),
                    onChanged: (v) { if (v != null) setState(() => _material = v); },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active Dehumidification / Air Movers Running'),
                    value: _activeDrying,
                    onChanged: (v) => setState(() => _activeDrying = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prioritized Next Steps', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  for (final step in res.actions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(child: Text(step)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () {
                      final summary = 'Mold Risk: ${res.score}/100 (${res.tier}) | Dew Point: ${res.dewPointF}°F | 48h Window Left: ${res.hoursRemainingIn48hWindow}h | Material: ${_material.label}';
                      Clipboard.setData(ClipboardData(text: summary));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Summary copied to clipboard')));
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy Assessment Summary'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'General informational guidance only. Makes no health claims or insurance coverage promises and is not a substitute for a professional inspection.',
            style: TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String val) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      );
}
