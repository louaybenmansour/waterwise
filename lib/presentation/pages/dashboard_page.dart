// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/benchmark_card.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appProvider);
    final authState = ref.watch(authProvider);
    final appNotifier = ref.read(appProvider.notifier);
    final h = appState.selected;

    return SafeArea(
      child: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface2,
        onRefresh: () async {
          if (authState.user != null) {
            await appNotifier.loadForUser(authState.user!.id);
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          children: [
            _DashHeader(authState: authState),
            const SizedBox(height: 24),
            if (h == null)
              _DashEmpty()
            else ...[
              _DashHouseholdSelector(appState: appState, appNotifier: appNotifier),
              const SizedBox(height: 24),
              _DashKpiGrid(appNotifier: appNotifier),
              const SizedBox(height: 28),
              WwSectionTitle('Tendance 14 derniers jours'),
              const SizedBox(height: 14),
              _DashTrendChart(entries: appState.entries),
              const SizedBox(height: 28),
              WwSectionTitle('Repartition par piece'),
              const SizedBox(height: 14),
              _DashBreakdown(entries: appState.entries),
              const SizedBox(height: 28),
              WwSectionTitle('Derniere entree'),
              const SizedBox(height: 14),
              if (appState.entries.isNotEmpty)
                _DashLastEntry(entry: appState.entries.first)
              else
                _DashInfoCard('Ajoutez votre premiere mesure.'),
              const SizedBox(height: 28),
              WwSectionTitle('Benchmark dataset'),
              const SizedBox(height: 14),
              _DashBenchmark(appNotifier: appNotifier),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashHeader extends StatelessWidget {
  final AuthState authState;
  const _DashHeader({required this.authState});
  @override
  Widget build(BuildContext context) {
    final name = authState.user?.name ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    return Row(children: [
      Container(
        width: 44, height: 44,
        decoration: BoxDecoration(gradient: AppTheme.gradientAccent, borderRadius: BorderRadius.circular(14)),
        child: Center(child: Text(initial, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18))),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Bonjour', style: TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
        Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
      ])),
      Container(
        decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF1A2E42))),
        child: IconButton(icon: const Icon(Icons.notifications_outlined, size: 20), onPressed: () {}, color: const Color(0xFF4A7FA5)),
      ),
    ]);
  }
}

class _DashEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return WwCard(
      padding: const EdgeInsets.all(32),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: AppTheme.gradientAccent, borderRadius: BorderRadius.circular(20)),
          child: const Icon(Icons.home_rounded, size: 36, color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text('Aucun foyer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('Commencez par ajouter un foyer dans l onglet Foyers.',
            textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF4A6580), height: 1.5)),
      ]),
    );
  }
}

class _DashHouseholdSelector extends StatelessWidget {
  final AppState appState;
  final AppNotifier appNotifier;
  const _DashHouseholdSelector({required this.appState, required this.appNotifier});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: appState.households.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final h = appState.households[i];
          final sel = h.id == appState.selected?.id;
          return GestureDetector(
            onTap: () => appNotifier.selectHousehold(h),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: sel ? AppTheme.gradientAccent : null,
                color: sel ? null : AppTheme.surface2,
                borderRadius: BorderRadius.circular(20),
                border: sel ? null : Border.all(color: const Color(0xFF1A2E42)),
              ),
              child: Row(children: [
                Icon(Icons.home_rounded, size: 14, color: sel ? Colors.white : const Color(0xFF4A6580)),
                const SizedBox(width: 6),
                Text(h.name, style: TextStyle(color: sel ? Colors.white : const Color(0xFF8AAFC8), fontWeight: FontWeight.w600, fontSize: 13)),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _DashKpiGrid extends StatelessWidget {
  final AppNotifier appNotifier;
  const _DashKpiGrid({required this.appNotifier});
  @override
  Widget build(BuildContext context) {
    final items = [
      (label: 'Ce mois', value: '${appNotifier.totalThisMonth.toStringAsFixed(0)} L', icon: Icons.calendar_month_rounded, gradient: AppTheme.gradientAccent),
      (label: '7 derniers jours', value: '${appNotifier.totalLast7.toStringAsFixed(0)} L', icon: Icons.water_drop_rounded, gradient: const LinearGradient(colors: [AppTheme.indigo, Color(0xFF8B5CF6)])),
      (label: 'Moy. / jour', value: '${appNotifier.averagePerDay.toStringAsFixed(0)} L', icon: Icons.show_chart_rounded, gradient: AppTheme.gradientSuccess),
      (label: 'Fuites', value: appNotifier.leakCount.toString(), icon: Icons.warning_rounded, gradient: AppTheme.gradientDanger),
    ];
    return GridView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.55),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        return WwCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: item.gradient, borderRadius: BorderRadius.circular(10)), child: Icon(item.icon, color: Colors.white, size: 16)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              const SizedBox(height: 2),
              Text(item.label, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 11, fontWeight: FontWeight.w500)),
            ]),
          ]),
        );
      },
    );
  }
}

