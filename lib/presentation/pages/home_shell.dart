import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:waterwise/presentation/providers/auth_provider.dart';
import 'package:waterwise/presentation/providers/app_provider.dart';
import 'package:waterwise/presentation/pages/dashboard_page.dart';
import 'package:waterwise/presentation/pages/households_page.dart';
import 'package:waterwise/presentation/pages/add_consumption_page.dart';
import 'package:waterwise/presentation/pages/leak_page.dart';
import 'package:waterwise/presentation/pages/profile_page.dart';
import 'package:waterwise/core/theme/app_theme.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      final appState = ref.read(appProvider);
      if (authState.user != null && appState.households.isEmpty) {
        ref.read(appProvider.notifier).loadForUser(authState.user!.id);
      }
    });
  }

  void _openAdd() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, b) => AddConsumptionPage(),
        transitionsBuilder: (_, a, __, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(),
      HouseholdsPage(),
      LeakPage(),
      ProfilePage(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(key: ValueKey(_idx), child: pages[_idx]),
      ),
      floatingActionButton: (_idx == 0 || _idx == 1)
          ? FloatingActionButton.extended(
              onPressed: _openAdd,
              icon: const Icon(Icons.add_rounded, size: 22),
              label: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.black,
              elevation: 0,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF1A2E42), width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _idx,
          onDestinationSelected: (i) => setState(() => _idx = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Foyers',
            ),
            NavigationDestination(
              icon: Icon(Icons.radar_outlined),
              selectedIcon: Icon(Icons.radar_rounded),
              label: 'Fuites',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
