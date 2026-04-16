// lib/features/dashboard/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/vendor_auth_provider.dart';

final dashboardProvider = FutureProvider.family<Map<String,dynamic>, String>((ref, storeId) async {
  final res = await ref.read(apiClientProvider).get('/analytics/$storeId', params: {'period': '30d'});
  return res.data as Map<String, dynamic>;
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeAsync = ref.watch(myStoreProvider);
    return storeAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e,_) => Scaffold(body: Center(child: Text('$e'))),
      data: (store) {
        if (store == null) return _NoStoreScreen();
        return _DashboardContent(store: store);
      },
    );
  }
}

class _NoStoreScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🏪', style: TextStyle(fontSize: 64)),
      const SizedBox(height: 20),
      const Text('Set Up Your Store', style: AppText.h2, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      const Text('Register your store to start posting food rescue deals', style: TextStyle(color: AppColors.gray600), textAlign: TextAlign.center),
      const SizedBox(height: 28),
      SizedBox(width: double.infinity, child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange400),
        onPressed: () => context.push('/store-setup'),
        child: const Text('Create Store'),
      )),
    ]))),
  );
}

class _DashboardContent extends ConsumerWidget {
  final Map<String, dynamic> store;
  const _DashboardContent({required this.store});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardProvider(store['id'] as String));
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(dashboardProvider(store['id'] as String)),
        child: CustomScrollView(slivers: [
          SliverAppBar(
            expandedHeight: 160, pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [AppColors.orange400, AppColors.yellow400]),
                ),
                child: SafeArea(child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: store['logo_url'] != null
                        ? Image.network(store['logo_url'], width: 56, height: 56, fit: BoxFit.cover)
                        : Container(width: 56, height: 56, color: Colors.white24, child: const Center(child: Text('🏪', style: TextStyle(fontSize: 28)))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(store['store_name'] ?? '', style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white)),
                      Row(children: [
                        const Icon(Icons.star_rounded, color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Text('${(store['rating_avg'] as num?)?.toStringAsFixed(1) ?? '0.0'} · ${store['rating_count'] ?? 0} reviews', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ]),
                    ])),
                    IconButton(icon: const Icon(Icons.add_circle_outlined, color: Colors.white, size: 28), onPressed: () => context.push('/listings/new')),
                  ]),
                )),
              ),
            ),
          ),
          dashAsync.when(
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            error: (e,_) => SliverFillRemaining(child: Center(child: Text('$e'))),
            data: (data) {
              final summary = data['summary'] as Map<String,dynamic>? ?? {};
              final daily   = data['daily'] as List? ?? [];
              final topList = data['top_listings'] as List? ?? [];
              final reviews = data['recent_reviews'] as List? ?? [];
              return SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  // Metrics grid
                  GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
                    children: [
                      _MetricCard('Revenue', 'RM${_n(summary['revenue'])}', '💰', AppColors.green500),
                      _MetricCard('Orders', '${summary['orders'] ?? 0}', '📦', AppColors.orange400),
                      _MetricCard('Avg Rating', '${(summary['rating_avg'] as num?)?.toStringAsFixed(1) ?? "0.0"}', '⭐', AppColors.yellow400),
                      _MetricCard('No-show Rate', '${summary['no_show_rate'] ?? 0}%', '📊', AppColors.error),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Revenue chart
                  if (daily.isNotEmpty) ...[
                    const Text('Revenue (30 days)', style: AppText.h4),
                    const SizedBox(height: 12),
                    Container(
                      height: 160, padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
                      child: LineChart(LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [LineChartBarData(
                          spots: daily.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['revenue'] as num?)?.toDouble() ?? 0)).toList(),
                          isCurved: true, color: AppColors.green500, barWidth: 3, dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: AppColors.green500.withOpacity(0.08)),
                        )],
                      )),
                    ),
                    const SizedBox(height: 20),
                  ],
                  // Quick actions
                  const Text('Quick Actions', style: AppText.h4),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _ActionBtn('Post Deal', Icons.add_circle_outline, AppColors.green500, () => context.push('/listings/new'))),
                    const SizedBox(width: 12),
                    Expanded(child: _ActionBtn('View Orders', Icons.receipt_long_outlined, AppColors.orange400, () => context.go('/orders'))),
                    const SizedBox(width: 12),
                    Expanded(child: _ActionBtn('My Listings', Icons.list_alt_outlined, AppColors.yellow400, () => context.go('/listings'))),
                  ]),
                  const SizedBox(height: 20),
                  // Top listings
                  if (topList.isNotEmpty) ...[
                    const Text('Top Performing Items', style: AppText.h4),
                    const SizedBox(height: 12),
                    ...topList.asMap().entries.map((e) => _TopListingTile(rank: e.key + 1, data: e.value)),
                    const SizedBox(height: 20),
                  ],
                  // Recent reviews
                  if (reviews.isNotEmpty) ...[
                    const Text('Recent Reviews', style: AppText.h4),
                    const SizedBox(height: 12),
                    ...reviews.take(3).map((r) => _ReviewTile(data: r)),
                  ],
                  const SizedBox(height: 80),
                ])),
              );
            },
          ),
        ]),
      ),
    );
  }

  String _n(dynamic v) => (v as num?)?.toStringAsFixed(0) ?? '0';
}

class _MetricCard extends StatelessWidget {
  final String label, value, icon;
  final Color color;
  const _MetricCard(this.label, this.value, this.icon, this.color);
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [Text(icon, style: const TextStyle(fontSize: 20)), const Spacer()]),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 20, color: color)),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.gray600, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _ActionBtn extends StatelessWidget {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  const _ActionBtn(this.label, this.icon, this.color, this.onTap);
  @override Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _TopListingTile extends StatelessWidget {
  final int rank; final dynamic data;
  const _TopListingTile({required this.rank, required this.data});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gray200)),
    child: Row(children: [
      Container(
        width: 32, height: 32, decoration: BoxDecoration(color: rank == 1 ? AppColors.yellow400 : rank == 2 ? AppColors.gray200 : AppColors.green50, borderRadius: BorderRadius.circular(8)),
        child: Center(child: Text('$rank', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: rank == 1 ? Colors.white : AppColors.gray700))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(data['title'] ?? '', style: AppText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text('${data['units_sold'] ?? 0} sold · RM${(data['revenue'] as num?)?.toStringAsFixed(2) ?? "0.00"}', style: const TextStyle(fontSize: 12, color: AppColors.gray600)),
      ])),
    ]),
  );
}

class _ReviewTile extends StatelessWidget {
  final dynamic data;
  const _ReviewTile({required this.data});
  @override Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gray200)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(radius: 14, backgroundColor: AppColors.green100, child: Text((data['customer_name'] ?? '?')[0], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.green500))),
        const SizedBox(width: 8),
        Text(data['customer_name'] ?? '', style: AppText.label),
        const Spacer(),
        Row(children: List.generate(5, (i) => Icon(i < (data['rating'] as int? ?? 0) ? Icons.star_rounded : Icons.star_outline_rounded, color: AppColors.yellow400, size: 14))),
      ]),
      if (data['comment'] != null && (data['comment'] as String).isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(data['comment'], style: const TextStyle(fontSize: 13, color: AppColors.gray600)),
      ],
    ]),
  );
}

extension on AppColors { static const gray700 = Color(0xFF4A4A42); }
