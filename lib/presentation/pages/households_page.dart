import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../providers/app_provider.dart';
import '../providers/auth_provider.dart';

class HouseholdsPage extends ConsumerWidget {
  const HouseholdsPage({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final occ = TextEditingController(text: '2');
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(24, 28, 24, MediaQuery.of(c).viewInsets.bottom + 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFF2A4A62), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(gradient: AppTheme.gradientAccent, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.home_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),
            const Text('Nouveau foyer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 24),
          TextField(
            controller: name,
            decoration: const InputDecoration(hintText: 'Nom (ex: Maison principale)', prefixIcon: Icon(Icons.home_outlined)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: occ,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "Nombre d'occupants", prefixIcon: Icon(Icons.group_outlined)),
          ),
          const SizedBox(height: 24),
          WwGradientButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              final userId = ref.read(authProvider).user!.id;
              await ref.read(appProvider.notifier).addHousehold(
                userId,
                name.text.trim(),
                int.tryParse(occ.text) ?? 1,
              );
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Ajouter le foyer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Mes foyers', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
              Text('${appState.households.length} foyer(s) enregistré(s)',
                  style: const TextStyle(color: Color(0xFF4A6580), fontSize: 13)),
            ])),
            Container(
              decoration: BoxDecoration(gradient: AppTheme.gradientAccent, borderRadius: BorderRadius.circular(14)),
              child: IconButton(
                onPressed: () => _add(context, ref),
                icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          Expanded(
            child: appState.households.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: AppTheme.surface2, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF1A2E42))),
                      child: const Icon(Icons.home_outlined, size: 48, color: Color(0xFF2A4A62)),
                    ),
                    const SizedBox(height: 16),
                    const Text('Aucun foyer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    const Text('Touchez + pour en ajouter un.', style: TextStyle(color: Color(0xFF4A6580))),
                  ]))
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 110),
                    itemCount: appState.households.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final h = appState.households[i];
                      final sel = h.id == appState.selected?.id;
                      return GestureDetector(
                        onTap: () => ref.read(appProvider.notifier).selectHousehold(h),
                        child: WwCard(
                          padding: const EdgeInsets.all(16),
                          gradient: sel ? LinearGradient(
                            colors: [AppTheme.accent.withValues(alpha: 0.08), AppTheme.indigo.withValues(alpha: 0.04)],
                          ) : null,
                          border: sel
                              ? Border.all(color: AppTheme.accent.withValues(alpha: 0.4), width: 1.5)
                              : Border.all(color: const Color(0xFF1A2E42)),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: sel ? AppTheme.gradientAccent : null,
                                color: sel ? null : AppTheme.surface2,
                                borderRadius: BorderRadius.circular(12),
                                border: sel ? null : Border.all(color: const Color(0xFF1A2E42)),
                              ),
                              child: Icon(Icons.home_rounded, color: sel ? Colors.white : const Color(0xFF4A6580), size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(h.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text('${h.occupants} occupant(s)', style: const TextStyle(color: Color(0xFF4A6580), fontSize: 12)),
                            ])),
                            if (sel)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('Actif', style: TextStyle(color: AppTheme.accent, fontSize: 11, fontWeight: FontWeight.w700)),
                              ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 18),
                              color: AppTheme.danger,
                              onPressed: () => _confirmDelete(context, ref, h.id, h.name),
                            ),
                          ]),
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppTheme.surface1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Supprimer le foyer', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Supprimer "$name" ? Toutes les mesures associées seront perdues.',
            style: const TextStyle(color: Color(0xFF4A6580))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              ref.read(appProvider.notifier).deleteHousehold(id);
              Navigator.pop(c);
            },
            child: const Text('Supprimer', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}