class _DashTrendChart extends StatelessWidget {
  final List entries;
  const _DashTrendChart({required this.entries});
  @override
  Widget build(BuildContext context) {
    final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
    final take = sorted.length > 14 ? sorted.sublist(sorted.length - 14) : sorted;
    final spots = <FlSpot>[];
    for (var i = 0; i < take.length; i++) {
      spots.add(FlSpot(i.toDouble(), take[i].total));
    }
    if (spots.isEmpty) return const _DashInfoCard('Pas encore de donnees.');
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    return WwCard(
      padding: const EdgeInsets.fromLTRB(12, 20, 16, 12),
      child: SizedBox(
        height: 180,
        child: LineChart(LineChartData(
          minY: 0, maxY: maxY * 1.2,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: maxY / 3, getDrawingHorizontalLine: (_) => const FlLine(color: Color(0xFF1A2E42), strokeWidth: 1)),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: take.length <= 7,
              getTitlesWidget: (v, _) {
                final idx = v.toInt();
                if (idx < 0 || idx >= take.length) return const SizedBox();
                return Padding(padding: const EdgeInsets.only(top: 6), child: Text(DateFormat('d/M').format(take[idx].date), style: const TextStyle(color: Color(0xFF3A5570), fontSize: 10)));
              },
            )),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppTheme.surface3,
              tooltipRoundedRadius: 10,
              getTooltipItems: (spots) => spots.map((s) => LineTooltipItem('${s.y.toStringAsFixed(0)} L', const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700, fontSize: 12))).toList(),
            ),
          ),
          lineBarsData: [LineChartBarData(
            spots: spots, isCurved: true, curveSmoothness: 0.35, barWidth: 2.5, color: AppTheme.accent,
            dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(radius: 3, color: AppTheme.accent, strokeWidth: 0)),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppTheme.accent.withValues(alpha: 0.2), AppTheme.accent.withValues(alpha: 0.0)])),
          )],
        )),
      ),
    );
  }
}

class _DashBreakdown extends StatelessWidget {
  final List entries;
  const _DashBreakdown({required this.entries});
  @override
  Widget build(BuildContext context) {
    double b = 0, k = 0, l = 0, g = 0;
    for (final e in entries) { b += e.bathroom; k += e.kitchen; l += e.laundry; g += e.gardening; }
    final total = (b + k + l + g).clamp(1.0, double.infinity);
    final rows = [
      (label: 'Salle de bain', val: b, color: AppTheme.accent,  icon: Icons.bathtub_outlined),
      (label: 'Cuisine',       val: k, color: AppTheme.warning,  icon: Icons.kitchen_outlined),
      (label: 'Buanderie',     val: l, color: AppTheme.indigo,   icon: Icons.local_laundry_service_outlined),
      (label: 'Jardin',        val: g, color: AppTheme.success,  icon: Icons.grass_outlined),
    ];
    return WwCard(
      child: Column(children: rows.map((r) {
        final pct = r.val / total;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            WwBadge(icon: r.icon, color: r.color, size: 16),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(r.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text('${r.val.toStringAsFixed(0)} L', style: const TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: pct, minHeight: 5, backgroundColor: const Color(0xFF1A2E42), valueColor: AlwaysStoppedAnimation(r.color))),
            ])),
          ]),
        );
      }).toList()),
    );
  }
}

class _DashLastEntry extends StatelessWidget {
  final dynamic entry;
  const _DashLastEntry({required this.entry});
  @override
  Widget build(BuildContext context) {
    return WwCard(
      gradient: LinearGradient(colors: [AppTheme.accent.withValues(alpha: 0.08), AppTheme.indigo.withValues(alpha: 0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      border: Border.all(color: AppTheme.accent.withValues(alpha: 0.2)),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(gradient: AppTheme.gradientAccent, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.water_drop_rounded, color: Colors.white, size: 22)),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(DateFormat('EEEE d MMM y', 'fr').format(entry.date), style: const TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
          const SizedBox(height: 4),
          Text('${entry.total.toStringAsFixed(0)} L au total', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: Color(0xFF2A4A62)),
      ]),
    );
  }
}

class _DashInfoCard extends StatelessWidget {
  final String text;
  const _DashInfoCard(this.text);
  @override
  Widget build(BuildContext context) {
    return WwCard(
      child: Row(children: [
        const Icon(Icons.info_outline_rounded, color: Color(0xFF3A5570), size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 13))),
      ]),
    );
  }
}

class _DashBenchmark extends StatelessWidget {
  final AppNotifier appNotifier;
  const _DashBenchmark({required this.appNotifier});
  @override
  Widget build(BuildContext context) {
    final result = appNotifier.benchmarkResult;
    if (result == null) {
      return const WwCard(
        child: Row(children: [
          Icon(Icons.leaderboard_rounded, color: Color(0xFF3A5570), size: 18),
          SizedBox(width: 12),
          Expanded(child: Text('Ajoutez des mesures pour voir votre benchmark.', style: TextStyle(color: Color(0xFF4A6580), fontSize: 13))),
        ]),
      );
    }
    return BenchmarkCard(result: result);
  }
}
