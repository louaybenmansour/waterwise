import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../../data/services/ml_service.dart';
import '../providers/app_provider.dart';

class LeakPage extends ConsumerStatefulWidget {
  const LeakPage({super.key});
  @override
  ConsumerState<LeakPage> createState() => _LeakPageState();
}

class _LeakPageState extends ConsumerState<LeakPage> {
  final _bath    = TextEditingController();
  final _kitchen = TextEditingController();
  final _laundry = TextEditingController();
  final _garden  = TextEditingController();
  PredictionResult? _result;
  bool _analyzing = false;

  double _v(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  Future<void> _run() async {
    setState(() { _analyzing = true; _result = null; });
    await Future.delayed(const Duration(milliseconds: 400));
    final ml = ref.read(appProvider.notifier).ml;
    if (!mounted) return;
    setState(() {
      _result = ml.analyze(
        bathroom: _v(_bath), kitchen: _v(_kitchen),
        laundry: _v(_laundry), gardening: _v(_garden),
        date: DateTime.now(),
      );
      _analyzing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appProvider);
    final appNotifier = ref.read(appProvider.notifier);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(gradient: AppTheme.gradientDanger, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.radar_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Détection de fuite', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
              Text('Analyse ML en temps réel', style: TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
            ])),
          ]),
          const SizedBox(height: 24),
          WwCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('Saisir les valeurs', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF4A6580))),
              const SizedBox(height: 16),
              _inputRow('Salle de bain', Icons.bathtub_outlined, AppTheme.accent, _bath),
              const SizedBox(height: 10),
              _inputRow('Cuisine', Icons.kitchen_outlined, AppTheme.warning, _kitchen),
              const SizedBox(height: 10),
              _inputRow('Buanderie', Icons.local_laundry_service_outlined, AppTheme.indigo, _laundry),
              const SizedBox(height: 10),
              _inputRow('Jardin', Icons.grass_outlined, AppTheme.success, _garden),
              const SizedBox(height: 20),
              WwGradientButton(
                onPressed: _analyzing ? null : _run,
                gradient: AppTheme.gradientDanger,
                child: _analyzing
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.analytics_rounded, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Analyser', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                      ]),
              ),
            ]),
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            _ResultCard(result: _result!),
          ],
          const SizedBox(height: 32),
          WwSectionTitle('Historique du foyer',
              trailing: Text('${appState.entries.take(20).length} entrées',
                  style: const TextStyle(color: Color(0xFF4A6580), fontSize: 12))),
          const SizedBox(height: 14),
          if (appState.entries.isEmpty)
            const WwCard(child: Row(children: [
              Icon(Icons.history_rounded, color: Color(0xFF3A5570), size: 18),
              SizedBox(width: 12),
              Text('Pas d\'historique pour ce foyer.', style: TextStyle(color: Color(0xFF4A6580), fontSize: 13)),
            ]))
          else
            ...appState.entries.take(20).map((e) {
              final p = appNotifier.ml.leakProbability(
                bathroom: e.bathroom, kitchen: e.kitchen,
                laundry: e.laundry, gardening: e.gardening,
              );
              final leak = p >= 0.5;
              final color = leak ? AppTheme.danger : AppTheme.success;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WwCard(
                  padding: const EdgeInsets.all(14),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(leak ? Icons.warning_rounded : Icons.check_circle_rounded, color: color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(DateFormat('d MMM y', 'fr').format(e.date),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text('${e.total.toStringAsFixed(0)} L  ·  ${(p * 100).toStringAsFixed(1)}% fuite',
                          style: const TextStyle(color: Color(0xFF4A6580), fontSize: 11)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(leak ? 'FUITE' : 'OK',
                          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _inputRow(String label, IconData icon, Color color, TextEditingController c) {
    return Row(children: [
      WwBadge(icon: icon, color: color, size: 16),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
      SizedBox(
        width: 90,
        child: TextField(
          controller: c,
          textAlign: TextAlign.right,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          decoration: const InputDecoration(
            hintText: '0 L',
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ),
    ]);
  }
}

class _ResultCard extends StatelessWidget {
  final PredictionResult result;
  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final leak = result.leak;
    final color = leak ? AppTheme.danger : AppTheme.success;
    final gradient = leak ? AppTheme.gradientDanger : AppTheme.gradientSuccess;

    return WwCard(
      gradient: LinearGradient(
        colors: [color.withValues(alpha: 0.12), color.withValues(alpha: 0.04)],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
      border: Border.all(color: color.withValues(alpha: 0.3)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(12)),
            child: Icon(leak ? Icons.warning_rounded : Icons.verified_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(leak ? 'FUITE DÉTECTÉE' : 'CONSOMMATION NORMALE',
                style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
            Text('Probabilité : ${(result.leakProbability * 100).toStringAsFixed(1)}%',
                style: const TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(10)),
            child: Text(leak ? '1' : '0',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 16),
        const Divider(color: Color(0xFF1A2E42)),
        const SizedBox(height: 12),
        Row(children: [
          _Metric('Mesuré', '${result.actualTotal.toStringAsFixed(1)} L'),
          const SizedBox(width: 12),
          _Metric('Prédit', '${result.predictedTotal.toStringAsFixed(1)} L'),
          const SizedBox(width: 12),
          _Metric('Z-score', result.zScore.toStringAsFixed(2)),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF0A1628), borderRadius: BorderRadius.circular(10)),
          child: Text(result.explanation,
              style: const TextStyle(color: Color(0xFF8AAFC8), fontSize: 12, height: 1.6)),
        ),
      ]),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label, value;
  const _Metric(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 10)),
      ]),
    ));
  }
}
