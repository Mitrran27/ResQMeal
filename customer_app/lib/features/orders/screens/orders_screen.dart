// lib/features/orders/screens/orders_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/models/models.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});
  @override ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  @override void initState() { super.initState(); _tabs = TabController(length: 3, vsync: this); }
  @override void dispose() { _tabs.dispose(); super.dispose(); }

  static const _statuses = [null, 'reserved', 'collected'];
  static const _labels   = ['All', 'Active', 'Past'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.green500,
          unselectedLabelColor: AppColors.gray400,
          indicatorColor: AppColors.green500,
          tabs: _labels.map((l) => Tab(text: l)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: _statuses.map((s) => _OrderList(status: s)).toList(),
      ),
    );
  }
}

class _OrderList extends ConsumerWidget {
  final String? status;
  const _OrderList({this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myReservationsProvider(status));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (orders) {
        if (orders.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('🛍️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('No orders yet', style: AppText.h4),
          const SizedBox(height: 8),
          const Text('Browse nearby deals and start saving!', style: TextStyle(color: AppColors.gray600)),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () => context.go('/'), child: const Text('Discover Deals')),
        ]));
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(myReservationsProvider(status)),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderCard(reservation: orders[i], onRefresh: () => ref.invalidate(myReservationsProvider(status))),
          ),
        );
      },
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final Reservation reservation;
  final VoidCallback onRefresh;
  const _OrderCard({required this.reservation, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = reservation;
    final statusInfo = _statusInfo(r.status);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: r.listingImage != null
                  ? Image.network(r.listingImage!, width: 64, height: 64, fit: BoxFit.cover)
                  : Container(width: 64, height: 64, color: AppColors.green50, child: const Center(child: Text('🍱', style: TextStyle(fontSize: 28)))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(r.listingTitle ?? 'Food item', style: AppText.label, maxLines: 2, overflow: TextOverflow.ellipsis)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: statusInfo.$2.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
                  child: Text('${statusInfo.$1} ${statusInfo.$3}', style: TextStyle(color: statusInfo.$2, fontSize: 11, fontWeight: FontWeight.w800)),
                ),
              ]),
              const SizedBox(height: 4),
              Text(r.storeName ?? '', style: const TextStyle(color: AppColors.gray600, fontSize: 13)),
              const SizedBox(height: 4),
              Row(children: [
                Text('RM${r.totalPrice.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.orange400, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(width: 6),
                Text('× ${r.quantity}', style: const TextStyle(color: AppColors.gray600, fontSize: 13)),
              ]),
            ])),
          ]),
        ),

        // Pickup info
        if (r.pickupStart != null) Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.green50, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Text('📍', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.storeAddress ?? '', style: const TextStyle(fontSize: 12, color: AppColors.gray700, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('Pickup: ${_fmt(r.pickupStart!)} – ${_fmt(r.pickupEnd!)}', style: const TextStyle(fontSize: 12, color: AppColors.green500, fontWeight: FontWeight.w700)),
            ])),
          ]),
        ),

        // Actions
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            if (r.status == 'reserved') ...[
              Expanded(child: OutlinedButton.icon(
                onPressed: () async {
                  if (r.storeLat != null && r.storeLng != null) {
                    await launchUrl(Uri.parse('https://maps.google.com/?q=${r.storeLat},${r.storeLng}'));
                  }
                },
                icon: const Icon(Icons.directions_outlined, size: 16),
                label: const Text('Directions', style: TextStyle(fontSize: 13)),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
              )),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton(
                onPressed: () => _cancelOrder(context, ref),
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error), padding: const EdgeInsets.symmetric(vertical: 10)),
                child: const Text('Cancel', style: TextStyle(fontSize: 13)),
              )),
            ],
            if (r.status == 'collected') Expanded(child: ElevatedButton.icon(
              onPressed: () => _showReviewSheet(context),
              icon: const Icon(Icons.star_outline_rounded, size: 16),
              label: const Text('Leave Review'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange400, padding: const EdgeInsets.symmetric(vertical: 10)),
            )),
          ]),
        ),
      ]),
    );
  }

  (String, Color, String) _statusInfo(String status) {
    switch (status) {
      case 'reserved':  return ('Reserved',  AppColors.green500,  '✅');
      case 'collected': return ('Collected', const Color(0xFF2563EB), '🎉');
      case 'cancelled': return ('Cancelled', AppColors.gray400,   '❌');
      case 'no_show':   return ('No Show',   AppColors.error,     '⚠️');
      default:          return (status,      AppColors.gray400,   '');
    }
  }

  String _fmt(DateTime dt) => '${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';

  void _cancelOrder(BuildContext context, WidgetRef ref) {
    showDialog(context: context, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Cancel Reservation?'),
      content: const Text('This will free up the slot for others.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Keep it')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () async {
            Navigator.pop(context);
            final api = ref.read(apiClientProvider);
            try {
              await api.delete('/reservations/${reservation.id}');
              onRefresh();
            } catch (_) {}
          },
          child: const Text('Cancel'),
        ),
      ],
    ));
  }

  void _showReviewSheet(BuildContext context) {
    int rating = 5; String comment = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 24, right: 24, top: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Rate your experience', style: AppText.h3),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
            onTap: () => setS(() => rating = i + 1),
            child: Icon(i < rating ? Icons.star_rounded : Icons.star_outline_rounded, color: AppColors.yellow400, size: 40),
          ))),
          const SizedBox(height: 16),
          TextField(
            maxLines: 3,
            onChanged: (v) => comment = v,
            decoration: const InputDecoration(hintText: 'Share your experience (optional)...'),
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Submit Review'),
          )),
          const SizedBox(height: 16),
        ]),
      )),
    );
  }
}

extension on AppColors { static const gray700 = Color(0xFF4A4A42); }
