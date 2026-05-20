import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ww_card.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import 'auth/login_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final appState  = ref.watch(appProvider);
    final appNotifier = ref.read(appProvider.notifier);
    final u    = authState.user;
    final name = u?.name ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          WwCard(
            padding: const EdgeInsets.all(24),
            gradient: LinearGradient(
              colors: [AppTheme.accent.withValues(alpha: 0.06), AppTheme.indigo.withValues(alpha: 0.04)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppTheme.accent.withValues(alpha: 0.15)),
            child: Column(children: [
              Stack(alignment: Alignment.center, children: [
                Container(
                  width: 88, height: 88,
                  decoration: const BoxDecoration(
                    gradient: AppTheme.gradientAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                Container(
                  width: 82, height: 82,
                  decoration: BoxDecoration(
                    color: AppTheme.bgDark,
                    shape: BoxShape.circle,
                    image: u?.avatar != null
                        ? DecorationImage(image: NetworkImage(u!.avatar!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: u?.avatar == null
                      ? Center(child: Text(initial,
                          style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white)))
                      : null,
                ),
              ]),
              const SizedBox(height: 16),
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
              const SizedBox(height: 4),
              Text(u?.email ?? '', style: const TextStyle(color: Color(0xFF4A6580), fontSize: 13)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.surface2,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF1A2E42)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    u?.provider == 'google' ? Icons.g_mobiledata : Icons.lock_outline_rounded,
                    size: 14, color: AppTheme.accent,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    u?.provider == 'google' ? 'Compte Google' : 'Compte local',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF8AAFC8), fontWeight: FontWeight.w500),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Statistiques'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _StatCard('Foyers', '${appState.households.length}', Icons.home_rounded, AppTheme.accent)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard('Mesures', '${appState.entries.length}', Icons.water_drop_rounded, AppTheme.indigo)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard('Fuites', '${appNotifier.leakCount}', Icons.warning_rounded, AppTheme.danger)),
          ]),
          const SizedBox(height: 24),
          const _SectionLabel('Compte'),
          const SizedBox(height: 12),
          WwCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _ActionTile(
                icon: Icons.logout_rounded,
                label: 'Se déconnecter',
                color: AppTheme.danger,
                onTap: () async {
                  await ref.read(authProvider.notifier).signOut();
                  if (context.mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (_) => false,
                    );
                  }
                },
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF4A6580), letterSpacing: 1));
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return WwCard(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFF4A6580), fontSize: 11)),
      ]),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.label, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 14))),
            Icon(Icons.chevron_right_rounded, color: color.withValues(alpha: 0.5), size: 18),
          ]),
        ),
      ),
    );
  }
}
