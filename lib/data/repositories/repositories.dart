import 'package:uuid/uuid.dart';
import '../db/local_store.dart';
import '../models/models.dart';

class HouseholdRepository {
  final _uuid = const Uuid();
  final _store = LocalStore.instance;

  Future<List<Household>> listForUser(String userId) async {
    final rows = await _store.queryWhere('households', (r) => r['user_id'] == userId);
    rows.sort((a, b) => (b['created_at'] as int).compareTo(a['created_at'] as int));
    return rows.map(Household.fromMap).toList();
  }

  Future<Household> create({required String userId, required String name, required int occupants}) async {
    final id = _uuid.v4();
    await _store.insert('households', {
      'id': id, 'user_id': userId, 'name': name, 'occupants': occupants,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    return Household(id: id, userId: userId, name: name, occupants: occupants);
  }

  Future<void> delete(String id) async {
    await _store.delete('households', (r) => r['id'] == id);
    // Cascade : supprimer les entrées de consommation liées
    await _store.delete('consumption', (r) => r['household_id'] == id);
  }
}

class ConsumptionRepository {
  final _uuid = const Uuid();
  final _store = LocalStore.instance;

  Future<List<ConsumptionEntry>> list(String householdId) async {
    final rows = await _store.queryWhere('consumption', (r) => r['household_id'] == householdId);
    rows.sort((a, b) => (b['date'] as int).compareTo(a['date'] as int));
    return rows.map(ConsumptionEntry.fromMap).toList();
  }

  Future<ConsumptionEntry> add({
    required String householdId, required DateTime date,
    required double bathroom, required double kitchen,
    required double laundry, required double gardening, String? note,
  }) async {
    final e = ConsumptionEntry(
      id: _uuid.v4(), householdId: householdId, date: date,
      bathroom: bathroom, kitchen: kitchen, laundry: laundry, gardening: gardening, note: note,
    );
    await _store.insert('consumption', e.toMap());
    return e;
  }

  Future<void> delete(String id) async {
    await _store.delete('consumption', (r) => r['id'] == id);
  }
}
