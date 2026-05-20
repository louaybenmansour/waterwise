import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../../data/services/benchmark_service.dart';

class BenchmarkCard extends StatelessWidget {
  final BenchmarkResult result;
  const BenchmarkCard({super.key, required this.result});

  Color get _color {
    switch (result.categoryColor) {
      case 'success': return AppTheme.success;
      case 'warning': return AppTheme.warning;
      default:        return AppTheme.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = result.stats;
    final color = _color;
    final pct = result.percentile.clamp(0.0, 100.0);
    final vsMedian = result.vsMedianPct;
    final sign = vsMedian >= 0 ? '+' : '';

    return WwCard(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // En-tête
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(Icons.leaderboard_rounded, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Benchmark dataset', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text('${s.sampleCount} foyers analysés', style: const TextStyle(color: Color(0xFF4A6580), fontSize: 11)),
          ])),
          // Badge catégorie
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(result.category, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ]),

        const SizedBox(height: 20),

        // Percentile gauge
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Votre position', style: TextStyle(fontSize: 12, color: Color(0xFF4A6580))),
            RichText(text: TextSpan(
              text: '${pct.toStringAsFixed(0)}',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
              children: const [TextSpan(text: 'e percentile', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4A6580)))],
            )),
          ]),
          const SizedBox(height: 10),
          // Barre de percentile avec marqueur
          Stack(children: [
            // Fond dégradé vert → rouge
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 10,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [
                    AppTheme.success,
                    AppTheme.warning,
                    AppTheme.danger,
                  ]),
                ),
              ),
            ),
            // Marqueur position utilisateur
            Positioned(
              left: (pct / 100) * (MediaQuery.of(context).size.width - 80) - 6,
              top: -3,
              child: Container(
                width: 16, height: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6)],
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Économe', style: TextStyle(color: Color(0xFF4A6580), fontSize: 10)),
            const Text('Élevée', style: TextStyle(color: Color(0xFF4A6580), fontSize: 10)),
          ]),
        ]),

        const SizedBox(height: 20),
        const Divider(color: Color(0xFF1A2E42)),
        const SizedBox(height: 16),

        // Comparaison vs médiane
        Row(children: [
          Expanded(child: _CompareBox(
            label: 'Vs médiane dataset',
            value: '${sign}${vsMedian.toStringAsFixed(1)}%',
            sub: '${s.p50.toStringAsFixed(0)} L / jour',
            color: vsMedian <= 0 ? AppTheme.success : AppTheme.danger,
          )),
          const SizedBox(width: 10),
          Expanded(child: _CompareBox(
            label: 'Votre moyenne',
            value: '${result.userAvgPerDay.toStringAsFixed(0)} L',
            sub: 'par jour',
            color: color,
          )),
        ]),

        const SizedBox(height: 16),
        const Divider(color: Color(0xFF1A2E42)),
        const SizedBox(height: 16),

        // Moyennes dataset par pièce
        const Text('Moyennes dataset par pièce', style: TextStyle(fontSize: 12, color: Color(0xFF4A6580), fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(children: [
          _RoomAvg('Bain',    s.meanBathroom,  Icons.bathtub_outlined,                    AppTheme.accent),
          _RoomAvg('Cuisine', s.meanKitchen,   Icons.kitchen_outlined,                    AppTheme.warning),
          _RoomAvg('Buand.',  s.meanLaundry,   Icons.local_laundry_service_outlined,      AppTheme.indigo),
          _RoomAvg('Jardin',  s.meanGardening, Icons.grass_outlined,                      AppTheme.success),
        ]),
      ]),
    );
  }
}

class _CompareBox extends StatelessWidget {
  final String label, value, sub;
  final Color color;
  const _CompareBox({required this.label, required this.value, required this.sub, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A2E42)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 10, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(sub, style: const TextStyle(color: Color(0xFF3A5570), fontSize: 10)),
      ]),
    );
  }
}

class _RoomAvg extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;
  const _RoomAvg(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Expanded(child: Column(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 14),
      ),
      const SizedBox(height: 6),
      Text('${value.toStringAsFixed(0)}L', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      Text(label, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 10)),
    ]));
  }
}
