import 'package:flutter/services.dart';

/// Statistiques calculées à partir du dataset CSV
class DatasetStats {
  final double p25, p50, p75, p90, p95;
  final double meanTotal;
  final double meanBathroom, meanKitchen, meanLaundry, meanGardening;
  final int sampleCount;

  const DatasetStats({
    required this.p25,
    required this.p50,
    required this.p75,
    required this.p90,
    required this.p95,
    required this.meanTotal,
    required this.meanBathroom,
    required this.meanKitchen,
    required this.meanLaundry,
    required this.meanGardening,
    required this.sampleCount,
  });
}

/// Résultat du positionnement de l'utilisateur vs dataset
class BenchmarkResult {
  /// Percentile de l'utilisateur (0–100)
  final double percentile;

  /// Différence en % par rapport à la médiane du dataset
  final double vsMedianPct;

  /// Différence en % par rapport à la moyenne du dataset
  final double vsMeanPct;

  /// Statistiques brutes du dataset
  final DatasetStats stats;

  /// Valeur journalière moyenne de l'utilisateur
  final double userAvgPerDay;

  const BenchmarkResult({
    required this.percentile,
    required this.vsMedianPct,
    required this.vsMeanPct,
    required this.stats,
    required this.userAvgPerDay,
  });

  /// Catégorie de consommation
  String get category {
    if (percentile <= 25) return 'Très économe';
    if (percentile <= 50) return 'Économe';
    if (percentile <= 75) return 'Dans la moyenne';
    if (percentile <= 90) return 'Élevée';
    return 'Très élevée';
  }

  /// Couleur associée (hex string pour usage dans le thème)
  String get categoryColor {
    if (percentile <= 25) return 'success';
    if (percentile <= 50) return 'success';
    if (percentile <= 75) return 'warning';
    if (percentile <= 90) return 'danger';
    return 'danger';
  }
}

class BenchmarkService {
  DatasetStats? _stats;
  bool get loaded => _stats != null;
  DatasetStats? get stats => _stats;

  /// Charge et parse le CSV, calcule les statistiques globales
  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/household_water_consumption.csv');
    final lines = raw.trim().split('\n');

    // Indices des colonnes
    final header = lines.first.split(',');
    final iTotal    = header.indexOf('Total_Liters');
    final iBath     = header.indexOf('Bathroom_Liters');
    final iKitchen  = header.indexOf('Kitchen_Liters');
    final iLaundry  = header.indexOf('Laundry_Liters');
    final iGarden   = header.indexOf('Gardening_Liters');

    final totals   = <double>[];
    double sumBath = 0, sumKitchen = 0, sumLaundry = 0, sumGarden = 0;

    for (var i = 1; i < lines.length; i++) {
      final cols = lines[i].split(',');
      if (cols.length <= iTotal) continue;
      final t = double.tryParse(cols[iTotal].trim());
      final b = double.tryParse(cols[iBath].trim());
      final k = double.tryParse(cols[iKitchen].trim());
      final l = double.tryParse(cols[iLaundry].trim());
      final g = double.tryParse(cols[iGarden].trim());
      if (t == null) continue;
      totals.add(t);
      sumBath    += b ?? 0;
      sumKitchen += k ?? 0;
      sumLaundry += l ?? 0;
      sumGarden  += g ?? 0;
    }

    totals.sort();
    final n = totals.length;

    _stats = DatasetStats(
      p25: _percentile(totals, 25),
      p50: _percentile(totals, 50),
      p75: _percentile(totals, 75),
      p90: _percentile(totals, 90),
      p95: _percentile(totals, 95),
      meanTotal:    totals.reduce((a, b) => a + b) / n,
      meanBathroom: sumBath    / n,
      meanKitchen:  sumKitchen / n,
      meanLaundry:  sumLaundry / n,
      meanGardening: sumGarden / n,
      sampleCount:  n,
    );
  }

  /// Compare la moyenne journalière de l'utilisateur au dataset
  BenchmarkResult? compare(double userAvgPerDay) {
    if (_stats == null) return null;
    final s = _stats!;

    // Percentile de l'utilisateur dans la distribution du dataset
    // On cherche combien de valeurs du dataset sont <= userAvgPerDay
    // On utilise les percentiles connus pour interpoler
    final pct = _estimatePercentile(userAvgPerDay, s);

    final vsMedian = s.p50 > 0 ? ((userAvgPerDay - s.p50) / s.p50) * 100 : 0.0;
    final vsMean   = s.meanTotal > 0 ? ((userAvgPerDay - s.meanTotal) / s.meanTotal) * 100 : 0.0;

    return BenchmarkResult(
      percentile: pct,
      vsMedianPct: vsMedian,
      vsMeanPct: vsMean,
      stats: s,
      userAvgPerDay: userAvgPerDay,
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  double _percentile(List<double> sorted, double p) {
    if (sorted.isEmpty) return 0;
    final idx = (p / 100) * (sorted.length - 1);
    final lo = idx.floor();
    final hi = idx.ceil();
    if (lo == hi) return sorted[lo];
    return sorted[lo] + (sorted[hi] - sorted[lo]) * (idx - lo);
  }

  /// Estime le percentile d'une valeur par interpolation linéaire
  double _estimatePercentile(double value, DatasetStats s) {
    // Points de référence connus : (valeur, percentile)
    final points = [
      (0.0, 0.0),
      (s.p25, 25.0),
      (s.p50, 50.0),
      (s.p75, 75.0),
      (s.p90, 90.0),
      (s.p95, 95.0),
      (s.p95 * 1.5, 100.0),
    ];

    if (value <= points.first.$1) return 0.0;
    if (value >= points.last.$1)  return 100.0;

    for (var i = 0; i < points.length - 1; i++) {
      final (v0, p0) = points[i];
      final (v1, p1) = points[i + 1];
      if (value >= v0 && value <= v1) {
        final t = (v1 - v0) > 0 ? (value - v0) / (v1 - v0) : 0.0;
        return p0 + t * (p1 - p0);
      }
    }
    return 100.0;
  }
}
