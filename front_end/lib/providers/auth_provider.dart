// lib/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/auth_service.dart';
import '../service/stockage_local.dart';
import '../service/api_service.dart';
import '../service/compte_service.dart';

enum AuthStatus { idle, loading, authenticated, error }

class AuthState {
  final AuthStatus status;
  final String? token;
  final String? accountNumber;
  final String? error;

  AuthState({
    this.status = AuthStatus.idle,
    this.token,
    this.accountNumber,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? accountNumber,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      token: token ?? this.token,
      accountNumber: accountNumber ?? this.accountNumber,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    _initFromStorage();
  }

  final _authService = AuthService.instance;
  final _storage = StockageLocal.instance;

  Future<void> _initFromStorage() async {
    final token = await _storage.read('token');
    final accountNumber = await _storage.read('accountNumber');
    if (token != null && token.isNotEmpty) {
      ApiService.instance.setToken(token);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
        accountNumber: accountNumber,
      );
    }
  }

  // auth_provider.dart
  Future<void> login({
    required String accountNumber,
    required String password,
  }) async {
    try {
      state = state.copyWith(status: AuthStatus.loading, error: null);
      final res = await _authService.login(
        accountNumber: accountNumber,
        password: password,
      );

      // Extraction correcte du token
      final token = res['token'] as String?;
      if (token == null) throw Exception('Token non reçu');

      await _storage.write('token', token);
      await _storage.write('accountNumber', accountNumber);

      // Mise à jour synchrone du header
      ApiService.instance.setToken(token);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
        accountNumber: accountNumber,
      );
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: e.toString());
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String numeroCin,
    required String password,
  }) async {
    try {
      state = state.copyWith(status: AuthStatus.loading, error: null);
      final res = await _authService.signUp(
        name: name,
        email: email,
        numeroCin: numeroCin,
        password: password,
      );
      final code = res['account_number'] as String?;
      final token = (res['token'] ?? res['data']?['token'])?.toString();
      if (code != null) {
        if (token != null) {
          await _storage.write('token', token);
          ApiService.instance.setToken(token);
        }
        await _storage.write('accountNumber', code);
        state = state.copyWith(
          status: AuthStatus.idle,
          accountNumber: code,
          token: token,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          error: 'Inscription réussie mais pas de code reçu.',
        );
      }
    } catch (e) {
      state = state.copyWith(status: AuthStatus.error, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _storage.delete('token');
    await _storage.delete('accountNumber');
    ApiService.instance.clearToken();
    state = AuthState();
  }

  Future<void> deleteAccount() async {
    final acc = state.accountNumber;
    if (acc == null) return;
    try {
      await CompteService.instance.deleteAccount(acc);
      await logout();
    } catch (e) {
      // propagate or set error state
      state = state.copyWith(error: e.toString());
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
