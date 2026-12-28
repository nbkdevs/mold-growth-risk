import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const MoldRiskApp());

class MoldRiskApp extends StatelessWidget {
  const MoldRiskApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mold Growth Risk Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD97706)), useMaterial3: true),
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
  double hoursWet = 28, tempF = 76, rh = 70;
  String material = 'carpet', airflow = 'none';

  Map<String, dynamic> calc() {
    final tempC = (tempF - 32) * 5 / 9;
    final gamma = (17.27 * tempC) / (237.7 + tempC) + log(max(1, rh) / 100);
    final dewF = ((237.7 * gamma) / (17.27 - gamma)) * 9 / 5 + 32;
    const matW = {'drywall': 1.3, 'carpet': 1.35, 'wood': 1.0, 'concrete': 0.65};
    const airW = {'none': 1.25, 'fans': 0.9, 'dehumidifier': 0.7};
    final tScore = min(45.0, (hoursWet / 48.0) * 38.0);
    final rScore = rh >= 60 ? min(35.0, (rh - 55.0) * 0.9) : max(0.0, (rh - 40.0) * 0.25);
    final fScore = (tempF >= 65 && tempF <= 90) ? 15.0 : (tempF >= 50 ? 8.0 : 3.0);
    final score = ((tScore + rScore + fScore) * (matW[material] ?? 1.0) * (airW[airflow] ?? 1.0)).round().clamp(0, 100);
    final band = score >= 75 ? 'Critical' : score >= 50 ? 'High' : score >= 28 ? 'Elevated' : 'Low';
    return {'score': score, 'band': band, 'dewF': dewF.toStringAsFixed(1), 'rem': max(0, (48 - hoursWet).round())};
  }

  @override
  Widget build(BuildContext context) {
    final r = calc();
    return Scaffold(
      appBar: AppBar(title: const Text('Mold Growth Risk Calculator')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
          Text('${r['score']} / 100', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold)),
          Text('${r['band']} Risk', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Dew Point: ${r['dewF']} °F  •  48h Window Left: ${r['rem']} hrs'),
        ]))),
        const SizedBox(height: 12),
        Text('Hours Since Exposure: ${hoursWet.round()} hrs'),
        Slider(value: hoursWet, min: 0, max: 120, onChanged: (v) => setState(() => hoursWet = v)),
        Text('Temperature: ${tempF.round()} °F'),
        Slider(value: tempF, min: 40, max: 100, onChanged: (v) => setState(() => tempF = v)),
        Text('Relative Humidity: ${rh.round()}%'),
        Slider(value: rh, min: 20, max: 100, onChanged: (v) => setState(() => rh = v)),
        const SizedBox(height: 12),
        const Text('General planning estimate only. Not a substitute for a professional inspection or medical advice.', style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    );
  }
}
