import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class PredictionResult {
  final double predictedTotal;
  final double actualTotal;
  final double residual, zScore;
  final bool leak;
  final double leakProbability;
  final String explanation;
  PredictionResult({
    required this.predictedTotal, required this.actualTotal,
    required this.residual, required this.zScore,
    required this.leak, required this.leakProbability, required this.explanation,
  });
}

class MlService {
  Map<String, dynamic>? _m;

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/models/model.json');
    _m = jsonDecode(raw) as Map<String, dynamic>;
  }

  bool get loaded => _m != null;

  Map<String, dynamic> get regression => _m!['regression'] as Map<String, dynamic>;
  Map<String, dynamic> get classifier => _m!['leak_classifier'] as Map<String, dynamic>;
  Map<String, dynamic> get globalStats => _m!['global_stats'] as Map<String, dynamic>;

  double predictTotal({
    required double bathroom, required double kitchen,
    required double laundry, required double gardening,
    required DateTime date,
  }) {
    final c = List<double>.from(regression['coef']);
    final b = (regression['intercept'] as num).toDouble();
    final feats = [bathroom, kitchen, laundry, gardening, date.weekday - 1.0, date.month.toDouble()];
    double y = b;
    for (var i = 0; i < c.length; i++) { y += c[i] * feats[i]; }
    return y;
  }

  /// Classifieur logistique de fuite -> [0,1]
  double leakProbability({
    required double bathroom, required double kitchen,
    required double laundry, required double gardening,
  }) {
    final mean = List<double>.from(classifier['scaler_mean']);
    final scale = List<double>.from(classifier['scaler_scale']);
    final coef = List<double>.from(classifier['coef']);
    final inter = (classifier['intercept'] as num).toDouble();
    final total = bathroom + kitchen + laundry + gardening;
    final feats = [bathroom, kitchen, laundry, gardening, total];
    double z = inter;
    for (var i = 0; i < coef.length; i++) {
      final s = (feats[i] - mean[i]) / (scale[i] == 0 ? 1 : scale[i]);
      z += coef[i] * s;
    }
    return 1.0 / (1.0 + exp(-z));
  }

  PredictionResult analyze({
    required double bathroom, required double kitchen,
    required double laundry, required double gardening,
    required DateTime date,
  }) {
    final actual = bathroom + kitchen + laundry + gardening;
    final pred = predictTotal(bathroom: bathroom, kitchen: kitchen, laundry: laundry, gardening: gardening, date: date);
    final residual = actual - pred;
    final std = (globalStats['std_total'] as num).toDouble();
    final z = std == 0 ? 0.0 : residual / std;
    final p = leakProbability(bathroom: bathroom, kitchen: kitchen, laundry: laundry, gardening: gardening);
    final leak = p >= 0.5;
    final p95 = (globalStats['p95_total'] as num).toDouble();
    final hint = StringBuffer();
    if (leak) {
      hint.write('Fuite detectee (probabilite ${(p * 100).toStringAsFixed(1)}%). ');
      final parts = {'Salle de bain': bathroom, 'Cuisine': kitchen, 'Buanderie': laundry, 'Jardin': gardening};
      final top = parts.entries.reduce((a, b) => a.value > b.value ? a : b);
      hint.write('Cause probable : ${top.key} (${top.value.toStringAsFixed(0)} L). ');
      if (actual > p95) hint.write('Consommation au-dessus du 95e percentile global.');
    } else {
      hint.write('Aucune fuite detectee (probabilite ${(p * 100).toStringAsFixed(1)}%). Consommation dans la norme.');
    }
    return PredictionResult(
      predictedTotal: pred, actualTotal: actual,
      residual: residual, zScore: z,
      leak: leak, leakProbability: p,
      explanation: hint.toString(),
    );
  }
}
