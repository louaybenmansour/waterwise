import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/models.dart';
import '../../data/repositories/auth_repository.dart';

class AuthState {
  final AppUser? user;
  final bool loading;
  final String? error;

  const AuthState({this.user, this.loading = true, this.error});

  AuthState copyWith({AppUser? user, bool? loading, String? error, bool clearUser = false, bool clearError = false}) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  final _repo = AuthRepository();

  @override
  AuthState build() {
    bootstrap();
    return const AuthState(loading: true);
  }

  Future<void> bootstrap() async {
    final user = await _repo.currentUser();
    state = AuthState(user: user, loading: false);
  }

  Future<bool> signIn(String email, String password) async {
    try {
      state = state.copyWith(clearError: true);
      final user = await _repo.signIn(email: email, password: password);
      state = AuthState(user: user, loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<bool> signUp(String name, String email, String password) async {
    try {
      state = state.copyWith(clearError: true);
      final user = await _repo.signUp(name: name, email: email, password: password);
      state = AuthState(user: user, loading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        error: e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState(loading: false);
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() => AuthNotifier());
