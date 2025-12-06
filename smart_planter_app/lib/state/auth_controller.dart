import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth/auth_repository.dart';
import '../models/user_profile.dart';
import '../providers.dart';
import '../services/connectivity_service.dart';

class AuthState {
  const AuthState({
    this.user,
    this.loading = true,
    this.error,
    this.offline = false,
  });

  final UserProfile? user;
  final bool loading;
  final String? error;
  final bool offline;

  AuthState copyWith({
    UserProfile? user,
    bool? loading,
    String? error,
    bool? offline,
  }) {
    return AuthState(
      user: user ?? this.user,
      loading: loading ?? this.loading,
      error: error,
      offline: offline ?? this.offline,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._connectivity) : super(const AuthState());

  final AuthRepository _repo;
  final ConnectivityService _connectivity;

  Future<void> bootstrap() async {
    final hasNet = await _connectivity.hasConnection();
    final hasSession = await _repo.hasSession();
    final user = await _repo.currentUser();
    state = state.copyWith(
      user: hasSession ? user : null,
      loading: false,
      offline: !hasNet,
    );
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    final online = await _connectivity.hasConnection();
    final user = await _repo.login(email: email, password: password);
    state = state.copyWith(
      user: user,
      loading: false,
      offline: !online,
      error: user == null ? 'Невірні дані' : null,
    );
    return user != null;
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final user = await _repo.register(
        name: name,
        email: email,
        password: password,
      );
      state = state.copyWith(user: user, loading: false, offline: false);
      return true;
    } catch (err) {
      state = state.copyWith(loading: false, error: err.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(user: null, offline: false);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    final deps = ref.read(depsProvider);
    return AuthController(deps.authRepository, deps.connectivity);
  },
);
