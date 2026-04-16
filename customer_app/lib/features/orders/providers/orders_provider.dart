// lib/features/orders/providers/orders_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

final myReservationsProvider = FutureProvider.family<List<Reservation>, String?>((ref, status) async {
  final api = ref.read(apiClientProvider);
  final res = await api.get('/reservations/me', params: status != null ? {'status': status} : null);
  return (res.data as List).map((j) => Reservation.fromJson(j)).toList();
});

class CreateReservationNotifier extends StateNotifier<AsyncValue<void>> {
  final ApiClient _api;
  CreateReservationNotifier(this._api) : super(const AsyncData(null));

  Future<void> create(String listingId, int qty, {String? notes}) async {
    state = const AsyncLoading();
    try {
      await _api.post('/reservations', data: {'listing_id': listingId, 'quantity': qty, if (notes != null) 'notes': notes});
      state = const AsyncData(null);
    } catch (e, s) { state = AsyncError(e, s); rethrow; }
  }
}

final createReservationProvider = StateNotifierProvider<CreateReservationNotifier, AsyncValue<void>>((ref) {
  return CreateReservationNotifier(ref.read(apiClientProvider));
});
