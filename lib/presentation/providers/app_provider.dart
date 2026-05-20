import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/ml_service.dart';
import '../../data/services/benchmark_service.dart';

class AppState {
  final List<Household> households;
  final Household? selected;
  final List<ConsumptionEntry> entries;
  final bool loading;

  const AppState({
    this.households = const [],
    this.selected,
    this.entries = const [],
    this.loading = false,
  });

  AppState copyWith({
    List<Household>? households,
    Household? selected,
    List<ConsumptionEntry>? entries,
    bool? loading,
    bool clearSelected = false,
  }) {
    return AppState(
      households: households ?? this.households,
      selected: clearSelected ? null : (selected ?? this.selected),
      entries: entries ?? this.entries,
      loading: loading ?? this.loading,
    );
  }
}

class AppNotifier extends Notifier<AppState> {
  final _hRepo = HouseholdRepository();
  final _cRepo = ConsumptionRepository();

  @override
  AppState build() => const AppState();

  MlService get ml => ref.read(mlServiceProvider);
  BenchmarkService get benchmark => ref.read(benchmarkServiceProvider);

  Future<void> loadForUser(String userId) async {
    state = state.copyWith(loading: true);
    final households = await _hRepo.listForUser(userId);
    final selected = households.isNotEmpty ? households.first : null;
    final entries = selected != null ? await _cRepo.list(selected.id) : <ConsumptionEntry>[];
    state = AppState(
      households: households,
      selected: selected,
      entries: entries,
      loading: false,
    );
  }

  Future<void> selectHousehold(Household h) async {
    final entries = await _cRepo.list(h.id);
    state = state.copyWith(selected: h, entries: entries);
  }

  Future<void> addHousehold(String userId, String name, int occupants) async {
    final h = await _hRepo.create(userId: userId, name: name, occupants: occupants);
    final updated = [h, ...state.households];
    state = state.copyWith(
      households: updated,
      selected: state.selected ?? h,
    );
  }

  Future<void> deleteHousehold(String id) async {
    await _hRepo.delete(id);
    final updated = state.households.where((h) => h.id != id).toList();
    if (state.selected?.id == id) {
      final newSelected = updated.isNotEmpty ? updated.first : null;
      final entries = newSelected != null ? await _cRepo.list(newSelected.id) : <ConsumptionEntry>[];
      state = AppState(households: updated, selected: newSelected, entries: entries);
    } else {
      state = state.copyWith(households: updated);
    }
  }

  Future<void> addEntry({
    required DateTime date,
    required double bathroom,
    required double kitchen,
    required double laundry,
    required double gardening,
    String? note,
  }) async {
    if (state.selected == null) return;
    final e = await _cRepo.add(
      householdId: state.selected!.id,
      date: date,
      bathroom: bathroom,
      kitchen: kitchen,
      laundry: laundry,
      gardening: gardening,
      note: note,
    );
    state = state.copyWith(entries: [e, ...state.entries]);
  }

  Future<void> deleteEntry(String id) async {
    await _cRepo.delete(id);
    state = state.copyWith(entries: state.entries.where((e) => e.id != id).toList());
  }

  // ---- KPIs ----
  double get totalLast7 {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return state.entries.where((e) => e.date.isAfter(cutoff)).fold(0.0, (s, e) => s + e.total);
  }

  double get totalThisMonth {
    final now = DateTime.now();
    return state.entries
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (s, e) => s + e.total);
  }

  double get averagePerDay {
    if (state.entries.isEmpty) return 0;
    return state.entries.fold<double>(0, (s, e) => s + e.total) / state.entries.length;
  }

  int get leakCount => state.entries.where((e) {
    final p = ml.leakProbability(
      bathroom: e.bathroom, kitchen: e.kitchen,
      laundry: e.laundry, gardening: e.gardening,
    );
    return p >= 0.5;
  }).length;

  BenchmarkResult? get benchmarkResult {
    if (state.entries.isEmpty) return null;
    return benchmark.compare(averagePerDay);
  }
}

final appProvider = NotifierProvider<AppNotifier, AppState>(() => AppNotifier());

// Services providers
final mlServiceProvider = Provider<MlService>((ref) => throw UnimplementedError());
final benchmarkServiceProvider = Provider<BenchmarkService>((ref) => throw UnimplementedError());
