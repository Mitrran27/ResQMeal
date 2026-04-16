// lib/features/auth/providers/vendor_auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

class VendorAuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  const VendorAuthState({this.user, this.isLoading = false, this.error});
  bool get isAuthenticated => user != null;
  VendorAuthState copyWith({User? user, bool? isLoading, String? error}) =>
      VendorAuthState(user: user ?? this.user, isLoading: isLoading ?? this.isLoading, error: error);
}

class VendorAuthNotifier extends StateNotifier<VendorAuthState> {
  final ApiClient _api;
  VendorAuthNotifier(this._api) : super(const VendorAuthState()) { _restore(); }

  Future<void> _restore() async {
    final token = await _api.getToken();
    if (token == null) return;
    try {
      final res = await _api.get('/auth/me');
      final user = User.fromJson(res.data);
      if (user.role != 'vendor') { await _api.clearTokens(); return; }
      state = VendorAuthState(user: user);
    } catch (_) { await _api.clearTokens(); }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final res = await _api.post('/auth/login', data: {'email': email, 'password': password});
      final user = User.fromJson(res.data['user']);
      if (user.role != 'vendor') throw Exception('Not a vendor account');
      await _api.saveTokens(res.data['access_token'], res.data['refresh_token']);
      state = VendorAuthState(user: user);
    } catch (e) {
      state = VendorAuthState(error: _err(e)); rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final res = await _api.post('/auth/register', data: {'name': name, 'email': email, 'password': password, 'role': 'vendor'});
      await _api.saveTokens(res.data['access_token'], res.data['refresh_token']);
      state = VendorAuthState(user: User.fromJson(res.data['user']));
    } catch (e) {
      state = VendorAuthState(error: _err(e)); rethrow;
    }
  }

  Future<void> logout() async { await _api.clearTokens(); state = const VendorAuthState(); }
  String _err(dynamic e) { try { return e.response?.data?['message'] ?? 'Error'; } catch (_) { return e.toString(); } }
}

final vendorAuthProvider = StateNotifierProvider<VendorAuthNotifier, VendorAuthState>((ref) {
  return VendorAuthNotifier(ref.read(apiClientProvider));
});

final myStoreProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  try {
    final res = await ref.read(apiClientProvider).get('/stores/mine');
    return res.data as Map<String, dynamic>;
  } catch (_) { return null; }
});
