import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../providers/app_provider.dart';

class AddConsumptionPage extends ConsumerStatefulWidget {
  const AddConsumptionPage({super.key});
  @override
  ConsumerState<AddConsumptionPage> createState() => _AddConsumptionPageState();
}

class _AddConsumptionPageState extends ConsumerState<AddConsumptionPage> {
  DateTime _date = DateTime.now();
  final _bath    = TextEditingController(text: '0');
  final _kitchen = TextEditingController(text: '0');
  final _laundry = TextEditingController(text: '0');
  final _garden  = TextEditingController(text: '0');
  final _note    = TextEditingController();

  double _v(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;
  double get _total => _v(_bath) + _v(_kitchen) + _v(_laundry) + _v(_garden);

  Future<void> _save() async {
    final appState = ref.read(appProvider);
    if (appState.selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selectionnez d abord un foyer.')),
      );
      return;
    }
    await ref.read(appProvider.notifier).addEntry(
      date: _date, bathroom: _v(_bath), kitchen: _v(_kitchen),
      laundry: _v(_laundry), gardening: _v(_garden),
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _roomField(String label, IconData icon, Color color, TextEditingController c) {
    return WwCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        WwBadge(icon: icon, color: color),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          const Text('Litres', style: TextStyle(color: Color(0xFF4A6580), fontSize: 11)),
        ])),
        SizedBox(
          width: 90,
          child: TextField(
            controller: c,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              hintText: '0',
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle mesure'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          if (appState.selected != null)
            WwCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              gradient: LinearGradient(
                colors: [AppTheme.accent.withValues(alpha: 0.08), AppTheme.indigo.withValues(alpha: 0.04)],
              ),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.25)),
              child: Row(children: [
                const Icon(Icons.home_rounded, color: AppTheme.accent, size: 18),
                const SizedBox(width: 10),
                Text(appState.selected!.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                const Text('Foyer actif', style: TextStyle(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
            ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                builder: (c, child) => Theme(
                  data: Theme.of(c).copyWith(
                    colorScheme: Theme.of(c).colorScheme.copyWith(primary: AppTheme.accent),
                  ),
                  child: child!,
                ),
              );
              if (d != null) setState(() => _date = d);
            },
            child: WwCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                const WwBadge(icon: Icons.calendar_today_rounded, color: AppTheme.indigo, size: 16),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Date de la mesure', style: TextStyle(color: Color(0xFF4A6580), fontSize: 11)),
                  const SizedBox(height: 2),
                  Text(DateFormat('EEEE d MMMM y', 'fr').format(_date),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF2A4A62)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Consommation par piece',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
          const SizedBox(height: 12),
          _roomField('Salle de bain', Icons.bathtub_outlined, AppTheme.accent, _bath),
          const SizedBox(height: 10),
          _roomField('Cuisine', Icons.kitchen_outlined, AppTheme.warning, _kitchen),
          const SizedBox(height: 10),
          _roomField('Buanderie', Icons.local_laundry_service_outlined, AppTheme.indigo, _laundry),
          const SizedBox(height: 10),
          _roomField('Jardin', Icons.grass_outlined, AppTheme.success, _garden),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              hintText: 'Note (optionnel)',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: 24),
          WwCard(
            padding: const EdgeInsets.all(20),
            gradient: AppTheme.gradientAccent,
            border: Border.all(color: Colors.transparent),
            child: Row(children: [
              const Icon(Icons.water_drop_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 14),
              const Expanded(child: Text('Total mesure',
                  style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500))),
              Text('${_total.toStringAsFixed(1)} L',
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            ]),
          ),
          const SizedBox(height: 16),
          WwGradientButton(
            onPressed: _save,
            child: const Text('Enregistrer la mesure',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ],
      ),
    );
  }
}