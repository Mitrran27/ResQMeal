// lib/features/home/providers/home_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

// Location provider
final locationProvider = FutureProvider<Position?>((ref) async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return null;
  LocationPermission perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
  if (perm == LocationPermission.deniedForever) return null;
  return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
});

// Filter state
class ListingFilter {
  final String sort;
  final List<String> dietary;
  final double? maxPrice;
  final double radiusKm;
  const ListingFilter({this.sort = 'distance', this.dietary = const [], this.maxPrice, this.radiusKm = 5.0});
  ListingFilter copyWith({String? sort, List<String>? dietary, double? maxPrice, double? radiusKm}) =>
      ListingFilter(sort: sort ?? this.sort, dietary: dietary ?? this.dietary, maxPrice: maxPrice ?? this.maxPrice, radiusKm: radiusKm ?? this.radiusKm);
}

final listingFilterProvider = StateProvider<ListingFilter>((ref) => const ListingFilter());

// Nearby listings
final nearbyListingsProvider = FutureProvider.autoDispose<List<FoodListing>>((ref) async {
  final pos = await ref.watch(locationProvider.future);
  final filter = ref.watch(listingFilterProvider);
  final api = ref.read(apiClientProvider);
  final lat = pos?.latitude ?? 3.1073;
  final lng = pos?.longitude ?? 101.6067;
  final params = <String, dynamic>{
    'lat': lat, 'lng': lng, 'radius_km': filter.radiusKm, 'sort': filter.sort,
    if (filter.dietary.isNotEmpty) 'dietary': filter.dietary,
    if (filter.maxPrice != null) 'max_price': filter.maxPrice,
  };
  final res = await api.get('/listings/nearby', params: params);
  final data = res.data['data'] as List;
  return data.map((j) => FoodListing.fromJson(j)).toList();
});

// Single listing
final listingDetailProvider = FutureProvider.family<FoodListing, String>((ref, id) async {
  final api = ref.read(apiClientProvider);
  final pos = await ref.watch(locationProvider.future);
  final params = pos != null ? {'lat': pos.latitude, 'lng': pos.longitude} : null;
  final res = await api.get('/listings/$id', params: params);
  return FoodListing.fromJson(res.data);
});
