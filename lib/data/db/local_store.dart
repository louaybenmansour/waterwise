import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'app_database.dart';

/// Wrapper SQLite avec la même interface que l'ancien LocalStore (shared_preferences).
/// La session utilisateur reste dans shared_preferences (clé simple).
class LocalStore {
  LocalStore._();
  static final LocalStore instance = LocalStore._();

  Future<dynamic> get _db async => AppDatabase.instance.database;

  // ── Lecture ──────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final db = await _db;
    final rows = await db.query(table);
    return rows.map<Map<String, dynamic>>((r) => Map<String, dynamic>.from(r)).toList();
  }

  Future<Map<String, dynamic>?> getWhere(
    String table,
    bool Function(Map<String, dynamic>) test,
  ) async {
    final rows = await getAll(table);
    try {
      return rows.firstWhere(test);
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> queryWhere(
    String table,
    bool Function(Map<String, dynamic>) test,
  ) async {
    final rows = await getAll(table);
    return rows.where(test).toList();
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  Future<void> insert(String table, Map<String, dynamic> row) async {
    final db = await _db;
    await db.insert(table, row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> update(
    String table,
    Map<String, dynamic> values,
    bool Function(Map<String, dynamic>) test,
  ) async {
    final rows = await getAll(table);
    final db = await _db;
    for (final row in rows) {
      if (test(row)) {
        final updated = {...row, ...values};
        await db.update(table, updated, where: 'id = ?', whereArgs: [row['id']]);
      }
    }
  }

  Future<void> delete(String table, bool Function(Map<String, dynamic>) test) async {
    final rows = await getAll(table);
    final db = await _db;
    for (final row in rows) {
      if (test(row)) {
        await db.delete(table, where: 'id = ?', whereArgs: [row['id']]);
      }
    }
  }

  Future<void> deleteAll(String table) async {
    final db = await _db;
    await db.delete(table);
  }

  // ── Session (shared_preferences) ─────────────────────────────────────────

  Future<String?> getSession() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('session_user_id');
  }

  Future<void> saveSession(String userId) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('session_user_id', userId);
  }

  Future<void> clearSession() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('session_user_id');
  }
}
