// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 200,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [AppColors.green500, AppColors.green400]),
              ),
              child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(height: 20),
                CircleAvatar(radius: 40, backgroundColor: AppColors.green100,
                  child: Text(user?.name.substring(0,1).toUpperCase() ?? 'U',
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.green500))),
                const SizedBox(height: 12),
                Text(user?.name ?? '', style: const TextStyle(color: Colors.white, fontFamily: 'Poppins', fontWeight: FontWeight.w700, fontSize: 18)),
                Text(user?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ])),
            ),
          ),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _Section(title: 'Account', items: [
              _Tile(icon: Icons.person_outline, label: 'Edit Profile', onTap: () {}),
              _Tile(icon: Icons.location_on_outlined, label: 'My Location', onTap: () {}),
              _Tile(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => context.push('/notifications')),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'Activity', items: [
              _Tile(icon: Icons.favorite_outline, label: 'Saved Stores', onTap: () => context.push('/favorites')),
              _Tile(icon: Icons.receipt_long_outlined, label: 'Order History', onTap: () => context.push('/orders')),
              _Tile(icon: Icons.chat_bubble_outline, label: 'Messages', onTap: () => context.push('/chat')),
            ]),
            const SizedBox(height: 16),
            _Section(title: 'App', items: [
              _Tile(icon: Icons.info_outline, label: 'About ResQMeal', onTap: () {}),
              _Tile(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () {}),
              _Tile(icon: Icons.logout, label: 'Sign Out', color: AppColors.error, onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              }),
            ]),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.green50, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                const Text('♻️', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Your Impact', style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700, color: AppColors.green500)),
                  const SizedBox(height: 4),
                  Text('Every meal you rescue saves CO₂ emissions and reduces food waste. Keep going! 🌍',
                    style: const TextStyle(fontSize: 12, color: AppColors.gray600)),
                ])),
              ]),
            ),
          ]),
        )),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final String title; final List<Widget> items;
  const _Section({required this.title, required this.items});
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(bottom: 8, left: 4), child: Text(title, style: AppText.labelSm.copyWith(color: AppColors.gray400, letterSpacing: 1))),
    Container(decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gray200)),
      child: Column(children: items)),
  ]);
}

class _Tile extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap; final Color? color;
  const _Tile({required this.icon, required this.label, required this.onTap, this.color});
  @override Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? AppColors.gray600, size: 22),
    title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color ?? AppColors.gray900)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.gray400, size: 20),
    onTap: onTap, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );
}
