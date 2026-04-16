// lib/features/profile/screens/vendor_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/vendor_auth_provider.dart';

class VendorProfileScreen extends ConsumerWidget {
  const VendorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(vendorAuthProvider).user;
    final storeAsync = ref.watch(myStoreProvider);

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 180,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.orange400, AppColors.yellow400],
                ),
              ),
              child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(height: 20),
                const CircleAvatar(radius: 36, backgroundColor: Colors.white24,
                  child: Text('🏪', style: TextStyle(fontSize: 36))),
                const SizedBox(height: 10),
                Text(user?.name ?? 'Vendor', style: const TextStyle(color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 18)),
                Text(user?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ])),
            ),
          ),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            // Store info card
            storeAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (store) => store == null ? const SizedBox.shrink() : Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Text('🏪', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    const Text('My Store', style: AppText.h4),
                  ]),
                  const SizedBox(height: 12),
                  _Row('Store Name', store['store_name'] ?? ''),
                  _Row('Address', store['address'] ?? ''),
                  _Row('Rating', '${(store['rating_avg'] as num?)?.toStringAsFixed(1) ?? '0.0'} ⭐ (${store['rating_count'] ?? 0} reviews)'),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            _Section('Management', [
              _Tile(Icons.store_outlined, 'Store Settings', () {}),
              _Tile(Icons.notifications_outlined, 'Notification Settings', () {}),
              _Tile(Icons.bar_chart_outlined, 'View Analytics', () => context.go('/dashboard')),
            ]),
            const SizedBox(height: 16),

            _Section('Support', [
              _Tile(Icons.help_outline, 'Help Center', () {}),
              _Tile(Icons.privacy_tip_outlined, 'Privacy Policy', () {}),
              _Tile(Icons.logout, 'Sign Out', () async {
                await ref.read(vendorAuthProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              }, color: AppColors.error),
            ]),
          ]),
        )),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  const _Row(this.label, this.value);
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.gray600, fontWeight: FontWeight.w600))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppColors.gray900, fontWeight: FontWeight.w700))),
    ]),
  );
}

class _Section extends StatelessWidget {
  final String title; final List<Widget> items;
  const _Section(this.title, this.items);
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.gray400, letterSpacing: 1))),
    Container(decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
      child: Column(children: items)),
  ]);
}

class _Tile extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final Color? color;
  const _Tile(this.icon, this.label, this.onTap, {this.color});
  @override Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? AppColors.gray600, size: 22),
    title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color ?? AppColors.gray900)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.gray400, size: 20),
    onTap: onTap,
  );
}
