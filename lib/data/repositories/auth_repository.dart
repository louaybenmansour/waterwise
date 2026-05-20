import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import '../db/local_store.dart';
import '../models/models.dart';

class AuthRepository {
  final _uuid = const Uuid();
  final _store = LocalStore.instance;

  String _hash(String pwd) => sha256.convert(utf8.encode('ww::$pwd')).toString();

  Future<AppUser?> currentUser() async {
    final userId = await _store.getSession();
    if (userId == null) return null;
    final u = await _store.getWhere('users', (r) => r['id'] == userId);
    return u == null ? null : AppUser.fromMap(u);
  }

  Future<AppUser> signUp({required String name, required String email, required String password}) async {
    final existing = await _store.getWhere('users', (r) => r['email'] == email.toLowerCase());
    if (existing != null) throw Exception('Cet email est déjà utilisé.');
    final id = _uuid.v4();
    await _store.insert('users', {
      'id': id,
      'email': email.toLowerCase(),
      'name': name,
      'password_hash': _hash(password),
      'provider': 'local',
      'avatar': null,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
    await _store.saveSession(id);
    return AppUser(id: id, email: email.toLowerCase(), name: name, provider: 'local');
  }

  Future<AppUser> signIn({required String email, required String password}) async {
    final r = await _store.getWhere('users', (row) =>
      row['email'] == email.toLowerCase() &&
      row['password_hash'] == _hash(password) &&
      row['provider'] == 'local',
    );
    if (r == null) throw Exception('Identifiants invalides.');
    final u = AppUser.fromMap(r);
    await _store.saveSession(u.id);
    return u;
  }

  Future<AppUser> signInWithGoogleAccount({required String email, required String name, String? avatar}) async {
    final existing = await _store.getWhere('users', (r) => r['email'] == email.toLowerCase());
    String id;
    if (existing == null) {
      id = _uuid.v4();
      await _store.insert('users', {
        'id': id, 'email': email.toLowerCase(), 'name': name,
        'password_hash': null, 'provider': 'google', 'avatar': avatar,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    } else {
      id = existing['id'] as String;
      await _store.update('users', {'name': name, 'avatar': avatar, 'provider': 'google'}, (r) => r['id'] == id);
    }
    await _store.saveSession(id);
    return AppUser(id: id, email: email.toLowerCase(), name: name, provider: 'google', avatar: avatar);
  }

  Future<void> signOut() async {
    await _store.clearSession();
  }
}
