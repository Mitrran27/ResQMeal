// lib/features/auth/providers/auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  const AuthState({this.user, this.isLoading = false, this.error});
  bool get isAuthenticated => user != null;
  AuthState copyWith({User? user, bool? isLoading, String? error}) =>
      AuthState(user: user ?? this.user, isLoading: isLoading ?? this.isLoading, error: error ?? this.error);
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _api;
  AuthNotifier(this._api) : super(const AuthState()) { _restore(); }

  Future<void> _restore() async {
    final token = await _api.getToken();
    if (token == null) return;
    try {
      final res = await _api.get('/auth/me');
      final user = User.fromJson(res.data);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode({'id': user.id, 'name': user.name, 'email': user.email, 'role': user.role}));
      state = AuthState(user: user);
    } catch (_) { await _api.clearTokens(); }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.post('/auth/login', data: {'email': email, 'password': password});
      await _api.saveTokens(res.data['access_token'], res.data['refresh_token']);
      state = AuthState(user: User.fromJson(res.data['user']));
    } catch (e) {
      state = AuthState(error: _parseError(e));
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await _api.post('/auth/register', data: {'name': name, 'email': email, 'password': password, 'role': 'customer'});
      await _api.saveTokens(res.data['access_token'], res.data['refresh_token']);
      state = AuthState(user: User.fromJson(res.data['user']));
    } catch (e) {
      state = AuthState(error: _parseError(e));
      rethrow;
    }
  }

  Future<void> logout() async {
    await _api.clearTokens();
    state = const AuthState();
  }

  String _parseError(dynamic e) {
    try { return e.response?.data?['message'] ?? 'Something went wrong'; } catch (_) { return 'Network error'; }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(apiClientProvider));
});
