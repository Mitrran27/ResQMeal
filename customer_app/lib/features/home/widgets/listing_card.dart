// lib/features/home/widgets/listing_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';

class ListingCard extends StatelessWidget {
  final FoodListing listing;
  final VoidCallback onTap;
  final VoidCallback? onReserve;
  const ListingCard({super.key, required this.listing, required this.onTap, this.onReserve});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gray200),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0,2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Image
          Stack(children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: CachedNetworkImage(
                imageUrl: listing.imageUrl ?? '',
                height: 140, width: double.infinity, fit: BoxFit.cover,
                placeholder: (_, __) => Shimmer.fromColors(
                  baseColor: AppColors.gray100, highlightColor: AppColors.white,
                  child: Container(height: 140, color: AppColors.gray100),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 140, color: AppColors.green50,
                  child: const Center(child: Text('🍱', style: TextStyle(fontSize: 48))),
                ),
              ),
            ),
            if (listing.discountPct != null && !listing.isSoldOut)
              Positioned(top: 8, left: 8, child: _DiscountTag(pct: listing.discountPct!.round())),
            if (listing.isSoldOut)
              Positioned.fill(child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Container(
                  color: Colors.black38,
                  child: const Center(child: Text('SOLD OUT', style: TextStyle(color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 16))),
                ),
              )),
            if (!listing.isSoldOut && listing.quantityAvailable <= 3)
              Positioned(top: 8, right: 8, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppColors.orange400, borderRadius: BorderRadius.circular(100)),
                child: Text('Only ${listing.quantityAvailable} left!', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
              )),
          ]),
          // Content
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 10, backgroundImage: listing.storeLogoUrl != null ? CachedNetworkImageProvider(listing.storeLogoUrl!) : null, backgroundColor: AppColors.green100, child: listing.storeLogoUrl == null ? Text(listing.storeName[0], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.green500)) : null),
                const SizedBox(width: 6),
                Expanded(child: Text(listing.storeName, style: const TextStyle(fontSize: 11, color: AppColors.gray600, overflow: TextOverflow.ellipsis))),
                _StarRow(rating: listing.storeRating ?? 0, count: listing.storeRatingCount ?? 0),
              ]),
              const SizedBox(height: 6),
              Text(listing.title, style: AppText.h4, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (listing.dietaryTags.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(spacing: 4, children: listing.dietaryTags.take(2).map((t) => Text(_dietIcon(t), style: const TextStyle(fontSize: 12))).toList()),
              ],
              const SizedBox(height: 8),
              Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('RM${listing.discountedPrice.toStringAsFixed(2)}', style: AppText.priceSm),
                  Text('RM${listing.originalPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.gray400, fontSize: 11, decoration: TextDecoration.lineThrough)),
                ]),
                const Spacer(),
                _CountdownChip(end: listing.pickupEnd),
              ]),
              if (listing.distanceKm != null) ...[
                const SizedBox(height: 4),
                Text('📍 ${listing.distanceKm!.toStringAsFixed(1)} km away', style: const TextStyle(color: AppColors.gray400, fontSize: 11)),
              ],
              if (!listing.isSoldOut && onReserve != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onReserve,
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                    child: const Text('Reserve Now', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  String _dietIcon(String tag) {
    const map = {'vegan': '🌿', 'vegetarian': '🥗', 'halal': '🌙', 'gluten-free': '🌾'};
    return '${map[tag] ?? '•'} $tag';
  }
}

class _DiscountTag extends StatelessWidget {
  final int pct;
  const _DiscountTag({required this.pct});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: AppColors.orange400, borderRadius: BorderRadius.circular(8)),
    child: Text('$pct% OFF', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
  );
}

class _StarRow extends StatelessWidget {
  final double rating; final int count;
  const _StarRow({required this.rating, required this.count});
  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.star_rounded, color: AppColors.yellow400, size: 13),
    const SizedBox(width: 2),
    Text('${rating.toStringAsFixed(1)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.gray800)),
    if (count > 0) Text(' ($count)', style: const TextStyle(fontSize: 10, color: AppColors.gray400)),
  ]);
}

class _CountdownChip extends StatefulWidget {
  final DateTime end;
  const _CountdownChip({required this.end});
  @override State<_CountdownChip> createState() => _CountdownChipState();
}
class _CountdownChipState extends State<_CountdownChip> {
  late Duration _left;
  @override void initState() { super.initState(); _update(); }
  void _update() {
    _left = widget.end.difference(DateTime.now());
    if (_left.isNegative) _left = Duration.zero;
    Future.delayed(const Duration(seconds: 30), () { if (mounted) setState(_update); });
  }
  String get _label {
    if (_left.inHours > 0) return '${_left.inHours}h ${_left.inMinutes.remainder(60)}m';
    return '${_left.inMinutes}m left';
  }
  bool get _urgent => _left.inMinutes < 60;
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: _urgent ? AppColors.orange50 : AppColors.gray100,
      borderRadius: BorderRadius.circular(100),
    ),
    child: Text('${_urgent ? "⏰" : "🕐"} $_label', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _urgent ? AppColors.orange400 : AppColors.gray600)),
  );
}

// List tile variant
class ListingListTile extends StatelessWidget {
  final FoodListing listing;
  final VoidCallback onTap;
  final VoidCallback? onReserve;
  const ListingListTile({super.key, required this.listing, required this.onTap, this.onReserve});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
        child: Row(children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
            child: CachedNetworkImage(
              imageUrl: listing.imageUrl ?? '', width: 100, height: 100, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(width: 100, height: 100, color: AppColors.green50, child: const Center(child: Text('🍱', style: TextStyle(fontSize: 36)))),
            ),
          ),
          Expanded(child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(listing.storeName, style: const TextStyle(fontSize: 11, color: AppColors.gray500)),
              const SizedBox(height: 2),
              Text(listing.title, style: AppText.label, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              Row(children: [
                Text('RM${listing.discountedPrice.toStringAsFixed(2)}', style: AppText.priceSm),
                const SizedBox(width: 6),
                Text('RM${listing.originalPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.gray400, fontSize: 11, decoration: TextDecoration.lineThrough)),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                if (listing.distanceKm != null) Text('📍 ${listing.distanceKm!.toStringAsFixed(1)}km', style: const TextStyle(color: AppColors.gray400, fontSize: 11)),
                const SizedBox(width: 8),
                _CountdownChip(end: listing.pickupEnd),
              ]),
            ]),
          )),
        ]),
      ),
    );
  }
}

// Make gray500 available
extension on AppColors { static const gray500 = Color(0xFF8A8A80); }
