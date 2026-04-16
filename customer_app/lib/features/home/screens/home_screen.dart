// lib/features/home/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/home_provider.dart';
import '../widgets/listing_card.dart';
import '../../orders/providers/orders_provider.dart';
import '../../../core/models/models.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  bool _isGrid = true;

  static const _sortOptions = [
    ('distance', '📍 Nearest'),
    ('price', '💰 Cheapest'),
    ('time', '⏰ Expiring soon'),
    ('discount', '🔥 Best deal'),
  ];

  static const _dietaryOptions = [
    ('vegan', '🌿 Vegan'),
    ('vegetarian', '🥗 Vegetarian'),
    ('halal', '🌙 Halal'),
    ('gluten-free', '🌾 Gluten-free'),
  ];

  @override void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final listingsAsync = ref.watch(nearbyListingsProvider);
    final filter = ref.watch(listingFilterProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero app bar
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.green500,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [AppColors.green500, AppColors.green400, AppColors.orange400]),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Row(children: [
                        Text('🍱', style: TextStyle(fontSize: 22)),
                        SizedBox(width: 8),
                        Text('ResQMeal', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white)),
                        Spacer(),
                      ]),
                      const SizedBox(height: 8),
                      const Text('Save food near you 🌍', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 12),
                      // Search bar
                      Container(
                        height: 46,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _search = v),
                          decoration: const InputDecoration(
                            hintText: 'Search food or restaurant...',
                            prefixIcon: Icon(Icons.search, color: AppColors.gray400),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 13),
                            hintStyle: TextStyle(fontSize: 14, color: AppColors.gray400),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(child: Column(children: [
            // Dietary filter chips
            SizedBox(
              height: 48,
              child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: _dietaryOptions.map((opt) {
                  final selected = filter.dietary.contains(opt.$1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(opt.$2),
                      selected: selected,
                      onSelected: (v) {
                        final list = List<String>.from(filter.dietary);
                        v ? list.add(opt.$1) : list.remove(opt.$1);
                        ref.read(listingFilterProvider.notifier).state = filter.copyWith(dietary: list);
                      },
                      selectedColor: AppColors.green100,
                      checkmarkColor: AppColors.green500,
                    ),
                  );
                }).toList(),
              ),
            ),

            // Sort + view controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: filter.sort,
                      isDense: true,
                      borderRadius: BorderRadius.circular(12),
                      items: _sortOptions.map((o) => DropdownMenuItem(value: o.$1, child: Text(o.$2, style: const TextStyle(fontSize: 13)))).toList(),
                      onChanged: (v) => ref.read(listingFilterProvider.notifier).state = filter.copyWith(sort: v!),
                    ),
                  ),
                ),
                // Radius
                DropdownButtonHideUnderline(
                  child: DropdownButton<double>(
                    value: filter.radiusKm,
                    isDense: true,
                    borderRadius: BorderRadius.circular(12),
                    items: [1.0, 2.0, 5.0, 10.0, 20.0].map((r) => DropdownMenuItem(value: r, child: Text('${r.toInt()} km', style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (v) => ref.read(listingFilterProvider.notifier).state = filter.copyWith(radiusKm: v!),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(_isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded, color: AppColors.green500),
                  onPressed: () => setState(() => _isGrid = !_isGrid),
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                ),
              ]),
            ),
            const Divider(height: 1),
          ])),

          // Listings
          listingsAsync.when(
            loading: () => SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((_, i) => _ShimmerCard(), childCount: 6),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7, crossAxisSpacing: 12, mainAxisSpacing: 12),
              ),
            ),
            error: (e, _) => SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('😕', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              const Text('Failed to load listings', style: AppText.h4),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => ref.invalidate(nearbyListingsProvider), child: const Text('Retry')),
            ]))),
            data: (listings) {
              final filtered = _search.isEmpty ? listings
                  : listings.where((l) => l.title.toLowerCase().contains(_search.toLowerCase()) || l.storeName.toLowerCase().contains(_search.toLowerCase())).toList();
              if (filtered.isEmpty) return SliverFillRemaining(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('🌿', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                const Text('No deals nearby', style: AppText.h4),
                const SizedBox(height: 4),
                const Text('Vendors post new deals throughout the day', style: TextStyle(color: AppColors.gray600)),
              ])));
              if (_isGrid) return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ListingCard(
                      listing: filtered[i],
                      onTap: () => context.push('/listing/${filtered[i].id}'),
                      onReserve: () => _showReserveSheet(context, filtered[i]),
                    ),
                    childCount: filtered.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12),
                ),
              );
              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(delegate: SliverChildBuilderDelegate(
                  (_, i) => ListingListTile(
                    listing: filtered[i],
                    onTap: () => context.push('/listing/${filtered[i].id}'),
                    onReserve: () => _showReserveSheet(context, filtered[i]),
                  ),
                  childCount: filtered.length,
                )),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showReserveSheet(BuildContext context, FoodListing listing) {
    int qty = 1;
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.gray200, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(12), child: listing.imageUrl != null
                ? Image.network(listing.imageUrl!, width: 72, height: 72, fit: BoxFit.cover)
                : Container(width: 72, height: 72, color: AppColors.green50, child: const Center(child: Text('🍱', style: TextStyle(fontSize: 32))))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(listing.title, style: AppText.h4, maxLines: 2),
                const SizedBox(height: 4),
                Text(listing.storeName, style: const TextStyle(color: AppColors.gray600, fontSize: 13)),
                Text('RM${listing.discountedPrice.toStringAsFixed(2)}', style: AppText.priceSm),
              ])),
            ]),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: AppColors.gray100, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                const Text('Quantity', style: AppText.label),
                const Spacer(),
                IconButton(icon: const Icon(Icons.remove_circle_outline, color: AppColors.green500), onPressed: () => setS(() { if (qty > 1) qty--; })),
                Text('$qty', style: AppText.h3),
                IconButton(icon: const Icon(Icons.add_circle_outline, color: AppColors.green500), onPressed: () => setS(() { if (qty < listing.quantityAvailable) qty++; })),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.green50, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('📦 Pickup window', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.green500)),
                ])),
                Text('${_fmt(listing.pickupStart)} – ${_fmt(listing.pickupEnd)}', style: const TextStyle(fontSize: 12, color: AppColors.gray700, fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              const Text('Total', style: AppText.label),
              const Spacer(),
              Text('RM${(listing.discountedPrice * qty).toStringAsFixed(2)}', style: AppText.price),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await ref.read(createReservationProvider.notifier).create(listing.id, qty);
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Reserved! Check your orders.'), backgroundColor: AppColors.green500));
                  } catch (_) {
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to reserve. Try again.'), backgroundColor: AppColors.error));
                  }
                },
                child: const Text('Confirm Reservation ♻️'),
              ),
            ),
          ]),
        ),
      )),
    );
  }

  String _fmt(DateTime dt) => '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
}

class _ShimmerCard extends StatelessWidget {
  @override Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gray200)),
      child: Column(children: [
        Container(height: 140, decoration: const BoxDecoration(color: AppColors.gray100, borderRadius: BorderRadius.vertical(top: Radius.circular(20)))),
        Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(height: 12, width: double.infinity, color: AppColors.gray100),
          const SizedBox(height: 8),
          Container(height: 10, width: 80, color: AppColors.gray100),
        ])),
      ]),
    );
  }
}

extension on AppColors { static const gray700 = Color(0xFF4A4A42); static const gray500 = Color(0xFF8A8A80); }
