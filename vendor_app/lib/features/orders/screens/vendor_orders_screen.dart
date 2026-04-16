// lib/features/orders/screens/vendor_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/vendor_auth_provider.dart';

final vendorOrdersProvider = FutureProvider.family<List<Map<String,dynamic>>, String?>((ref, status) async {
  final store = await ref.watch(myStoreProvider.future);
  if (store == null) return [];
  final params = <String,dynamic>{};
  if (status != null) params['status'] = status;
  final res = await ref.read(apiClientProvider).get('/reservations/store/${store['id']}', params: params);
  return (res.data as List).cast<Map<String,dynamic>>();
});

class VendorOrdersScreen extends ConsumerStatefulWidget {
  const VendorOrdersScreen({super.key});
  @override ConsumerState<VendorOrdersScreen> createState() => _State();
}

class _State extends ConsumerState<VendorOrdersScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  @override void initState() { super.initState(); _tabs = TabController(length: 3, vsync: this); }
  @override void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.orange400,
          unselectedLabelColor: AppColors.gray400,
          indicatorColor: AppColors.orange400,
          tabs: const [Tab(text: 'Active'), Tab(text: 'Completed'), Tab(text: 'All')],
        ),
      ),
      body: TabBarView(controller: _tabs, children: [
        _OrderList(status: 'reserved'),
        _OrderList(status: 'collected'),
        const _OrderList(status: null),
      ]),
    );
  }
}

class _OrderList extends ConsumerWidget {
  final String? status;
  const _OrderList({required this.status});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vendorOrdersProvider(status));
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e,_) => Center(child: Text('$e')),
      data: (orders) {
        if (orders.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('📋', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(status == 'reserved' ? 'No active orders' : 'No orders yet', style: AppText.h4),
        ]));
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(vendorOrdersProvider(status)),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderCard(order: orders[i], onRefresh: () => ref.invalidate(vendorOrdersProvider(status))),
          ),
        );
      },
    );
  }
}

class _OrderCard extends ConsumerWidget {
  final Map<String,dynamic> order;
  final VoidCallback onRefresh;
  const _OrderCard({required this.order, required this.onRefresh});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = order['status'] as String;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(order['listing_title'] ?? 'Item', style: AppText.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          _StatusBadge(status: status),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.person_outline, size: 16, color: AppColors.gray600),
          const SizedBox(width: 4),
          Text(order['customer_name'] ?? 'Customer', style: const TextStyle(fontSize: 13, color: AppColors.gray600)),
          const SizedBox(width: 12),
          const Icon(Icons.phone_outlined, size: 16, color: AppColors.gray600),
          const SizedBox(width: 4),
          Text(order['customer_phone'] ?? '-', style: const TextStyle(fontSize: 13, color: AppColors.gray600)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Text('Qty: ${order['quantity']}', style: const TextStyle(fontSize: 13, color: AppColors.gray700, fontWeight: FontWeight.w700)),
          const SizedBox(width: 16),
          Text('RM${(order['total_price'] as num).toStringAsFixed(2)}', style: const TextStyle(color: AppColors.orange400, fontWeight: FontWeight.w900, fontSize: 15)),
        ]),
        if (status == 'reserved') ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: ElevatedButton.icon(
              onPressed: () => _action(context, ref, 'collected'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.green500, padding: const EdgeInsets.symmetric(vertical: 10)),
              icon: const Icon(Icons.check_circle_outline, size: 16), label: const Text('Mark Collected', style: TextStyle(fontSize: 13)),
            )),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(
              onPressed: () => _action(context, ref, 'no-show'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error), padding: const EdgeInsets.symmetric(vertical: 10)),
              icon: const Icon(Icons.person_off_outlined, size: 16), label: const Text('No Show', style: TextStyle(fontSize: 13)),
            )),
          ]),
        ],
      ]),
    );
  }

  Future<void> _action(BuildContext context, WidgetRef ref, String action) async {
    try {
      await ref.read(apiClientProvider).patch('/reservations/${order['id']}/$action');
      onRefresh();
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});
  @override Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'reserved'  => ('Active',    AppColors.green500),
      'collected' => ('Collected', const Color(0xFF2563EB)),
      'cancelled' => ('Cancelled', AppColors.gray400),
      'no_show'   => ('No Show',   AppColors.error),
      _           => (status,      AppColors.gray400),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
      child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w800)),
    );
  }
}

extension on AppColors { static const gray700 = Color(0xFF4A4A42); }
